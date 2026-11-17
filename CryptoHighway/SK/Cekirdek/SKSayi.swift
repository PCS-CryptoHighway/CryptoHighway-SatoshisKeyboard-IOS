//
//  SKSayi.swift
//  CryptoHighway · Satoshi's Keyboard çekirdeği · oyuncu SAYISI (K6 · I-K6-1)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Sanal $ dışındaki her oyuncu sayısının TEK biçimleyicisi (KARAR 52 i ·
//  KARAR 62): piyasa fiyatı, yüzde, kaldıraç, çarpan, taban puan, eksen,
//  adet. Dil ZORUNLU (`SKParaDili`, uygulamanın seçili dili —
//  `AppLocale.paraDili`); varsayılan yok. Kural ve vektör kaynağı Server
//  `sk-cekirdek/sayi.rules.ts` + `tests/icerik/sayi-vektorleri.json` v3
//  (aynası `tools/numbers/sayi-vektorleri.json`, nöbet `sk_sayi_vektor_guard`).
//  Sanal $ `SKSanalDolar.metin/isaretli/kisa/pnl`de kalır (aynı ayraçlar).
//
//    EN `1,234.5` · `$81,108.11` · `+9.38%` · `1.0x` · `1.47x` · `0.1%`
//    TR `1.234,5` · `$81.108,11` · `+%9,38` · `1,0x` · `1,47x` · `%0,1`
//
//  ═══ YUVARLAMA: KESİN DEĞER, YARIM YUKARI ═════════════════════════════════
//  Kural JS `toFixed`tir: sayının KESİN ikili değeri yuvarlanır, tam yarım
//  sıfırdan uzağa gider. İki kestirme yol ölçüldü ve ikisi de tutmadı:
//    · `String(format: "%.Nf")` kesin değeri okur ama tam yarımı ÇİFTE
//      yuvarlar: 0.125 → `0.12` (kural `0.13`), -2.5 → `-2` (kural `-3`).
//    · `(|n|·10^h).rounded(.toNearestOrAwayFromZero)` çarpımda bir kez daha
//      yuvarlar: 0.000012345 (kesin 1.2344999…e-5) ·10^8 = 1234.5 olur →
//      `…1235` (kural `…1234`).
//  `kesin(_:_:)` tam kısmı ayırır (`m - floor(m)` kesindir), kesri 10^h ile
//  çarpar ve çarpımın yuvarlama artığını FMA ile geri alır
//  (`(-p).addingProduct(kesir, s)` = kesir·s − p, tek yuvarlamayla KESİN).
//  Böylece "yarımın üstü mü altı mı" kararı kesin değer üzerinde verilir.
//  Gövde tam sayıdan kurulur (`binlikGrupla`); `NumberFormatter` ayrılmaz.
//
//  ═══ SAF ═════════════════════════════════════════════════════════════════
//  Foundation + `SKParaDili`/`SKSanalDolar.fiyatBasamagi` (SKSanalDolar.swift)
//  + `binlikGrupla` (Extensions&Enums/SymbolFormatting.swift). SwiftUI yok:
//  nöbetler bu dosyayı `swiftc` ile tek başına derler.
//

import Foundation

public enum SKSayi {
    /// Ondalık hanenin üst sınırı: 10^15 < 2^50, kesir çarpımı tam sayıya
    /// kesin iner (FMA artığı |artık| ≤ 1/8).
    public static let enCokHane = 15

    // ═══ SAYI ════════════════════════════════════════════════════════════════

    /// Sayı: EN `1,234.5` · TR `1.234,5` (Server `sayiMetni`). `hane` en az…en
    /// çok ondalık; sondaki sıfır `lowerBound`a kadar düşer. `isaretli` iken
    /// pozitif `+` alır; sıfıra yuvarlanan değer işaretsizdir (`-0` yok).
    /// `gruplama: false` girdi alanı içindir (K7: girdide binlik yok).
    /// Sonlu değilse `—`.
    public static func sayi(_ n: Double, hane: ClosedRange<Int>, dil: SKParaDili,
                            isaretli: Bool = false, gruplama: Bool = true) -> String {
        guard n.isFinite else { return "—" }
        let enAz = min(max(hane.lowerBound, 0), enCokHane)
        let enCok = min(max(hane.upperBound, enAz), enCokHane)
        let (tam, kesirHam) = kesin(n.magnitude, enCok)
        var kesir = kesirHam
        while kesir.count > enAz, kesir.last == "0" { kesir.removeLast() }
        let sifir = tam.allSatisfy { $0 == "0" } && kesir.allSatisfy { $0 == "0" }
        let isaret = sifir ? "" : (n < 0 ? "-" : (isaretli ? "+" : ""))
        return isaret + (gruplama ? grupla(tam, dil.binlik) : tam) + (kesir.isEmpty ? "" : dil.ondalik + kesir)
    }

