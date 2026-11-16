//
//  SKP12Karnesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P12 «Loss mirror / Kayıp aynası» karne (kare 4–5) · kalıp `tp-sl-tur`
//
//  ═══ NE (P12-PLAN §2 kare 4–5 · §3 uçlar `karne` · I-P12b kabulü) ═══════════════════════════════════════════════
//  Sunucunun karnesi (`sefer.karne ?? sefer.araKarne`, Server `p12Karne`: `n · w · l · hw · hl · oran · h · hwN · hwTp ·
//  hwBitti · hwIzleniyor · hwVoid · hlN · hlSl · hlBitti · hlIzleniyor · hlVoid · izleniyor · brutP1x · ucretP1x ·
//  netP1x · void · kalan · turlar[] {i, res, sureS, netP1x, sonra, sonraMs} · sonTur · cumle`; `puan` YOK, d1 K3),
//  pilot P12-T067 kare 4 (:130-152, `draw()` :594-608, `fillCard` :619-631) sırasıyla:
//    · AYNA (`SKP12Aynasi`, PROGRESS kartıyla AYNI bileşen — §4 S4): rozet `n / N` · HELD · WINS / HELD · LOSSES (iki
//      büyük süre, çubuk, «n rounds») · LOSS ÷ WIN · HOLD (`oran`, vurgu) · CLOSED BY HAND `h / n` · HAND WIN → TP LATER
//      `hwTp / hwBitti · k … · v VOID` · HAND LOSS → SL LATER (aynı) · NET RESULT · FEE · %x (P06 rolü).
//    · DEFTER (tek sahip): 10 satır # · ⇥ · HELD · NET · AFTER; açık tur n + 1. satırda (`open` · geçen süre · «…» ·
//      «—»; P11 d1 dersi: VOID sıra harcamaz); boş satır «—». SONRA «—» `res`'ten türer (d1 K4): `res ≠ HAND` → «—» ·
//      `HAND ∧ sonra null` → «…» · TP amber · SL zarar · VOID soluk.
//    · alt satır «n rounds left» (sunucunun `kalan`ı, çoğul) + « VOID: n».
//    · S2 emsali: sefer sürerken ve cümle yokken bekleme satırı (P01 sözleri, `.karakter`); cümle `SKKarne` ›
//      `SKOgretmenCumlesi`'nde (yalnız BITTI).
//
//  ═══ HESAP YOK (§3.12 · KARAR 61 · `sk_train_guard` T1) ═══════════════════════════════════════════════════════════
//  Sayıların hepsi sunucunun (süre, oran, sayılar, `kalan`, `sonra`). İstemci yalnız biçimler. Gösterim istisnaları:
//  çubuk uzunluğu (büyük olana oranı, I-P12b kabulü «gösterim istisnası, T1 satırı») · ms → sn birim çevrimi · açık
//  turun geçen süresi (sunucunun `girisMs`i, P01 tuşu emsali) · açık satırın yeri `n + 1`. Alan yoksa «—» (soluk).
//
//  ═══ SAF KATMAN ═══════════════════════════════════════════════════════════════════════════════════════════════════
//  `P12-SAF:BAS … P12-SAF:SON` yalnız Foundation (nöbet `sk_p12_karne_guard` keser, swiftc probe ile Server S-P12-2'nin
//  gerçek `p12Karne` fikstürüyle derler; P11 `sk_p11_karne_guard` emsali — plan §3'teki `sk_p12_ayna_guard` bu nöbettir).
//  Anahtarlar Server S-P12-1/2 kataloğunun (`sk.train.p12.*`, iOS'ta doğan yok); rol sözleri (bekleme) P01'in.
//  PROGRESS kartı (`SKTrainIlerleme`) aynı `SKP12Aynasi`'yı Server'ın `kayipAynasi` alt kümesiyle çizer (`hwN`/`hlN` yok →
//  `sonraSayimi` «biri > 0» yargısı; nöbet alt kümenin tam karneyle aynı satırları verdiğini sınar).
//

import SwiftUI

