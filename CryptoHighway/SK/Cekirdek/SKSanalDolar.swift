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
//  tam sayı (cent) ile çalışır. `fiyat(_:dil:)` ve `yuzde(_:dil:)` PİYASA
//  FİYATI ve YÜZDEDİR: tek biçimleyici `SKSayi`ye devreder (K6 · I-K6-1,
//  KARAR 52 i). Dilsiz `fiyat(_:)`/`yuzde(_:)` geçişte deprecated, eski
//  çıktıyla kalır; çağrı yerleri I-K6-2…9'da dilliye geçer, I-K6-son siler.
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

    /// Yüzde: EN `+0.30%` · `-1.20%` · `0.00%` · TR `+%0,30` · `-%1,20` ·
    /// `%0,00` — sıfıra yuvarlanan İŞARETSİZ (Server `sayi.rules.ts ›
    /// yuzdeMetni`, KARAR 52 i). Tek biçimleyici `SKSayi.yuzde` (K6 · I-K6-1).
    public static func yuzde(_ pct: Double, dil: SKParaDili) -> String {
        SKSayi.yuzde(pct, dil: dil)
    }

    /// Dilsiz eski yüzde (en-US, `%` sonda) — geçiş sarmalayıcısı, çıktısı
    /// değişmedi. TF 2009 K3: -0,001 → `0.00%` (işaretsiz).
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    public static func yuzde(_ pct: Double) -> String {
        guard pct.isFinite else { return "—" }
        let govde = String(format: "%.2f", abs(pct))
        let isaret = yuzdeYonu(pct) == 0 ? "" : (pct < 0 ? "-" : "+")
        return isaret + govde + "%"
    }

    // ═══ İŞARET YÖNÜ (TF 2009 K3) ════════════════════════════════════════════
    // Renk HAM değerden okununca -0,004 $ kırmızı boyanıp "+$0.00" yazıyordu.
    // Renk, metnin bastığı YUVARLANMIŞ değerin yönünden okunur: `isaretli`
    // cent'e iner (sıfırda `+`), `yuzde` iki haneye (sıfırda işaretsiz).
    // Renk geçidi `skParaYonRengi` / `skYuzdeYonRengi` (SKPiyasaParcalari).
    // Nöbet: `sk_pnl_renk_guard`.

    /// `isaretli`/`metin`in bastığı değerin yönü: cent'e yuvarlanmış tutarın
    /// işareti (-1 · 0 · +1). Sonlu değilse 0.
    public static func yon(_ usd: Double) -> Int {
        guard let sent = mutlakSent(usd), sent != 0 else { return 0 }
        return usd < 0 ? -1 : 1
    }

    /// `yuzde`nin bastığı değerin yönü: iki haneye yuvarlanmış yüzdenin işareti
    /// (yuvarlama `SKSayi` kesin değer kuralı; renk metinle aynı değerden).
    public static func yuzdeYonu(_ pct: Double) -> Int {
        SKSayi.yuzdeYonu(pct)
    }

    // ═══ PnL ÇİFTİ (TF 2009 K3 · KARAR 160 c · X262) ═════════════════════════
    // TF 2009 K3: kart -0,004 $'ı gri "+$0,00" yazıyordu → tutarın işareti ve
    // rengi tutarın cent'e yuvarlanmış değerinden (sıfırın işareti yok, renk
    // nötr) — bu kural KALIR. K3'ün fazlası (tutar $0.00 ise yüzde 0) geri
    // alındı: KARAR 160 (c) ekran gerçek değeri gizlemez; yüzdenin değeri,
    // işareti ve rengi YÜZDENİN KENDİ iki haneye yuvarlanmış değerinden
    // (pilot `PositionPanel.tsx:64-66` «$0.00 · −0.40%»). `isaretli` kural
    // dosyasının vektörü olarak kalır (sıfırda `+`); PnL yüzeyleri `pnl` okur.
    // Nöbet: `sk_pnl_renk_guard` R4.

    /// PnL tutarı: `+$0.75` · `-$0,75` · cent'e sıfır yuvarlanan `$0.00` İŞARETSİZ.
    public static func pnl(_ usd: Double, dil: SKParaDili) -> String {
        yon(usd) == 0 ? metin(usd, dil: dil) : isaretli(usd, dil: dil)
    }

    /// PnL tutarının yanındaki yüzde: KENDİ değeri (KARAR 160 c · X262). Tutar cent'e
    /// sıfır yuvarlansa da yüzde sıfırlanmaz ("$0.00 · -0.40%"); işaret ve renk
    /// `yuzde` / `skYuzdeYonRengi` ile yüzdenin iki haneye yuvarlanmış değerinden.
    /// `tutar` imzada kalır: PnL çiftinin tek kapısı (çağıranlar tek yerden çözülür).
    public static func pnlYuzdesi(_ pct: Double, tutar usd: Double) -> Double {
        _ = usd
        return pct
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
    // `piyasa(_:)` (sabit iki hane) SÖKÜLDÜ (TF 2009 K2): aynı pozisyonun
    // likidasyonu formda `$254.26`, kartta `$169.512` yazıyordu. Piyasa
    // fiyatının TEK biçimleyicisi `fiyat(_:)` — hane `fiyatBasamagi`
    // (KARAR 52 (i)). Nöbet: `sk_likidasyon_kaynak_guard`.

    /// Prototip `priceDigits`: ≥ 1 → 2 · ≥ 0,01 → 5 · altı 8. KARAR 154 (a): 1–1000 bandı
    /// 3 → 2 hane (`$80.770` binlik gibi okunuyordu; SOL adımı 0,01).
    public static func fiyatBasamagi(_ fiyat: Double) -> Int {
        let p = abs(fiyat)
        if p >= 1000 { return 2 }
        if p >= 1 { return 2 }
        if p >= 0.01 { return 5 }
        return 8
    }

    /// Fiyat: EN `$81,108.11` · `$101.19` · `$0.23257` · TR `$81.108,11` ·
    /// `$101,19` (prototip `fmtPrice`; hane `fiyatBasamagi`). Eksi `$`dan önce,
    /// ASCII. Tek biçimleyici `SKSayi.fiyat` (K6 · I-K6-1). Sonlu değilse `—`.
    public static func fiyat(_ fiyat: Double, dil: SKParaDili) -> String {
        SKSayi.fiyat(fiyat, dil: dil)
    }

    /// Dilsiz eski fiyat (en-US) — geçiş sarmalayıcısı, çıktısı değişmedi.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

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