    /// Sabit hane: `sayi(n, hane: h...h, dil:)`.
    public static func sayi(_ n: Double, hane: Int, dil: SKParaDili) -> String {
        sayi(n, hane: hane...hane, dil: dil)
    }

    // ═══ FİYAT ═══════════════════════════════════════════════════════════════

    /// Piyasa fiyatının SAYISI (`$` yok): EN `81,108.11` · `101.19` · TR
    /// `81.108,11` · `101,19`. Hane `SKSanalDolar.fiyatBasamagi` — tek hane
    /// tablosu (KARAR 52 i). Server `fiyatSayisi`.
    public static func fiyatSayisi(_ f: Double, dil: SKParaDili) -> String {
        sayi(f, hane: SKSanalDolar.fiyatBasamagi(f), dil: dil)
    }

    /// Piyasa fiyatı, `$` önde (sanal $ yeriyle aynı): EN `$81,108.11` ·
    /// `-$5.000` · TR `$81.108,11` · `-$5,000`. Eksi ASCII ve `$`dan ÖNCE
    /// (KARAR 52 d); sıfıra yuvarlanan negatif işaretsiz. Sonlu değilse `—`.
    public static func fiyat(_ f: Double, dil: SKParaDili) -> String {
        fiyat(f, dil: dil, hane: SKSanalDolar.fiyatBasamagi(f))
    }

    /// Hanesi ÇAĞIRANDAN gelen fiyat (aynı `$`/eksi kuralı): sunucu cümle değerinin
    /// `ondalik`ı (Server `sonuc.cumlesi.ts`, pilotun basamağı) · pilot `'$'+fmt(v,2)`.
    public static func fiyat(_ f: Double, dil: SKParaDili, hane: Int) -> String {
        guard f.isFinite else { return "—" }
        let s = sayi(f, hane: hane, dil: dil)
        return s.hasPrefix("-") ? "-$" + s.dropFirst() : "$" + s
    }

    /// Fiyat FARKI (X156): uzaklık · aralık genişliği · ATR · değişim — hane
    /// REFERANS fiyatın (`fiyatBasamagi(referans)`), farkın kendi büyüklüğünün
    /// değil: 900 @ 65.000 → EN `$900.00` · TR `$900,00` (eski `$900.000`
    /// binlik okunuyordu); 0,5 @ 101 → `$0.500`. Referans yoksa ya da sıfır /
    /// sonlu değilse iki hane (dolar tutarı). Aynı `$`/eksi kuralı.
    public static func fark(_ f: Double, referans: Double?, dil: SKParaDili) -> String {
        let hane = referans.flatMap { $0.isFinite && $0 != 0 ? SKSanalDolar.fiyatBasamagi($0) : nil } ?? 2
        return fiyat(f, dil: dil, hane: hane)
    }

    /// Grafik EKSENİ sayısı (K6 notu §3.2, K6-a/b): hane grafik başına sabit
    /// (çağıran `fiyatBasamagi(son kapanış)` verir), `$` yok. Server `eksenSayisi`.
    public static func eksen(_ n: Double, dil: SKParaDili, hane: Int) -> String {
        sayi(n, hane: hane, dil: dil)
    }

    // ═══ YÜZDE ═══════════════════════════════════════════════════════════════

    /// Yüzde (girdi yüzde birimi: 9.38 = %9,38), işaretli, sıfır işaretsiz:
    /// EN `+9.38%` · `-1.20%` · `0.00%` · TR `+%9,38` · `-%1,20` · `%0,00`
    /// (CLDR tr'de `%` önde). Server `yuzdeMetni`. Sonlu değilse `—`.
    public static func yuzde(_ p: Double, dil: SKParaDili, hane: Int = 2) -> String {
        yuzde(p, dil: dil, hane: hane...hane)
    }