// P12-SAF:BAS
/// P12 karnesinin sunumu — girdi sunucunun karnesi (+ süren turun giriş anı), çıktı hazır dize + rol.
enum SKP12KarneSunum {
    enum Rol: String, Equatable {
        case metin, soluk, veri, kazanc, zarar, vurgu, amber
    }

    /// Ortak defter rolü → karne rolü (TP/SL ve $ yönü Train'in tek tablosundan: `SKDefterSunum.seviyeRolu` · `yonRolu`).
    static func rol(_ d: SKDefterRol) -> Rol {
        switch d {
        case .amber: return .amber
        case .zarar: return .zarar
        case .veri: return .veri
        case .vurgu: return .vurgu
        case .soluk: return .soluk
        case .govde, .etiket: return .metin
        }
    }

    struct Hucre: Equatable {
        let metin: String
        let rol: Rol
    }

    /// Ayna kartı (pilot `fillCard`). Karne yoksa (`n` yok ya da 0) bütün değerler «—», çubuklar boş.
    struct Ayna: Equatable {
        let rozet: String
        let tutmaKazanc: Hucre
        let tutmaKayip: Hucre
        /// «n rounds» (kazanç · kayıp tur sayısı, çoğul); karne yoksa «—».
        let kazancSayisi: String
        let kayipSayisi: String
        /// Çubuk uzunluğu 0…1 (büyük olan 1; gösterim istisnası).
        let cubukKazanc: Double
        let cubukKayip: Double
        let oran: Hucre
        let elle: Hucre
        let elleKazancTp: Hucre
        let elleKayipSl: Hucre
        let net: Hucre
        /// Pilot `FEE · 0.1%` (P06 karne rolü): etiket dersin `FEE` oranıyla, değer ödenen ücret (−$, zarar).
        let ucretEtiketi: String
        let ucret: Hucre
    }

    /// Defter satırı: # · ⇥ · TUTMA · NET · SONRA (pilot `.dft` sütun sırası).
    struct DefterSatiri: Equatable {
        let hucreler: [Hucre]
        let acik: Bool
    }

    struct Defter: Equatable {
        let satirlar: [DefterSatiri]
        /// «n rounds left …» + « VOID: n»; ikisi de yoksa `nil`.
        let altSatir: String?
    }

    /// Sözlük: uygulamada `AppLocale`, sınavda `Localizable.strings` + stringsdict.
    struct Sozluk {
        let dil: SKParaDili
        let t: (_ anahtar: String, _ varsayilan: String) -> String
        let cogul: (_ anahtar: String, _ metinler: [String], _ n: Int) -> String
    }

    /// Satır üst sınırı (sunucudan aşırı hedef/`i` gelirse döngü/tuzak yok; P11 d1 dersi).
    static let azamiSatir = 100
    /// Süre üst sınırı (sn; `Int` tuzağı yok).
    static let azamiSure: Double = 1_000_000_000

    // MARK: Ayna

