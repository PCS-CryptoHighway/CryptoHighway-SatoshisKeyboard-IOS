//
//  SKSanalDolar.swift
//  CryptoHighway · Satoshi's Keyboard çekirdeği · sanal dolar biçimi (M1-D I-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Oyuncunun gördüğü her sanal $ sayısının TEK biçimleyicisi (KARAR 52 · I1):
//  EN `$10,000.00` · TR `$10.000,00`. Dil ZORUNLU parametredir (`SKParaDili`,
//  uygulamanın seçili dili — `AppLocale.paraDili`); tek kaynak proje kökü
//  `SANAL-DOLAR-ISTEMCI-KURALI.md`.
//
//  ═══ P1X ADI ASLA (h.34 · kaynak izi BK6RHSEH'nin SK yarısı) ══════════════
//  100 P1X = 1 $ ve P1X adı oyuncuya GÖRÜNMEZ. Bu dosya P1X sözcüğünü hiçbir
//  çıktıya koymaz. Girdi $'dır; P1X defter sayısı çağıranda ÷100 iner.
//
//  ═══ SAF ═════════════════════════════════════════════════════════════════
//  Foundation + kanonik kısaltma geçidi `formatToShortNumber(sent:…)` ve
//  `binlikGrupla` (`Extensions&Enums/SymbolFormatting.swift`, yalnız
//  Foundation) dışında bağımlılık yok; `tools/sk-cekirdek` harness'ı ve
//  `sanal_dolar_vektor_guard` ikisini birlikte derler. `metin/isaretli/kisa`
//  tam sayı (cent) ile çalışır. `fiyat` ve `piyasa` PİYASA FİYATIDIR
//  (`en_US_POSIX`, `halfUp`) — KARAR 52 (i) ikinci dilime kadar dilsiz kalır.
//

import Foundation

/// Para metninin dili (KARAR 52 b) — uygulamanın SEÇİLİ dili, cihaz bölgesi
/// değil. Çekirdek yalnız Foundation'dır; uygulama dilinden çeviren köprü
/// `AppLocale.paraDili` (Utils/AppLocale.swift). Varsayılan YOK: her çağrı
/// dilini açıkça yazar.
public enum SKParaDili: Sendable {
    case en, tr

    /// Dil kodundan (`"tr"`, `"tr-TR"`, `"en"` …). Uygulama yalnız EN/TR
    /// taşır; tanınmayan kod EN'e düşer (EN tablosu uygulamanın taban dilidir).
    public init(kod: String) {
        self = kod.lowercased().hasPrefix("tr") ? .tr : .en
    }

    /// CLDR ayraçları: EN `10,000.50` · TR `10.000,50`.
    var binlik: String { self == .tr ? "." : "," }
    var ondalik: String { self == .tr ? "," : "." }
    /// Kısa biçim harfleri: EN bitişik `K M B T` · TR U+00A0 + `B Mn Mr Tn`.
    var harfler: [String] { self == .tr ? ["", "\u{00A0}B", "\u{00A0}Mn", "\u{00A0}Mr", "\u{00A0}Tn"]
                                        : ["", "K", "M", "B", "T"] }
}

public enum SKSanalDolar {
    // ═══ KARAR 52 · I1 (2026-10-03) ══════════════════════════════════════════
    // Tek kaynak: proje kökü `SANAL-DOLAR-ISTEMCI-KURALI.md`. Hesap Server
    // `para.rules.ts › sanalDolarMetni/sanalDolarKisaMetni` ile AYNI: tutar
    // önce cent'e (= P1X) iner, sonra TAM SAYI ile biçimlenir — kayan nokta
    // yuvarlaması yok. Ortak vektörler (Server `tests/icerik/sanal-dolar-
    // vektorleri.json`) `tools/numbers/sanal_dolar_vektor_guard.py`de birebir
    // koşar. Önceki `en_US_POSIX` sabit biçim TR'de `$10,000.00` basıyordu.

    /// Cent'e (P1X) inen tutarın sınırı: Int64 taşmasın. 9×10^16 $ üstü gerçek
    /// bir oyun tutarı değildir; oraya varan girdi sonlu-değil gibi `—` olur.
    private static let sentSiniri = 9.0e18

    /// `$10,000.00` / `$10.000,00` · negatif `-$0.75` / `-$0,75` · -0 ve
    /// cent'e yuvarlanınca sıfır olan → `$0.00` / `$0,00` · sonlu değilse `—`.
    public static func metin(_ usd: Double, dil: SKParaDili) -> String {
        guard let sent = mutlakSent(usd) else { return "—" }
        return (usd < 0 && sent != 0 ? "-" : "") + "$" + govde(sent, dil)
    }