    /// Değişken haneli yüzde (sondaki sıfır düşer): 6.3 · `0...2` → EN `+6.3%`
    /// · TR `+%6,3`; 6 → `+6%` · `+%6`. İşaret kuralı `yuzde` ile aynı.
    public static func yuzde(_ p: Double, dil: SKParaDili, hane: ClosedRange<Int>) -> String {
        guard p.isFinite else { return "—" }
        let govde = sayi(p.magnitude, hane: hane, dil: dil)
        let isaret = govdeSifir(govde) ? "" : (p < 0 ? "-" : "+")
        return dil == .tr ? isaret + "%" + govde : isaret + govde + "%"
    }

    /// Yüzdenin GÖVDESİ: `%` ve `+` yok (negatif ASCII `-` taşır): EN `2.35` ·
    /// TR `2,35`. TR `%%%@` dizelerine `%@` ile girer (`AppLocale.t` dizeye
    /// `%f` almaz; K6 notu §2.2.5).
    public static func yuzdeGovde(_ p: Double, dil: SKParaDili, hane: Int = 2) -> String {
        sayi(p, hane: hane, dil: dil)
    }

    /// İşaretsiz yüzde (`+` yok; negatif ASCII `-` en önde, `yuzde`/`bps`/Server
    /// `yuzdeMetni`/pilot `CK.yuzde` ile aynı): EN `0.20%` · `-1.20%` · TR `%0,20` ·
    /// `-%1,20` (TR'de `%-` yok). Sonlu değilse yalnız `—` (X368; eskiden `%—`).
    /// Train karneleri, cümle `yuzde` türü ve oda yüzdesinin TEK biçimleyicisi
    /// (P08 KUYRUK #5, DENETIM-INIS-IP08b Z4; nöbet `sk_yuzde_tek`).
    public static func yuzdeIsaretsiz(_ p: Double, dil: SKParaDili, hane: Int = 2) -> String {
        yuzdeIsaretsiz(p, dil: dil, hane: hane...hane)
    }

    /// Değişken haneli işaretsiz yüzde (sondaki sıfır düşer): 2 · `0...1` → EN `2%` · TR `%2`.
    public static func yuzdeIsaretsiz(_ p: Double, dil: SKParaDili, hane: ClosedRange<Int>) -> String {
        yuzdeYeri(sayi(p, hane: hane, dil: dil), dil: dil)
    }

    /// Hazır sayı metnine `%`ı dilin yerine koyar (CLDR tr'de önde): EN `41%` · TR `%41`.
    /// Baştaki `-` `%`ın da önünde kalır: TR `-%1,20` (kanonik, orkestra 938ef051).
    /// X368: bilinmeyen gövde («—», sonlu olmayan girdi) `%` almaz — bilinmeyen yüzde yalnız «—» (X346 · Server
    /// `yuzdeMetni` sonlu değilse «—»); eskiden EN `—%` · TR `%—` basılıyordu.
    public static func yuzdeYeri(_ govde: String, dil: SKParaDili) -> String {
        if govde == "—" { return govde }
        if govde.hasPrefix("-") { return "-" + yuzdeYeri(String(govde.dropFirst()), dil: dil) }
        return dil == .tr ? "%" + govde : govde + "%"
    }

    // ═══ KISA ADET (KARAR 52 f+i · KARAR 158 a) ═══════════════════════════════
    // Adet (taban birim hacim, alınan / satılan) `$`sız kısa biçim — pilot `CK.kisaAdet(n, {dM: 2, alt: |n| ≥ 100 ? 0 : 2})`:
    // ≥ 1e12 `T`/`Tn` 2 hane · ≥ 1e9 `B`/`Mr` 2 · ≥ 1e6 `M`/`Mn` 2 · ≥ 1e3 `K`/`B` 1 · 100–999 0 hane · < 100 2 hane; yuvarlama
    // AŞAĞI (pilot `Math.floor`, yarım-yukarı değil). Harfler `SKParaDili.harfler` (TR U+00A0 + harf). Tek biçimleyici.