    static func ayna(_ k: [String: SKHamJSON]?, hedef: Int?, ucretOrani: Double?, soz: Sozluk) -> Ayna {
        let dil = soz.dil
        let z = k ?? [:]
        let n = sayi(z["n"])
        let oynandi = (n ?? 0) > 0
        let hw = oynandi ? sayi(z["hw"]) : nil
        let hl = oynandi ? sayi(z["hl"]) : nil
        let enBuyuk = max(hw ?? 0, hl ?? 0)
        // Gösterim istisnası (I-P12b kabulü): çubuk = süre ÷ büyük olan; ikisi de yoksa boş.
        let cubuk: (Double?) -> Double = { x in
            guard let x, enBuyuk > 0, x > 0 else { return 0 }
            return min(x / enBuyuk, 1)
        }
        let rozet: String = n.map { x in hedef.map { tam(x, dil) + " / " + tam(Double($0), dil) } ?? tam(x, dil) } ?? "—"
        return Ayna(
            rozet: rozet,
            tutmaKazanc: hucre(hw, .metin) { sure(ms: $0) },
            tutmaKayip: hucre(hl, .metin) { sure(ms: $0) },
            kazancSayisi: oynandi ? turSayisi(sayi(z["w"]), soz: soz) : "—",
            kayipSayisi: oynandi ? turSayisi(sayi(z["l"]), soz: soz) : "—",
            cubukKazanc: cubuk(hw),
            cubukKayip: cubuk(hl),
            // Pilot `kat(r)` → KARAR 62 c çarpan glifi (sonda ASCII `x`, `×` yok): EN `2.1x` · TR `2,1x`.
            oran: oynandi ? hucre(sayi(z["oran"]), .vurgu) { SKSayi.carpan($0, dil: dil, hane: 1...1) } : bos,
            elle: oynandi ? (sayi(z["h"]).map { Hucre(metin: tam($0, dil) + " / " + tam(n ?? 0, dil), rol: .metin) } ?? bos) : bos,
            elleKazancTp: oynandi ? sonraSayimi(n: sayi(z["hwN"]), isabet: sayi(z["hwTp"]), bitti: sayi(z["hwBitti"]),
                                                izleniyor: sayi(z["hwIzleniyor"]), void: sayi(z["hwVoid"]), soz: soz) : bos,
            elleKayipSl: oynandi ? sonraSayimi(n: sayi(z["hlN"]), isabet: sayi(z["hlSl"]), bitti: sayi(z["hlBitti"]),
                                               izleniyor: sayi(z["hlIzleniyor"]), void: sayi(z["hlVoid"]), soz: soz) : bos,
            net: oynandi ? para(sayi(z["netP1x"]), dil) : bos,
            ucretEtiketi: String(format: soz.t("sk.train.p12.ucretYuzde", "FEE · %@"),
                                 ucretOrani.map { SKSayi.bps($0 * 10_000, dil: dil) } ?? "—"),
            // X198 · ücret −$ değeri: renk BASILAN değerden (`para` → `yonRolu`; sente sıfır «$0.00» soluk, ham `> 0` değil).
            ucret: oynandi ? para(sayi(z["ucretP1x"]).map { -$0 }, dil) : bos)
    }

    /// Pilot `fillCard` `wt`/`ls`: `isabet / bitti` + « · k …» (hâlâ izleniyor) + « · v VOID» (sonrası okunamadı); ikisi
    /// de paydaya girmez (Onay 131 DÜZELT-1). Elle kapanan o tarafta tur yoksa «—».
    private static func sonraSayimi(n: Double?, isabet: Double?, bitti: Double?, izleniyor: Double?, void: Double?,
                                    soz: Sozluk) -> Hucre {
        let dil = soz.dil
        guard let isabet, let bitti else { return bos }
        // O tarafta elle kapanan var mı: karnede `hwN`/`hlN`; PROGRESS aynasında (Server `KayipAynasiDtoSemasi`, d1 K9) bu
        // alan yok → aynı yargı sunucunun üç sayısından «biri > 0» (toplama yok; pilot `s.hwN ? … : '—'`, hwN = üçünün
        // birleşimi). Nöbet: aynı karnenin alt kümesi tam karneyle aynı ayna satırını verir.
        guard n.map({ $0 > 0 }) ?? [bitti, izleniyor ?? 0, void ?? 0].contains(where: { $0 > 0 }) else { return bos }
        var s = tam(isabet, dil) + " / " + tam(bitti, dil)
        if let w = izleniyor, w > 0 { s += " · " + tam(w, dil) + " …" }
        if let v = void, v > 0 { s += " · " + tam(v, dil) + " " + soz.t("sk.train.p12.void", "VOID") }
        return Hucre(metin: s, rol: .metin)
    }

    private static func turSayisi(_ x: Double?, soz: Sozluk) -> String {
        guard let x, x >= 0, x <= azamiSure, x == x.rounded() else { return "—" }
        return soz.cogul("sk.train.p12.turSayisi", [tam(x, soz.dil)], Int(x))
    }

    // MARK: Defter

