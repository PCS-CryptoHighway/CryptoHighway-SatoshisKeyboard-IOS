//
//  CevrimdisiDonusYoklamasi.swift
//  CryptoHighway
//
//  sk-orkestra #461 (TF 2017 son tarama 10 · 09b9ad0a): bağlantı birkaç saniye koptu, «İnternet Bağlantısı Yok»
//  perdesi açıldı ve ağ saniyeler içinde döndüğü hâlde 19 dk KENDİLİĞİNDEN kapanmadı («Tekrar dene» gerekti).
//
//  ═══ KÖK ════════════════════════════════════════════════════════════════════
//  Perdeyi açan da kapatan da YALNIZ `NetworkMonitor.isConnected` idi (`NWPathMonitor` yol bildirimi). Yol bildirimi
//  takılırsa (simülatörde Mac ağı dalgalanınca, VPN kill-switch, kaptif portal) "satisfied" hiç gelmez; uygulamada
//  sunucuya kendiliğinden soran başka yol yoktu. Üstelik `RealTimeService` de aynı bayrağa kapılı olduğundan
//  «Tekrar dene» perdeyi kapatsa bile soket bayrak dönene dek kapalı kalıyordu.
//
//  ═══ ONARIM ═════════════════════════════════════════════════════════════════
//  Perde açıkken bu yoklama sunucuya (HEAD, önbelleksiz — `AppCoordinator.probeConnectivity`) GERİ ÇEKİLMELİ sorar:
//  1 · 2 · 4 · 8 · 16 · 30 · 30 … sn (tek formül `WSGeriCekilme`, tavan 30). Herhangi bir HTTP cevabı = bağlantı
//  kanıtı → `NetworkMonitor.yoklamaUlasti()` (bayrak döner: soket yeniden bağlanır, `.skBaglantiDondu` duyurulur,
//  ekranlar sunucudan tazelenir) + perde kapanır, kullanıcı kaldığı köke döner. Yol değişimi ya da öne geliş
//  geri çekilmeyi sıfırlar (hemen dener); uygulama arkadayken döngü askıdadır — pil/ağ israfı yok.
//
//  Saf tutuldu (Foundation): `tools/numbers/x461_cevrimdisi_donus_guard.py` bu dosyayı `WSGeriCekilme.swift` ile
//  swiftc'de derleyip `simule` iddialarını koşar.
//

import Foundation

extension Notification.Name {
    /// Bağlantı geri geldi (yol bildirimi ya da sunucu yoklaması kanıtladı). Gönderen yalnız `NetworkMonitor`
    /// (`isConnected` false → true). Dinleyen: sunucudan tazelenen ekranlar (`SKBaglantiDonusu.oneGelisVeyaDonus`).
    static let skBaglantiDondu = Notification.Name("sk.baglanti.dondu")
}

enum CevrimdisiGeriCekilme {
    /// Bekleme tavanı (sn): ağ ne kadar uzun koparsa kopsun, döndükten sonra perde en geç bu kadar
    /// (+ yoklama süresi) içinde kapanır. 30 sn, canlı çağrının 40 sn payından küçüktür (P03 olayı).
    static let tavan: TimeInterval = 30

    /// `deneme` 1'den başlar: 1 → 1 sn, 2 → 2 sn, 3 → 4 sn … tavan. Tek formül: `WSGeriCekilme`.
    static func gecikme(deneme: Int) -> TimeInterval {
        WSGeriCekilme.gecikme(deneme: deneme, tavan: tavan)
    }

    /// Simülasyon (nöbet): ağ `t = 0`da koptu, `kesinti` sn sonra döndü. Her yoklama başarısızsa `basarisizSure`
    /// (zaman aşımı, en kötü 8 sn), başarılıysa `yanit` sn sürer. `ufuk` içinde: perdenin dönüşten sonra kapanma
    /// süresi (kapanmadıysa `nil`) ve atılan yoklama sayısı.
    static func simule(kesinti: TimeInterval, ufuk: TimeInterval,
                       basarisizSure: TimeInterval = 8, yanit: TimeInterval = 0.3,
                       gecikme: (Int) -> TimeInterval = CevrimdisiGeriCekilme.gecikme) -> (kapanis: TimeInterval?, yoklama: Int) {
        var t: TimeInterval = 0
        var deneme = 0
        var yoklama = 0
        while t < ufuk {
            deneme += 1
            t += gecikme(deneme)
            guard t < ufuk else { break }
            yoklama += 1
            if t >= kesinti { return (t + yanit - kesinti, yoklama) }
            t += basarisizSure
        }
        return (nil, yoklama)
    }
}

/// Perde açıkken sunucuya geri çekilmeli soran tek döngü. Sahibi `AppCoordinator`; ana aktörde yaşar.
@MainActor
final class CevrimdisiDonusYoklamasi {
    private var gorev: Task<Void, Never>?
    private var yokla: (() async -> Bool)?
    private var dondu: (() -> Void)?
    private(set) var deneme = 0

    /// Perde açıldı: geri çekilme baştan, ilk yoklama 1 sn sonra.
    func baslat(yokla: @escaping () async -> Bool, dondu: @escaping () -> Void) {
        self.yokla = yokla
        self.dondu = dondu
        deneme = 0
        dongu()
    }

    /// Yol değişti / uygulama öne geldi: geri çekilme sıfırlanır, hemen (taban gecikmeyle) denenir.
    /// Perde kapalıysa (yokla yok) bir şey yapmaz.
    func hemenDene() {
        guard yokla != nil else { return }
        deneme = 0
        dongu()
    }

    /// Uygulama arkaya geçti: döngü askıda (istek atılmaz), perde ve kapanış kapısı durur.
    func askiyaAl() {
        gorev?.cancel()
        gorev = nil
    }

    /// Perde kapandı: döngü biter, kapılar bırakılır.
    func durdur() {
        askiyaAl()
        yokla = nil
        dondu = nil
        deneme = 0
    }

    private func dongu() {
        gorev?.cancel()
        guard let yokla else { gorev = nil; return }
        gorev = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                self.deneme += 1
                let bekle = CevrimdisiGeriCekilme.gecikme(deneme: self.deneme)
                try? await Task.sleep(nanoseconds: UInt64(bekle * 1_000_000_000))
                if Task.isCancelled { return }
                if await yokla() {
                    if Task.isCancelled { return }
                    let kapat = self.dondu
                    self.durdur()
                    kapat?()
                    return
                }
            }
        }
    }
}
