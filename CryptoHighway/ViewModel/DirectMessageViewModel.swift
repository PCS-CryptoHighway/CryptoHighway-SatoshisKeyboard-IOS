//
//  DirectMessageViewModel.swift
//  CryptoHighway
//
//  1:1 MESAJLAŞMA (DM) — M2c iOS istemcisi (2026-08-27)
//

// ─────────────────────────────────────────────────────────────────────────────
// The Reader'ın listesi: *"mesajlaşma dünya chati vs bunları da istiyorum
// arkadaş ekleme hediye göderme takas yapma party kurma gibi"*.
// Dünya chati indi; **1:1 mesajlaşma** kalemi buydu.
//
// 🔴 KANAL ANAHTARI BURADA HESAPLANMAZ — SUNUCUDAN ÖĞRENİLİR.
//
// DM anahtarı `dm:a|b` biçiminde SIRALIDIR. Onu Swift'te kurmak, sıralama
// kuralını İKİNCİ KEZ yazmak olurdu — ve iki dilin sıralaması aynı değil
// (JS `Array.sort()` UTF-16 kod birimi, Swift `sorted()` Unicode collation).
// Bugünkü alfanümerik kimliklerde pratikte aynı sonucu verirler, ama
// "pratikte" bir garanti değildir ve ayrışma SESSİZDİR: iki kişi aynı
// sohbette birbirini göremez, her biri kendi yarısını görür.
//
// ⇒ İstemci `dmPeers: [peerId]` gönderir; anahtarı sunucu türetir ve
// `chat:history` cevabında GERİ BİLDİRİR. Filtreleme o anahtara göre yapılır.
// Sunucu ham `dm:` anahtarıyla aboneliği zaten REDDEDİYOR.
//
// ⚠ HİÇBİR MODERASYON KURALI BURADA UYGULANMAZ — küfür filtresi ve engelleme
// sunucuda; engellenen kişinin mesajı cihaza HİÇ ULAŞMAZ.
// ─────────────────────────────────────────────────────────────────────────────

import Combine
import Foundation

final class DirectMessageViewModel: ObservableObject {
    let peerId: String
    let peerUsername: String

    @Published var messages: [ChatMessage] = []
    @Published var taslak: String = ""
    @Published var gonderimHatasi: String?
    @Published var moderasyonSonucu: String?

    /// Sunucunun bildirdiği kanal anahtarı — İSTEMCİ HESAPLAMAZ.
    /// `nil` iken hiçbir mesaj kabul edilmez: yanlış kanala yazmaktansa
    /// beklemek doğrudur.
    @Published private(set) var kanalAnahtari: String?

    /// Sunucu sınırı — 300 karakter (`chat.service § MAX_UZUNLUK`).
    /// ⚠ Bir KURAL olarak değil GÖSTERGE olarak: oyuncu 301. karakteri
    /// yazıp gönderdikten sonra öğrenmemeli. Reddi yine sunucu verir.
    static let azamiUzunluk = 300

    private var cancellables = Set<AnyCancellable>()

    init(peerId: String, peerUsername: String) {
        self.peerId = peerId
        self.peerUsername = peerUsername

        RealTimeCenter.shared.chatHistory
            .receive(on: DispatchQueue.main)
            .sink { [weak self] (kanal, liste) in
                guard let self, kanal.hasPrefix("dm:") else { return }
                // Bu cevap BİZİM sohbetimize mi ait: sunucunun kurduğu
                // anahtar karşı tarafın kimliğini taşır.
                guard kanal.contains(self.peerId) else { return }
                self.kanalAnahtari = kanal
                // Sunucu YENİDEN ESKİYE veriyor (`orderBy: desc`) — ekran
                // ESKİDEN YENİYE okunur. X162: geçmiş isteği uçarken canlı gelen
                // (geçmişte olmayan, ondan yeni) mesajlar silinmez.
                self.messages = SKYanitSirasi.gecmisBirlestir(
                    gecmis: Array(liste.reversed()), yerel: self.messages, kimlik: \.id, an: \.createdAt)
            }
            .store(in: &cancellables)

        RealTimeCenter.shared.chatMessages
            .receive(on: DispatchQueue.main)
            .sink { [weak self] m in
                guard let self, let anahtar = self.kanalAnahtari, m.channel == anahtar else { return }
                // Mükerrer koruması: yeniden bağlanmada geçmiş yeniden gelebilir.
                guard !self.messages.contains(where: { $0.id == m.id }) else { return }
                self.messages.append(m)
            }
            .store(in: &cancellables)

        RealTimeCenter.shared.chatSendResults
            .receive(on: DispatchQueue.main)
            .sink { [weak self] sonuc in
                guard let self else { return }
                self.gonderimHatasi = sonuc.ok ? nil : ChatViewModel.cumle(for: sonuc.code)
            }
            .store(in: &cancellables)
    }

    func baglan() {
        // ⚠ `channels` BOŞ: DM ham anahtarla abone OLUNMAZ (sunucu reddeder).
        RealTimeCenter.shared.chatSubscribe(channels: [], dmPeers: [peerId])
        RealTimeCenter.shared.chatRequestHistory(channel: "dm", peerId: peerId)
    }

    func ayril() {
        RealTimeCenter.shared.chatUnsubscribe(channels: [], dmPeers: [peerId])
    }

    func gonder() {
        let temiz = taslak.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !temiz.isEmpty else { return }
        gonderimHatasi = nil
        RealTimeCenter.shared.chatSend(channel: "dm", body: temiz, peerId: peerId)
        taslak = ""
    }

    /// Engelle — ve sohbeti KAPAT: engellenen kişinin mesajı artık gelmez,
    /// ama ekranda kalan geçmiş "hâlâ konuşuyoruz" izlenimi verirdi.
    func engelle(onDone: @escaping () -> Void) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in
                ChatModerationService.shared.block(userId: self.peerId, bearerToken: t)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                if case .failure = c { self?.moderasyonSonucu = AppLocale.t("chat.block.failed") }
            } receiveValue: { [weak self] _ in
                self?.moderasyonSonucu = AppLocale.t("chat.block.done")
                self?.messages = []
                onDone()
            }
            .store(in: &cancellables)
    }

    func raporla(messageId: String, reason: String) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in
                ChatModerationService.shared.report(messageId: messageId, reason: reason, bearerToken: t)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                if case .failure = c { self?.moderasyonSonucu = AppLocale.t("chat.report.failed") }
            } receiveValue: { [weak self] _ in
                self?.moderasyonSonucu = AppLocale.t("chat.report.done")
            }
            .store(in: &cancellables)
    }
}