    /// Açık turun defter sırası: sunucunun kapanan tur sayısı `n` + 1 (`n` yoksa gelen kapanış satırı sayısı); hedef
    /// doluysa satır yok (P11 `acikSirasi` ile aynı kural).
    static func acikSirasi(n: Double?, kapanan: Int, hedef: Int?) -> Int? {
        let k = n.flatMap { $0 >= 0 && $0 == $0.rounded() && $0 < Double(azamiSatir) ? Int($0) : nil } ?? kapanan
        let sira = k + 1
        if let hedef, sira > min(hedef, azamiSatir) { return nil }
        return sira <= azamiSatir ? sira : nil
    }

    static func defter(_ k: [String: SKHamJSON]?, hedef: Int?, acikGirisMs: Double?, acikVar: Bool, simdiMs: Double,
                       soz: Sozluk) -> Defter {
        let dil = soz.dil
        let z = k ?? [:]
        let n = sayi(z["n"])
        let turlar: [Int: [String: SKHamJSON]] = Dictionary((dizi(z["turlar"]) ?? []).compactMap { v -> (Int, [String: SKHamJSON])? in
            let o = nesne(v)
            guard let i = sayi(o["i"]), i >= 1, i <= Double(azamiSatir), i == i.rounded() else { return nil }
            return (Int(i), o)
        }, uniquingKeysWith: { a, _ in a })
        let acikSira = acikVar ? acikSirasi(n: n, kapanan: turlar.count, hedef: hedef) : nil
        let satirSayisi = hedef.map { min(max($0, 0), azamiSatir) } ?? max(turlar.keys.max() ?? 0, acikSira ?? 0)
        let satirlar: [DefterSatiri] = satirSayisi > 0 ? (1...satirSayisi).map { i in
            if let t = turlar[i] { return kapananSatir(i, t, soz: soz) }
            if acikSira == i { return acikSatir(i, girisMs: acikGirisMs, simdiMs: simdiMs, soz: soz) }
            return DefterSatiri(hucreler: [Hucre(metin: tam(Double(i), dil), rol: .soluk)] + Array(repeating: bos, count: 4), acik: false)
        } : []
        return Defter(satirlar: satirlar, altSatir: altSatir(kalan: sayi(z["kalan"]), void: sayi(z["void"]), soz: soz))
    }

    private static func kapananSatir(_ i: Int, _ t: [String: SKHamJSON], soz: Sozluk) -> DefterSatiri {
        let dil = soz.dil
        let res = metin(t["res"])
        return DefterSatiri(hucreler: [
            Hucre(metin: tam(Double(i), dil), rol: .soluk),
            cikisHucresi(res, soz: soz),
            hucre(sayi(t["sureS"]), .metin) { SKM3Bicim.gecen(TimeInterval(min($0, azamiSure))) },
            para(sayi(t["netP1x"]), dil),
            sonraHucresi(res: res, sonra: t["sonra"], soz: soz),
        ], acik: false)
    }

    /// ⇥ sütunu: TP amber · SL zarar (Train'in tek seviye tablosu) · HAND «HAND/ELLE» veri (seviye değil → `seviyeRolu`
    /// nil → `veri`, plan §2 rol notu) · tanınmayan «—».
    static func cikisHucresi(_ res: String?, soz: Sozluk) -> Hucre {
        guard let res else { return bos }
        if res == "HAND" { return Hucre(metin: soz.t("sk.train.p12.elle", "HAND"), rol: .veri) }
        return SKDefterSunum.seviyeRolu(cikis: res).map { Hucre(metin: res, rol: rol($0)) } ?? bos
    }

    /// SONRA sütunu (d1 K4: anlam `res`'le okunur): `res ≠ HAND` → «—» (fiyat kapattı, izleme yok) · `HAND ∧ null` →
    /// «…» (izleniyor) · TP amber · SL zarar · VOID soluk · tanınmayan değer «—».
    static func sonraHucresi(res: String?, sonra: SKHamJSON?, soz: Sozluk) -> Hucre {
        guard res == "HAND" else { return bos }
        switch sonra {
        case .metin(let s)?:
            if s == "VOID" { return Hucre(metin: soz.t("sk.train.p12.void", "VOID"), rol: .soluk) }
            return SKDefterSunum.seviyeRolu(cikis: s).map { Hucre(metin: s, rol: rol($0)) } ?? bos
        case .yok?, nil:
            return Hucre(metin: "…", rol: .soluk)
        default:
            return bos
        }
    }