    private static func kisaAdetDilimi(_ buyuk: Double) -> (bolen: Double, hane: Int, harf: Int) {
        switch buyuk {
        case 1e12...: return (1e12, 2, 4)
        case 1e9...: return (1e9, 2, 3)
        case 1e6...: return (1e6, 2, 2)
        case 1e3...: return (1e3, 1, 1)
        case 100...: return (1, 0, 0)
        default: return (1, 2, 0)
        }
    }

    private static func kisaAdet(_ n: Double, dilim d: (bolen: Double, hane: Int, harf: Int), dil: SKParaDili) -> String {
        let olcek = pow(10, Double(d.hane))
        let v = ((n.magnitude / d.bolen) * olcek + 1e-9).rounded(.down) / olcek
        return (n < 0 && v > 0 ? "-" : "") + sayi(v, hane: d.hane, dil: dil) + dil.harfler[d.harf]
    }

    /// Tek adet: 44.68 → `44.68` · 412.9 → `412` · 51 234.56 → EN `51.2K` · TR `51,2 B`. Sonlu değilse `—`.
    public static func kisaAdet(_ n: Double, dil: SKParaDili) -> String {
        guard n.isFinite else { return "—" }
        return kisaAdet(n, dilim: kisaAdetDilimi(n.magnitude), dil: dil)
    }

    /// Adet ÇİFTİ (KARAR 158 a, KARAR 154 b emsali): hane ve harf çiftin BÜYÜĞÜNDEN — aynı roldeki iki sayı aynı hanede:
    /// `25,61 / 19,07` · `412 / 99` · `51,2 B / 48,0 B`. Biri sonlu değilse ikisi de `—`.
    public static func kisaAdetCifti(_ a: Double, _ b: Double, dil: SKParaDili) -> (String, String) {
        guard a.isFinite, b.isFinite else { return ("—", "—") }
        let d = kisaAdetDilimi(max(a.magnitude, b.magnitude))
        return (kisaAdet(a, dilim: d, dil: dil), kisaAdet(b, dilim: d, dil: dil))
    }

    /// `yuzde`nin bastığı değerin yönü (-1 · 0 · +1): `hane`ye yuvarlanmış
    /// yüzdenin işareti. Renk metinle aynı değerden okunur (TF 2009 K3).
    public static func yuzdeYonu(_ p: Double, hane: Int = 2) -> Int {
        guard p.isFinite, !govdeSifir(sayi(p.magnitude, hane: hane, dil: .en)) else { return 0 }
        return p < 0 ? -1 : 1
    }

    /// Taban puan → yüzde, işaretsiz, sondaki sıfır düşer: 10 → EN `0.1%` ·
    /// TR `%0,1`; 150 → `1.5%` · `%1,5`; 100 → `1%` · `%1`.
    public static func bps(_ b: Double, dil: SKParaDili, hane: ClosedRange<Int> = 0...2) -> String {
        guard b.isFinite else { return "—" }
        let s = sayi(b / 100, hane: hane, dil: dil)
        let (isaret, govde) = s.hasPrefix("-") ? ("-", String(s.dropFirst())) : ("", s)
        return dil == .tr ? isaret + "%" + govde : isaret + govde + "%"
    }

    // ═══ KALDIRAÇ · ÇARPAN (KARAR 62) ═══════════════════════════════════════

    /// Kaldıraç (KARAR 62 a, b): sayı + küçük ASCII `x`, sonda, boşluksuz:
    /// EN `1.0x` · `12.5x` · `250x` (hane 0) · TR `1,0x` · `12,5x`. Server
    /// `kaldiracMetni`. Sonlu değilse `—`.
    public static func kaldirac(_ x: Double, dil: SKParaDili, hane: Int = 1) -> String {
        guard x.isFinite else { return "—" }
        return sayi(x, hane: hane, dil: dil) + "x"
    }

    /// Kaldıraç DIŞI çarpan (KARAR 62 c): kombo, seri, ödül, nadirlik — aynı
    /// glif, sonda `x`; `×` ve önde x yok. Varsayılan 0–2 hane: EN `1.47x` ·
    /// `3x` · TR `1,47x`. Server `carpanMetni`. Sonlu değilse `—`.
    public static func carpan(_ x: Double, dil: SKParaDili, hane: ClosedRange<Int> = 0...2) -> String {
        guard x.isFinite else { return "—" }
        return sayi(x, hane: hane, dil: dil) + "x"
    }