    /// İşaretli PnL: `+$0.75` · `-$0,75` · sıfırda `+` (aynı ayraçlar).
    public static func isaretli(_ usd: Double, dil: SKParaDili) -> String {
        guard let sent = mutlakSent(usd) else { return "—" }
        return (usd < 0 && sent != 0 ? "-" : "+") + "$" + govde(sent, dil)
    }

    /// Kısa büyüklük — EN `$1.2M` · `$850K` · TR `$1,2 Mn` · `$850 B` · `$0`.
    /// Kanonik geçit `formatToShortNumber(sent:…)` (SymbolFormatting.swift):
    /// SAYI POLİTİKASI §7b.5 — yön −∞ (`floor`), oyuncunun lehine yuvarlama
    /// yok; $1000 altı önce tam dolara AŞAĞI iner (-0,75 → `-$1`); negatif
    /// 1000.0'a varırsa kademe ATLAR (-$999.950 → `-$1M`, 999.9'a kırpılmaz).
    public static func kisa(_ usd: Double, dil: SKParaDili) -> String {
        guard usd.isFinite, (usd * 100).magnitude < sentSiniri else { return "—" }
        // JS `Math.round` (yarım +∞'a) — Server `Math.round(p1x)` ile aynı.
        let sent = Int64((usd * 100 + 0.5).rounded(.down))
        let g = formatToShortNumber(sent: sent, binlik: dil.binlik, ondalik: dil.ondalik, harfler: dil.harfler)
        return g.hasPrefix("-") ? "-$" + g.dropFirst() : "$" + g
    }

    /// Yüzde: `+0.30%` · `-1.20%` (prototip `pnlPct.toFixed(2)`).
    public static func yuzde(_ pct: Double) -> String {
        guard pct.isFinite else { return "—" }
        return (pct >= 0 ? "+" : "-") + String(format: "%.2f", abs(pct)) + "%"
    }

    /// |usd| → cent (yarım sıfırdan uzağa; Server `Math.round(Math.abs(p1x))`).
    private static func mutlakSent(_ usd: Double) -> Int64? {
        guard usd.isFinite else { return nil }
        let c = (usd.magnitude * 100).rounded(.toNearestOrAwayFromZero)
        guard c < sentSiniri else { return nil }
        return Int64(c)
    }

    /// `10,000.75` / `10.000,75` — cent'ten, tam sayıyla.
    private static func govde(_ sent: Int64, _ dil: SKParaDili) -> String {
        let kurus = sent % 100
        return binlikGrupla(sent / 100, dil.binlik) + dil.ondalik + (kurus < 10 ? "0" : "") + String(kurus)
    }
}

extension SKSanalDolar {
    /// PİYASA FİYATI, iki hane: `$81,100.00` (`en_US_POSIX`, `halfUp`). Para
    /// DEĞİL, kotasyon — KARAR 52 (i) ikinci dilime kadar dilsiz (kural dosyası
    /// "Bu dilimde DEĞİL: piyasa fiyatı"). Eski `metin(_:)`in fiyat basan
    /// çağrıları buraya taşındı; biçimleri değişmedi.
    public static func piyasa(_ fiyat: Double) -> String {
        guard fiyat.isFinite else { return "—" }
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.numberStyle = .decimal
        f.usesGroupingSeparator = true
        f.groupingSeparator = ","
        f.decimalSeparator = "."
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        f.roundingMode = .halfUp
        guard let s = f.string(from: NSNumber(value: abs(fiyat))) else { return "—" }
        return (fiyat < 0 && s != "0.00" ? "-" : "") + "$" + s
    }

    /// Prototip `priceDigits`: ≥ 1000 → 2 · ≥ 1 → 3 · ≥ 0,01 → 5 · altı 8.
    public static func fiyatBasamagi(_ fiyat: Double) -> Int {
        let p = abs(fiyat)
        if p >= 1000 { return 2 }
        if p >= 1 { return 3 }
        if p >= 0.01 { return 5 }
        return 8
    }

    /// Fiyat: `$81,108.11` · `$101.190` · `$0.23257` (prototip `fmtPrice`; JUP gibi
    /// ucuz piyasada iki ondalık sıfır gösterirdi). Sonlu değilse `—`.
    public static func fiyat(_ fiyat: Double) -> String {
        guard fiyat.isFinite else { return "—" }
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.numberStyle = .decimal
        // E2E 09-28 C8: `en_US_POSIX` gruplamayı KAPALI doğurur ("$84409.83");
        // `metin` gibi açıkça açılır — kart ↔ kotasyon aynı biçim.
        f.usesGroupingSeparator = true
        f.groupingSeparator = ","
        f.decimalSeparator = "."
        let b = fiyatBasamagi(fiyat)
        f.minimumFractionDigits = b
        f.maximumFractionDigits = b
        f.roundingMode = .halfUp
        guard let s = f.string(from: NSNumber(value: abs(fiyat))) else { return "—" }
        return (fiyat < 0 ? "-" : "") + "$" + s
    }
}