    /// Pilot :602 süren tur: # · `open` (veri) · geçen süre (soluk) · «…» · «—».
    private static func acikSatir(_ i: Int, girisMs: Double?, simdiMs: Double, soz: Sozluk) -> DefterSatiri {
        let sure = girisMs.map { SKM3Bicim.gecen(TimeInterval(gecenSaniye(girisMs: $0, simdiMs: simdiMs))) } ?? "—"
        return DefterSatiri(hucreler: [
            Hucre(metin: tam(Double(i), soz.dil), rol: .soluk),
            Hucre(metin: soz.t("sk.train.p12.defter.acik", "open"), rol: .veri),
            Hucre(metin: sure, rol: .soluk),
            Hucre(metin: "…", rol: .soluk),
            bos,
        ], acik: true)
    }

    /// Pilot :608 `${N-n} rounds left …` — sayı sunucunun `kalan`ı (P12 sözleşmesi; istemci çıkarmaz) + ` VOID: n`.
    private static func altSatir(kalan: Double?, void: Double?, soz: Sozluk) -> String? {
        let dil = soz.dil
        var parca: [String] = []
        if let kalan, kalan > 0, kalan < Double(azamiSatir), kalan == kalan.rounded() {
            parca.append(soz.cogul("sk.train.p12.kalan", [tam(kalan, dil)], Int(kalan)))
        }
        if let v = void, v > 0 {
            parca.append(String(format: soz.t("sk.train.p12.voidSayisi", "VOID: %@"), tam(v, dil)))
        }
        return parca.isEmpty ? nil : parca.joined(separator: " ")
    }

    /// Bekleme satırı (P11 S2 emsali; pilot :615-616): yalnız sefer sürerken ve sunucunun cümlesi yokken.
    static func bekleme(seferAcik: Bool, karne k: [String: SKHamJSON]?, bitenTur: Int, hedef: Int?, soz: Sozluk) -> String? {
        guard seferAcik, (dizi(k?["cumle"]) ?? []).isEmpty, let hedef else { return nil }
        let dil = soz.dil
        let h = tam(Double(hedef), dil)
        let ilk = String(format: soz.t("sk.train.p01.karakter.bekliyor", "The sentence comes after round %@, from your own numbers."), h)
        return ilk + "\n" + String(format: soz.t("sk.train.p01.karakter.sayac", "%1$@ / %2$@ rounds so far."), tam(Double(bitenTur), dil), h)
    }

    // MARK: Biçim

    static let bos = Hucre(metin: "—", rol: .soluk)

    static func hucre(_ x: Double?, _ rol: Rol, _ bicim: (Double) -> String) -> Hucre {
        x.map { Hucre(metin: bicim($0), rol: rol) } ?? bos
    }

    /// Tutma süresi (sunucunun ms'i → sn birim çevrimi; pilot `mmss` aşağı yuvarlar → `SKM3Bicim.gecen`).
    static func sure(ms: Double) -> String {
        SKM3Bicim.gecen(TimeInterval(min(max(ms, 0) / 1000, azamiSure)))
    }

    /// İşaretli $ (pilot `sg`) — P1X birim çevirisi; renk yönden (`SKDefterSunum.yonRolu`).
    static func para(_ p1x: Double?, _ dil: SKParaDili) -> Hucre {
        guard let p1x else { return bos }
        let usd = SKTrainPara.dolar(ortalama: p1x)
        return Hucre(metin: SKSanalDolar.pnl(usd, dil: dil), rol: rol(SKDefterSunum.yonRolu(usd)))
    }

    static func tam(_ x: Double, _ dil: SKParaDili) -> String { SKSayi.sayi(x, hane: 0, dil: dil) }

    static func gecenSaniye(girisMs: Double, simdiMs: Double) -> Int {
        let s = min((simdiMs - girisMs) / 1000, azamiSure)
        guard s.isFinite, s > 0 else { return 0 }
        return Int(s.rounded(.down))
    }