    // ═══ DİZE ════════════════════════════════════════════════════════════════

    /// Ondalık DİZE (`"84409.83"`, coin miktarı `"1234.56789012"`) → dilin
    /// ayracıyla, float'a çevirmeden (hane ve değer bayt bayt korunur):
    /// EN `84,409.83` · TR `84.409,83`. Sayı biçiminde değilse olduğu gibi
    /// döner. Server `sayiDizesiMetni`.
    public static func dize(_ s: String, dil: SKParaDili) -> String {
        let d = s.trimmingCharacters(in: .whitespacesAndNewlines)
        var govde = Substring(d)
        let eksi = govde.first == "-"
        if eksi { govde = govde.dropFirst() }
        let parca = govde.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false)
        let rakam: (Substring) -> Bool = { !$0.isEmpty && $0.allSatisfy { ("0"..."9").contains($0) } }
        guard let tamHam = parca.first, rakam(tamHam), parca.count == 1 || rakam(parca[1]) else { return s }
        let kesir = parca.count == 2 ? String(parca[1]) : ""
        let sifir = (tamHam + kesir).allSatisfy { $0 == "0" }
        var tam = String(tamHam.drop { $0 == "0" })
        if tam.isEmpty { tam = "0" }
        return (eksi && !sifir ? "-" : "") + grupla(tam, dil.binlik) + (kesir.isEmpty ? "" : dil.ondalik + kesir)
    }

    // ═══ İÇ ══════════════════════════════════════════════════════════════════

    /// `m` (≥ 0, sonlu) → tam basamaklar + `h` haneli kesir; yuvarlama KESİN
    /// değer üzerinde, tam yarım yukarı (JS `toFixed`, başlıktaki ölçüm).
    static func kesin(_ m: Double, _ h: Int) -> (tam: String, kesir: String) {
        let ust = m.rounded(.down)
        let alt = m - ust                       // kesin: m - floor(m)
        guard ust < 9.0e18 else {
            // 2^63 üstü çift zaten tam sayıdır (ulp ≥ 2048): kesir 0, `%.0f` kesin basar.
            return (String(format: "%.0f", ust), String(repeating: "0", count: h))
        }
        var tam = UInt64(ust)
        var kesir: UInt64 = 0
        if h == 0 {
            if alt >= 0.5 { tam += 1 }          // 0.5 çiftte kesin; ≥ yarım yukarı
        } else {
            let s = pow(10.0, Double(h))        // h ≤ 15: kesin
            let p = alt * s
            let artik = (-p).addingProduct(alt, s)   // alt·s − p, kesin
            let q = p.rounded(.down)
            let r = p - q                       // kesin
            // r ≥ 1/4 iken r − 1/2 kesindir (Sterbenz); r < 1/4 iken toplam zaten
            // negatiftir (|artık| ≤ 1/8). Toplamın İŞARETİ kesin toplamınkidir.
            let yukari = (r - 0.5) + artik >= 0
            kesir = UInt64(q) + (yukari ? 1 : 0)
            let tavan = UInt64(s)
            if kesir >= tavan { kesir -= tavan; tam += 1 }
        }
        let k = h == 0 ? "" : String(kesir)
        return (String(tam), String(repeating: "0", count: max(0, h - k.count)) + k)
    }

    /// Tam basamak dizesini gruplar (`"1234567"` → `1,234,567`). Int64'e
    /// sığan tam `binlikGrupla`dan geçer (tek gruplayıcı); sığmayan dize yolu.
    static func grupla(_ tam: String, _ binlik: String) -> String {
        if let n = Int64(tam) { return binlikGrupla(n, binlik) }
        let r = Array(tam)
        var out = ""
        for (i, ch) in r.enumerated() {
            if i > 0 && (r.count - i) % 3 == 0 { out += binlik }
            out.append(ch)
        }
        return out
    }

    private static func govdeSifir(_ govde: String) -> Bool {
        !govde.contains { ("1"..."9").contains($0) }
    }
}
