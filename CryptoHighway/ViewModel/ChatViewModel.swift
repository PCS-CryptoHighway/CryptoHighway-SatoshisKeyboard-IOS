//
//  ChatViewModel.swift
//  CryptoHighway
//
//  DÜNYA SOHBETİ — M2 iOS istemcisi (2026-08-27)
//

// ─────────────────────────────────────────────────────────────────────────────
// ⚠ HİÇBİR MODERASYON KURALI BURADA UYGULANMAZ.
//
// Küfür filtresi sunucuda (REDDEDER, maskelemez — maskeleme gönderene
// söylediğini sandırır, alıcıya yıldız gösterir). Engelleme yayın ANINDA
// sunucuda uygulanır: engellenen kişinin mesajı cihaza HİÇ ULAŞMAZ. İstemci
// bunları tekrarlamaz; yalnız araçları sunar ve sonucu gösterir.
// ─────────────────────────────────────────────────────────────────────────────

import Combine
import Foundation

final class ChatViewModel: ObservableObject {
    static let dunyaKanali = "world"

    @Published var messages: [ChatMessage] = []
    @Published var taslak: String = ""
    @Published var gonderimHatasi: String?
    @Published var moderasyonSonucu: String?
    @Published var bagli: Bool = false

    /// Sunucu sınırı — 300 karakter (`chat.service § MAX_UZUNLUK`).
    /// ⚠ Burada TEKRARLANIYOR ama bir KURAL olarak değil, bir GÖSTERGE olarak:
    /// oyuncu 301. karakteri yazıp gönderdikten sonra öğrenmemeli.
    /// Reddi yine sunucu verir.
    static let azamiUzunluk = 300

    private var cancellables = Set<AnyCancellable>()