    private static func nesne(_ v: SKHamJSON?) -> [String: SKHamJSON] {
        if case .nesne(let o)? = v { return o }
        return [:]
    }

    private static func dizi(_ v: SKHamJSON?) -> [SKHamJSON]? {
        if case .dizi(let a)? = v { return a }
        return nil
    }

    private static func metin(_ v: SKHamJSON?) -> String? {
        if case .metin(let s)? = v { return s }
        return nil
    }

    private static func sayi(_ v: SKHamJSON?) -> Double? {
        guard case .sayi(let n)? = v, n.isFinite else { return nil }
        return n
    }
}
// P12-SAF:SON

// MARK: - Görünüm

/// P12 karne bölümü (`SKKalipKarnesi` › `case "P12"`): ayna + defter + bekleme satırı.
struct SKP12Karnesi: View {
    let karne: [String: SKHamJSON]
    var hedef: Int? = nil
    var seferAcik = false
    var bitenTur = 0
    /// Süren turun giriş anı (sunucunun `gorunurDurum.girisMs`i); açık tur yoksa `acikVar` false.
    var acikVar = false
    var acikGirisMs: Double? = nil
    var ucretOrani: Double? = nil
    /// Sabit «şimdi» (ms) — yalnız tek kare çizimi (375 pt ölçümü): verilirse saniyelik TimelineView kurulmaz.
    var sabitSimdiMs: Double? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            SKP12Aynasi(ayna: SKP12KarneSunum.ayna(karne, hedef: hedef, ucretOrani: ucretOrani, soz: .uygulama))
            if let sabitSimdiMs {
                defter(simdiMs: sabitSimdiMs)
            } else if acikVar, acikGirisMs != nil {
                SKSayacTakvimi(CountdownSchedule(deadline: nil, saniyelik: true)) { an in
                    defter(simdiMs: SKTrainZaman.simdi(an.date).timeIntervalSince1970 * 1000)
                }
            } else {
                defter(simdiMs: SKTrainZaman.simdi(Date()).timeIntervalSince1970 * 1000)
            }
            if let b = SKP12KarneSunum.bekleme(seferAcik: seferAcik, karne: karne, bitenTur: bitenTur, hedef: hedef, soz: .uygulama) {
                SKKarakterSatiri(metin: b)
            }
        }
    }

    private func defter(simdiMs: Double) -> some View {
        let d = SKP12KarneSunum.defter(karne, hedef: hedef, acikGirisMs: acikGirisMs, acikVar: acikVar, simdiMs: simdiMs, soz: .uygulama)
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: AppLocale.t("sk.train.p12.defter", value: "Round ledger"))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
            SKP12DefterSatiri(hucreler: Self.basliklar.map { SKP12KarneSunum.Hucre(metin: $0, rol: .soluk) }, baslik: true)
            ForEach(Array(d.satirlar.enumerated()), id: \.offset) { _, s in
                SKP12DefterSatiri(hucreler: s.hucreler, baslik: false)
            }
            if let alt = d.altSatir {
                Text(verbatim: alt).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Pilot `.dft` başlığı: # · ⇥ · HELD/TUTMA · NET · AFTER/SONRA.
    private static var basliklar: [String] {
        ["#", "⇥", AppLocale.t("sk.train.p12.tutma", value: "HELD"),
         AppLocale.t("sk.train.etiket.netKisa", value: "NET"), AppLocale.t("sk.train.p12.sutun.sonra", value: "AFTER")]
    }

    /// Rol → renk (P06–P11 karnesiyle aynı tablo).
    static func renk(_ r: SKP12KarneSunum.Rol) -> Color {
        switch r {
        case .metin: return .rdlMetin
        case .soluk: return .rdlSoluk
        case .veri: return .rdlVeri
        case .kazanc: return .rdlKazanc
        case .zarar: return .rdlZarar
        case .vurgu: return .rdlVurgu
        case .amber: return .rdlAmber
        }
    }
}

