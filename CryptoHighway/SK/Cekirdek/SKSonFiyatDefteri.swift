//
//  SKSonFiyatDefteri.swift
//  CryptoHighway · Satoshi's Keyboard çekirdeği · son fiyat çerçevesinin defteri (X381 · sk-orkestra #400)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Sunucu `market:price_update` çerçevesinde yalnız İŞLEM OLAN sembolü yollar; soket açılışında ise (#400) son bilinen
//  fiyatların anlık görüntüsünü, sembol başına işlem anıyla (`payload.asOf`, epoch ms) bir kez yollar. Bu defter her
//  sembolün son fiyatını ve o fiyatın GERÇEK anını tutar:
//    · `asOf` yok (sıradan çerçeve)  → an = çerçevenin geliş anı (bugünkü davranış)
//    · `asOf` var                     → an = o damga (geliş anını aşamaz: ileri saat taze saymaz)
//    · `asOf` var ama okunamıyor     → an = 0: fiyat görünür, TAZE SAYILMAZ (damga uydurulmaz)
//      (soket damgayı `damgaMs` ile okur: sayı = epoch ms · ISO-8601 metin = o an · null / başka biçim = nil; nil değer
//       anahtarı SİLMEZ — `.some(nil)` — yoksa çerçeve damgasız sayılır ve bayat fiyat geliş anıyla «CANLI» görünür)
//  Okuyan (tik saati · fiyat deposu) yaşı buradan hesaplar: bayat anlık görüntü «CANLI» yazdırmaz, «SON İŞLEM» yazdırır.
//
//  ═══ NEDEN DEFTER (yalnız yayın değil) ═══════════════════════════════════
//  Anlık görüntü bağlantı başına BİR KEZ gelir; dinleyen sonradan kurulursa (Terminal'in tik saati, fiyat deposu) yayını
//  kaçırır. Defter soketle birlikte yaşar; sonradan kurulan dinleyici ilk işinde buradan tohumlanır.
//
//  Yalnız Foundation; kilitli (soket kuyruğu yazar, ana iş parçacığı okur). Nöbet: `tools/numbers/x381_son_fiyat_guard.py`.
//

import Foundation

public final class SKSonFiyatDefteri: @unchecked Sendable {
    public static let ortak = SKSonFiyatDefteri()

    public struct Kayit: Equatable, Sendable {
        public let fiyat: Double
        /// Fiyatın gerçek anı (epoch ms). 0 = damga okunamadı (taze sayılmaz).
        public let anMs: Double
    }

    private var kayitlar: [String: Kayit] = [:]
    private let kilit = NSLock()

    public init() {}

    /// `BTCUSDT` → `BTC` (tik saatinin temizlemesiyle aynı ek kuralı). Büyük harf ÇAĞIRANIN işidir (`buyukHarf(.kod)`:
    /// büyütmenin tek yeri `BuyukHarf.swift`); soket yazarken, okuyanlar sorarken büyütür.
    public static func temizle(_ sembol: String) -> String {
        sembol
            .replacingOccurrences(of: "USDT", with: "")
            .replacingOccurrences(of: "USD", with: "")
    }

    /// Ham damga (`payload.asOf[sembol]`) → epoch ms. Sayı = epoch ms · ISO-8601 metin (sunucunun `toISOString()` biçimi,
    /// kesirli ya da kesirsiz saniye) = o an · null ya da başka biçim = nil. Çağıran nil'i DEĞER olarak yazar (`.some`):
    /// anahtar kalır, `islemAni` 0 verir, fiyat taze sayılmaz (denetim 3 Ş1).
    public static func damgaMs(_ ham: Any?) -> Double? {
        if let n = ham as? NSNumber { return n.doubleValue }
        guard let s = ham as? String else { return nil }
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = f.date(from: s) { return d.timeIntervalSince1970 * 1000 }
        f.formatOptions = [.withInternetDateTime]
        if let d = f.date(from: s) { return d.timeIntervalSince1970 * 1000 }
        return nil
    }

    /// Çerçevedeki bir sembolün gerçek anı. `asOfVar` = çerçeve bu sembol için damga taşıyor.
    public static func islemAni(asOfVar: Bool, asOfMs: Double?, gelisMs: Double) -> Double {
        guard asOfVar else { return gelisMs }
        guard let a = asOfMs, a.isFinite, a > 0 else { return 0 }
        return min(a, gelisMs)
    }

    /// Yaş (ms): eksiye düşmez; an 0 ise (damga okunamadı) sınırsız eski.
    public static func yasMs(anMs: Double, simdiMs: Double) -> Int {
        guard anMs.isFinite, anMs > 0, simdiMs.isFinite else { return Int.max }
        let y = simdiMs - anMs
        guard y > 0 else { return 0 }
        return y >= Double(Int.max) ? Int.max : Int(y.rounded())
    }

    /// Bir çerçeveyi yazar. Eski damgalı fiyat daha yeni kaydı EZMEZ (yeniden bağlanmada anlık görüntü son tikten eski olabilir).
    public func yaz(fiyatlar: [String: Double], asOfMs: [String: Double?], gelisMs: Double) {
        kilit.lock(); defer { kilit.unlock() }
        for (ham, fiyat) in fiyatlar where fiyat > 0 && fiyat.isFinite {
            let s = Self.temizle(ham)
            guard !s.isEmpty else { continue }
            let damga = asOfMs[ham] ?? asOfMs[s]
            let an = Self.islemAni(asOfVar: damga != nil, asOfMs: damga ?? nil, gelisMs: gelisMs)
            if let eski = kayitlar[s], eski.anMs > an { continue }
            kayitlar[s] = Kayit(fiyat: fiyat, anMs: an)
        }
    }

    public func oku(_ sembol: String) -> Kayit? {
        kilit.lock(); defer { kilit.unlock() }
        return kayitlar[Self.temizle(sembol)]
    }

    public func hepsi() -> [String: Kayit] {
        kilit.lock(); defer { kilit.unlock() }
        return kayitlar
    }

    /// Yalnız sınav: defteri boşaltır.
    public func sifirla() {
        kilit.lock(); defer { kilit.unlock() }
        kayitlar = [:]
    }
}