    init() {
        RealTimeCenter.shared.chatMessages
            .receive(on: DispatchQueue.main)
            .sink { [weak self] m in
                guard let self, m.channel == Self.dunyaKanali else { return }
                // ⚠ Mükerrer koruması: yeniden bağlanmada geçmiş yeniden
                // gelebilir. Aynı id iki kez listeye girerse oyuncu aynı
                // mesajı iki kez görür ve sebebini bulamaz.
                guard !self.messages.contains(where: { $0.id == m.id }) else { return }
                self.messages.append(m)
            }
            .store(in: &cancellables)

        RealTimeCenter.shared.chatHistory
            .receive(on: DispatchQueue.main)
            .sink { [weak self] (kanal, liste) in
                guard let self, kanal == Self.dunyaKanali else { return }
                // Sunucu YENİDEN ESKİYE veriyor (`orderBy: desc`) — ekran
                // ESKİDEN YENİYE okunur. X162: geçmiş isteği uçarken canlı gelen
                // (geçmişte olmayan, ondan yeni) mesajlar silinmez.
                self.messages = SKYanitSirasi.gecmisBirlestir(
                    gecmis: Array(liste.reversed()), yerel: self.messages, kimlik: \.id, an: \.createdAt)
            }
            .store(in: &cancellables)

        RealTimeCenter.shared.chatSendResults
            .receive(on: DispatchQueue.main)
            .sink { [weak self] r in
                guard let self else { return }
                if r.ok {
                    self.gonderimHatasi = nil
                    self.taslak = ""
                } else {
                    // 🔴 KOD BAŞINA AYRI CÜMLE. Tek "gönderilemedi" mesajı
                    // oyuncuyu kendi hatasını göremez bırakır — ve bu deponun
                    // yazılı alert sözleşmesi (ne oldu · ne yapılacak).
                    self.gonderimHatasi = Self.cumle(for: r.code, bitis: r.bitis)
                }
            }
            .store(in: &cancellables)

        // ⚠ `RealTimeCenter` durumu forward ETMİYOR — servise doğrudan
        // gidiliyor. Center bir kolaylık katmanı; olmayan bir üyeyi
        // varsaymak yerine ölçüp gerçek kaynağı kullanmak.
        RealTimeCenter.shared.service.statePublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] st in self?.bagli = (st == .connected) }
            .store(in: &cancellables)
    }

    /// Sunucu kodunu oyuncunun okuyabileceği bir cümleye çevirir.
    ///
    /// 🔴 ÖLÇÜLDÜ (10.6, 2026-09-07): sunucu sohbet yolunda ONDAN FAZLA kod
    /// döndürüyor, burası BEŞİNİ tanıyordu ve ikisi (`CHAT_RATE_LIMIT`,
    /// `CHAT_OFFLINE`) sunucunun sözlüğünde bile YOK (bayat). Geri kalan her
    /// şey "gönderilemedi" jenerik cümlesine düşüyordu — yani oyuncu neden
    /// gönderemediğini öğrenemiyordu.
    ///
    /// ⚠ ENGELLEME CÜMLESİ KİMİN ENGELLEDİĞİNİ SÖYLEMEZ: sunucu iki yönde de
    /// aynı hatayı döndürür ve bu KASITLIDIR — "seni engelledi" demek,
    /// engelleyenin kararını engellenene ifşa ederdi. Cümle o sınırı korur.
    static func cumle(for kod: String?, bitis: String? = nil) -> String {
        switch kod {
        case "CHAT_PROFANE": return AppLocale.t("chat.error.profane")
        case "CHAT_RATE_LIMIT": return AppLocale.t("chat.error.rate")
        case "CHAT_TOO_LONG": return AppLocale.t("chat.error.long")
        case "CHAT_EMPTY": return AppLocale.t("chat.error.empty")
        case "CHAT_OFFLINE": return AppLocale.t("chat.error.offline")
        case "CHAT_MUTED": return susturmaCumlesi(bitis: bitis)
        case "CHAT_BLOCKED": return AppLocale.t("chat.error.blocked")
        case "CHAT_SELF_DM": return AppLocale.t("chat.error.selfDm")
        case "CHAT_FORBIDDEN": return AppLocale.t("chat.error.forbidden")
        case "CHAT_NOT_MEMBER": return AppLocale.t("chat.error.notMember")
        case "CHAT_NO_PEER", "CHAT_NO_ROOM", "CHAT_BAD_CHANNEL":
            return AppLocale.t("chat.error.channel")
        default: return AppLocale.t("chat.error.generic")
        }
    }

    /// Susturma cümlesi — SÜREYİ söyler.
    ///
    /// ⚠ Bitiş bilinmiyorsa UYDURULMAZ: süresiz bir cümle kullanılır.
    /// "Yakında biter" demek, bilmediğimiz bir şeyi söylemek olurdu.
    static func susturmaCumlesi(bitis: String?) -> String {
        guard let bitis, let tarih = ISO8601DateFormatter().date(from: bitis) else {
            return AppLocale.t("chat.error.muted")
        }
        let bicim = DateFormatter()
        bicim.dateStyle = .medium
        bicim.timeStyle = .short
        return String(format: AppLocale.t("chat.error.mutedUntil"), bicim.string(from: tarih))
    }

    func baglan() {
        RealTimeCenter.shared.chatSubscribe(channels: [Self.dunyaKanali])
        RealTimeCenter.shared.chatRequestHistory(channel: Self.dunyaKanali)
    }

    func ayril() {
        RealTimeCenter.shared.chatUnsubscribe(channels: [Self.dunyaKanali])
    }

    func gonder() {
        let temiz = taslak.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !temiz.isEmpty else { return }
        gonderimHatasi = nil
        RealTimeCenter.shared.chatSend(channel: Self.dunyaKanali, body: temiz)
    }

    // ── MODERASYON — App Store 1.2 zorunlusu ─────────────────────────────

    func engelle(userId: String) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in
                ChatModerationService.shared.block(userId: userId, bearerToken: t)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                if case .failure(let e) = c {
                    self?.moderasyonSonucu = ErrorMapper.toAppError(e).localizedMessage
                }
            } receiveValue: { [weak self] _ in
                guard let self else { return }
                // Engellenen kişinin GEÇMİŞ mesajları da ekrandan düşer —
                // sunucu bundan sonrasını zaten göndermez, ama ekranda kalan
                // eski mesajlar "engelleme çalışmadı" izlenimi verirdi.
                self.messages.removeAll { $0.senderId == userId }
                self.moderasyonSonucu = AppLocale.t("chat.blocked")
            }
            .store(in: &cancellables)
    }

    func raporla(messageId: String, reason: String) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in
                ChatModerationService.shared.report(
                    messageId: messageId, reason: reason, bearerToken: t
                ).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                if case .failure(let e) = c {
                    self?.moderasyonSonucu = ErrorMapper.toAppError(e).localizedMessage
                }
            } receiveValue: { [weak self] _ in
                // ⚠ Rapor mesajı GİZLEMEZ (sunucu kuralı): tek kişinin bir
                // mesajı susturabilmesi moderasyonu bir SAYIYA bağlardı.
                self?.moderasyonSonucu = AppLocale.t("chat.reported")
            }
            .store(in: &cancellables)
    }
}