/// Kayıp aynası kartı — oynatıcı karnesi ile PROGRESS kartı AYNI bileşen (§4 S4; PROGRESS bağı I-P12a-1 ilerleme
/// DTO'su `kayipAynasi` gelince, P02 `SKKisiselSureSatiri` emsali).
struct SKP12Aynasi: View {
    let ayna: SKP12KarneSunum.Ayna

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: AppLocale.t("sk.train.p12.ayna", value: "Loss mirror"))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                Spacer(minLength: 0)
                SKRozet(metin: ayna.rozet, renk: .rdlSoluk)
            }
            HStack(alignment: .top, spacing: normalizeWidth(8)) {
                taraf(AppLocale.t("sk.train.p12.tutmaKazanc", value: "HELD · WINS"), ayna.tutmaKazanc, ayna.cubukKazanc,
                      .rdlVeri, ayna.kazancSayisi)
                taraf(AppLocale.t("sk.train.p12.tutmaKayip", value: "HELD · LOSSES"), ayna.tutmaKayip, ayna.cubukKayip,
                      .rdlZarar, ayna.kayipSayisi)
            }
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                satir(AppLocale.t("sk.train.p12.oran", value: "LOSS ÷ WIN · HOLD"), ayna.oran)
                satir(AppLocale.t("sk.train.p12.elleKapanan", value: "CLOSED BY HAND"), ayna.elle)
                satir(AppLocale.t("sk.train.p12.elleKazancTp", value: "HAND WIN → TP LATER"), ayna.elleKazancTp)
                satir(AppLocale.t("sk.train.p12.elleKayipSl", value: "HAND LOSS → SL LATER"), ayna.elleKayipSl)
                satir(AppLocale.t("sk.train.p12.netSonuc", value: "NET RESULT"), ayna.net)
                satir(ayna.ucretEtiketi, ayna.ucret)
            }
        }
    }

    /// Pilot `.ayna .w/.l`: etiket · büyük süre · çubuk (kazanç `veri`, kayıp `zarar`; yeni renk yok) · «n rounds».
    private func taraf(_ etiket: String, _ deger: SKP12KarneSunum.Hucre, _ cubuk: Double, _ renk: Color, _ sayi: String) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: deger.metin).rdlYazi(.buyukDeger).monospacedDigit()
                .foregroundStyle(SKP12Karnesi.renk(deger.rol)).skTekSatir()
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.rdlCizgi)
                    Capsule().fill(renk).frame(width: g.size.width * cubuk)
                }
            }
            .frame(height: normalizeHeight(8))
            Text(verbatim: sayi).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func satir(_ etiket: String, _ h: SKP12KarneSunum.Hucre) -> some View {
        SKKotasyonSatiri(etiket: etiket, deger: h.metin, degerRengi: SKP12Karnesi.renk(h.rol))
    }
}

/// Defter satırı (pilot `.dft`: `16px 44px 54px 1fr 44px`, gap 7 → ritim alfabesinin 6sı, `kap_dili` K4).
private struct SKP12DefterSatiri: View {
    let hucreler: [SKP12KarneSunum.Hucre]
    let baslik: Bool

    private static let genislikler: [CGFloat?] = [16, 44, 54, nil, 44]
    /// Sağa dayalı (pilot `.r`): TUTMA · NET · SONRA.
    private static let saga: Set<Int> = [2, 3, 4]

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(6)) {
            ForEach(Array(hucreler.enumerated()), id: \.offset) { i, h in
                let w = i < Self.genislikler.count ? Self.genislikler[i] : nil
                Text(verbatim: h.metin)
                    .rdlYazi(baslik ? .etiket : .satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(SKP12Karnesi.renk(h.rol))
                    .skTekSatir()
                    .frame(width: w.map(normalizeWidth), alignment: Self.saga.contains(i) ? .trailing : .leading)
                    .frame(maxWidth: w == nil ? .infinity : nil, alignment: Self.saga.contains(i) ? .trailing : .leading)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

extension SKP12KarneSunum.Sozluk {
    static var uygulama: Self {
        .init(dil: AppLocale.paraDili, t: { AppLocale.t($0, value: $1) },
              cogul: { anahtar, metinler, n in AppLocale.cogul(tablo: nil, anahtar, metinler.map { $0 as CVarArg } + [n]) })
    }
}
