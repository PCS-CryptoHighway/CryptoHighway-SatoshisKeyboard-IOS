//
//  SKP09Karnesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P09 tur karnesi (kare 4) + okuma sonuçları (kare 5) · kalıp `rejim`
//
//  ═══ NE (P09-PLAN §2 kare 4–5 · §2.1 · §3 I-P09b) ═══════════════════════════
//  Sunucunun karnesi (`rejimEki.karne`: `tur` = Server `rejimTurKarnesi` + `yer`, `ders` = `rejimDersKarnesi`), pilot
//  P09-T012 `renderF4` (:581-607) ve `renderF5` (:627-650) sırasıyla:
//    · kare 4: `ROUND r · n/3 CLOSED` (okuma yoksa `NO ROUND YET`) · «Your reads» tablosu # · READ · BOX · RESULT ·
//      RIGHT/WRONG + `BOX HEIGHT IN ATR AT LOCK` · READ · SCORED · READ RIGHT · TREND → TREND · RANGE → RANGE · ATR AT
//      LOCK · AVG · «Round close» rozeti DAILY STREAK / VOID · NO DATA / OPEN + satırı · ALL ROUNDS.
//    · kare 5: `AFTER n SCORED READS` (hazır değilse `READ RESULTS`) · READ RIGHT (büyük) · ENDED IN THE BOX · LEFT THE
//      BOX · UNDECIDED · ATR AT LOCK · AVG · hazır değilse dürüst boş hâl «Cümle 3 puanlanmış okumadan sonra … n».
//  Hazır olunca öğretmen cümlesi `SKKarne` › `SKOgretmenCumlesi` yolundan (`ders.cumle` = Server `rejimCumleleri`) —
//  burada ikinci kez yazılmaz. Seri satırı (pilot «Gold · …») ödülden gelir (`SKTrainOdulDTO`, `SKKarne` sefer
//  bölümü); karne yalnız rozetin durumunu taşır. Apple satırı oynatıcının dibinde (`sk.train.kok.apple`).
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1) ════════════════════
//  Her sayı karneden: sayımlar, oranın iki ucu (`dogru` · `puanlanan`), ATR ortalaması ve kutu yüksekliği sunucunun.
//  Burada bölme, toplama, sayma yok; yalnız biçim. Alan yoksa ya da sayı değilse «—»; okuma yokken pilot gibi «—».
//
//  ═══ SAF KATMAN ═════════════════════════════════════════════════════════════
//  `P09-SAF:BAS … P09-SAF:SON` yalnız Foundation: `sk_p09_karne_guard` bloğu keser, swiftc'de probe ile derler ve
//  Server S-P09 kalıbının kendi karnesine (`rejimEki.karne`) karşı pilot kuralıyla EN + TR sınar.
//

import SwiftUI

// P09-SAF:BAS
/// P09 karnesinin sunumu — girdi sunucunun karnesi, çıktı hazır dize + rol.
enum SKP09KarneSunum {
    enum Rol: String, Equatable {
        case metin, soluk, veri, kazanc, zarar, vurgu
    }

    struct Hucre: Equatable {
        let metin: String
        let rol: Rol
    }

    struct Satir: Equatable {
        let etiket: String
        let deger: String
        let rol: Rol
    }

    /// Pilot «Your reads» tablosunun bir satırı: # · okuma · kutu (ATR) · sonuç · doğru/yanlış.
    struct OkumaSatiri: Equatable {
        let no: Hucre
        let okuma: Hucre
        let kutu: Hucre
        let sonuc: Hucre
        let isaret: Hucre
    }

    struct Tur: Equatable {
        /// `ROUND 2 · 1/3 CLOSED` · `NO ROUND YET`.
        let baslik: String
        let okumalar: [OkumaSatiri]
        let sayilar: [Satir]
        /// DAILY STREAK · VOID · NO DATA · OPEN · «—».
        let rozet: Hucre
        /// Rozetin altındaki satır; SERI'de `nil` (seri satırı ödülden).
        let aciklama: String?
        /// ALL ROUNDS değeri.
        let tumTurlar: String
    }

    struct Ders: Equatable {
        /// `AFTER 3 SCORED READS` · `READ RESULTS`.
        let baslik: String
        /// READ RIGHT (büyük): `2 / 3` · «—».
        let dogru: Hucre
        let sayilar: [Satir]
        /// Hazır değilse pilotun `.karakter` satırı (kalan sayı sunucunun `puanlanan`ı); hazırsa `nil` (cümle `SKKarne`de).
        let bos: String?
    }

    /// Sözlük: uygulamada `AppLocale.t` / `AppLocale.plural`, sınavda `Localizable.strings` / `.stringsdict`.
    struct Sozluk {
        let dil: SKParaDili
        let t: (_ anahtar: String, _ varsayilan: String) -> String
        /// Çoğul (stringsdict, `%1$@` metin + `n`).
        let cogul: (_ anahtar: String, _ metin: String, _ n: Int) -> String
    }

    /// Pilot SERI satırının (`renderF4` :602 «Gold · counts for the daily task and the season.») Server katalog anahtarı.
    static let seriSatiriAnahtari = "sk.train.p09.seriSatiri"

    /// Kare 4. `k` = karnenin tamamı (`tur` · `ders`); `gold` seferin ödülü (`SKTrainOdulDTO.gold`, karnede yok).
    static func tur(_ k: [String: SKHamJSON], gold: Int?, soz: Sozluk) -> Tur {
        let dil = soz.dil
        let t = nesne(k["tur"])
        let tum = nesne(nesne(k["ders"])["tum"])
        // Pilot `real = all.length > 0`: oyuncunun hiç okuması yoksa her değer «—».
        let var_ = (sayi(t["okunan"]) ?? 0) > 0
        func n(_ x: Double?) -> String { var_ ? x.map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—" : "—" }
        func oran(_ a: Double?, _ b: Double?) -> String {
            guard var_, let a, let b, b > 0 else { return "—" }
            return SKSayi.sayi(a, hane: 0, dil: dil) + " / " + SKSayi.sayi(b, hane: 0, dil: dil)
        }
        let baslik: String
        if var_, let yer = sayi(t["yer"]), let kapanan = sayi(t["kapanan"]), let boyu = sayi(t["boyu"]) {
            baslik = String(format: soz.t("sk.train.p09.tur", "ROUND %1$@ · %2$@/%3$@ CLOSED"),
                            SKSayi.sayi(yer, hane: 0, dil: dil), SKSayi.sayi(kapanan, hane: 0, dil: dil), SKSayi.sayi(boyu, hane: 0, dil: dil))
        } else {
            baslik = soz.t("sk.train.p09.henuzTurYok", "NO ROUND YET")
        }
        let okumalar: [OkumaSatiri] = (dizi(t["okumalar"]) ?? []).compactMap { v in
            let z = nesne(v)
            guard let no = sayi(z["n"]), let st = metin(z["st"]) else { return nil }
            let karar = metin(z["rejim"])
            return OkumaSatiri(
                no: Hucre(metin: "#" + SKSayi.sayi(no, hane: 0, dil: dil), rol: st == "run" ? .veri : .soluk),
                okuma: Hucre(metin: karar == "TREND" ? soz.t("sk.train.p09.karar.TREND", "TREND")
                             : karar == "YATAY" ? soz.t("sk.train.p09.karar.YATAY", "RANGE") : "—", rol: .soluk),
                kutu: Hucre(metin: sayi(z["yukseklikAtr"]).map { SKSayi.sayi($0, hane: 1, dil: dil) } ?? "—", rol: .metin),
                sonuc: durum(st, dogru: z["dogru"], soz),
                isaret: isaret(z["dogru"], soz))
        }
        let isabet = nesne(t["isabet"])
        let tr = nesne(isabet["trend"])
        let ya = nesne(isabet["yatay"])
        let sayilar = [
            Satir(etiket: soz.t("sk.train.p09.okunan", "READ"), deger: n(sayi(t["okunan"])), rol: .metin),
            Satir(etiket: soz.t("sk.train.p09.puanlanan", "SCORED"), deger: n(sayi(t["puanlanan"])), rol: .metin),
            Satir(etiket: soz.t("sk.train.p09.dogruOkuma", "READ RIGHT"), deger: oran(sayi(t["dogru"]), sayi(t["puanlanan"])),
                  rol: dogruRolu(sayi(t["dogru"]))),
            Satir(etiket: soz.t("sk.train.p09.isabet.trend", "TREND → TREND"), deger: oran(sayi(tr["dogru"]), sayi(tr["toplam"])), rol: .metin),
            Satir(etiket: soz.t("sk.train.p09.isabet.yatay", "RANGE → RANGE"), deger: oran(sayi(ya["dogru"]), sayi(ya["toplam"])), rol: .metin),
            Satir(etiket: soz.t("sk.train.p09.atrOrt", "ATR AT LOCK · AVG"),
                  deger: var_ ? sayi(t["atrOrt"]).map { SKSayi.fiyat($0, dil: dil, hane: 2) } ?? "—" : "—", rol: .veri),
        ]
        // Pilot :601: DAILY STREAK (up) · VOID (vurgu) · OPEN (soluk) · okuma yoksa «—».
        let rozet: Hucre
        let aciklama: String?
        switch var_ ? metin(t["rozet"]) : nil {
        case "SERI":
            rozet = Hucre(metin: soz.t("sk.train.etiket.seri", "Daily Streak"), rol: .kazanc)
            aciklama = seriSatiri(gold: gold, soz: soz)
        case "VOID":
            rozet = Hucre(metin: soz.t("sk.train.p09.durum.void", "VOID · NO DATA"), rol: .vurgu)
            aciklama = soz.t("sk.train.p09.seriYok", "A read had a missing candle record. This round gives no streak.")
        case "ACIK":
            rozet = Hucre(metin: soz.t("sk.train.p09.acik", "OPEN"), rol: .soluk)
            aciklama = soz.t("sk.train.p09.turKapanir", "Closes when all 3 reads have a result.")
        case "SURESI_DOLDU":
            // I-P09c · EXPIRE §2.5: 14 gün yeni okuma yok → tur sunucuca kapandı, seri yok. Söz ve satır Server'da doğar
            // (`train:durum.suresiDoldu` · `train:p09.sure.kapandi`); aynada yokken rozet «—», satır yok.
            rozet = Hucre(metin: katalogdan(soz, suresiDolduAnahtari) ?? "—", rol: .soluk)
            aciklama = sureSatiri(nesne(t["sureSatiri"]), soz: soz)
        default:
            // Okuma yokken pilotun boş hâli; okuma varken tanınmayan rozet (I-P09c `.bilinmeyen` ilkesi): «—», satır yok.
            rozet = Hucre(metin: "—", rol: .soluk)
            aciklama = var_ ? nil : soz.t("sk.train.p09.turKapanir", "Closes when all 3 reads have a result.")
        }
        let tumTurlar: String
        if let o = sayi(tum["okunan"]), o > 0, let p = sayi(tum["puanlanan"]), let d = sayi(tum["dogru"]) {
            tumTurlar = String(format: soz.t("sk.train.p09.tumTurlarSatir", "%1$@ read · %2$@ scored · %3$@ right"),
                               SKSayi.sayi(o, hane: 0, dil: dil), SKSayi.sayi(p, hane: 0, dil: dil), SKSayi.sayi(d, hane: 0, dil: dil))
        } else {
            tumTurlar = "—"
        }
        return Tur(baslik: baslik, okumalar: okumalar, sayilar: sayilar, rozet: rozet, aciklama: aciklama, tumTurlar: tumTurlar)
    }

    /// Pilot SERI satırı yalnız iki şart birlikteyken: seferin gerçek gold ödülü var (bugün KARAR 4 Train satırları
    /// `null` → ödeme yok, satır «gold» diyemez) ve anahtar Server kataloğunda (aynada) var. Biri yoksa `nil`.
    static func seriSatiri(gold: Int?, soz: Sozluk) -> String? {
        guard gold != nil else { return nil }
        return katalogdan(soz, seriSatiriAnahtari)
    }

    /// I-P09c: süresi dolan turun rozeti ve karne satırı (Server'da doğacak anahtarlar, A4).
    static let suresiDolduAnahtari = "sk.train.durum.suresiDoldu"
    static let sureKapandiAnahtari = "sk.train.p09.sure.kapandi"

    /// S-P09-4 karnesinin sebep satırı (`tur.sureSatiri` = `{anahtar: train:p09.sure.kapandi, degerler: {p1 okunan, p2 gün}}`):
    /// iki sayı da sunucunun (KARAR 61), söz katalogdan. Anahtar, şablon ya da bir sayı yoksa `nil` — satır yok.
    static func sureSatiri(_ c: [String: SKHamJSON], soz: Sozluk) -> String? {
        guard metin(c["anahtar"]) == "train:p09.sure.kapandi", let sablon = katalogdan(soz, sureKapandiAnahtari) else { return nil }
        let d = nesne(c["degerler"])
        func deger(_ ad: String) -> String? {
            let v = nesne(d[ad])
            guard let x = sayi(v["deger"]) else { return nil }
            return SKSayi.sayi(x, hane: Int(sayi(v["ondalik"]) ?? 0), dil: soz.dil)
        }
        guard let p1 = deger("p1"), let p2 = deger("p2") else { return nil }
        return String(format: sablon, p1, p2)
    }

    /// Katalogda (aynada) olan söz; yoksa `nil` (anahtar adı ya da boş metin basılmaz).
    static func katalogdan(_ soz: Sozluk, _ anahtar: String) -> String? {
        let m = soz.t(anahtar, "")
        return m.isEmpty || m == anahtar ? nil : m
    }

    /// Z1: P09 sefer sürerken karne yalnız seferde en az bir okuma varken (pilot kare 2–3'ün altında karne yok; boş
    /// «NO ROUND YET» kare 4'ün kendi hâli). Sayı sunucunun `tur.okunan`ı; yalnız sıfırla karşılaştırılır.
    static func okumaVar(_ k: [String: SKHamJSON]?) -> Bool {
        guard let k, let n = sayi(nesne(k["tur"])["okunan"]) else { return false }
        return n > 0
    }

    /// Kare 5. `hazir` sunucunun (≥ 3 puanlanan okuma); hazır değilse dört satır da «—» (pilot boş hâli).
    static func ders(_ k: [String: SKHamJSON], soz: Sozluk) -> Ders {
        let dil = soz.dil
        let d = nesne(k["ders"])
        let bitis = nesne(d["bitis"])
        let puanlanan = sayi(d["puanlanan"])
        let hazir: Bool
        if case .mantik(true)? = d["hazir"] { hazir = true } else { hazir = false }
        func n(_ x: Double?) -> String { hazir ? x.map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—" : "—" }
        let pMetin = puanlanan.map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—"
        let dogru: Hucre
        if hazir, let a = sayi(d["dogru"]), let b = puanlanan {
            dogru = Hucre(metin: SKSayi.sayi(a, hane: 0, dil: dil) + " / " + SKSayi.sayi(b, hane: 0, dil: dil), rol: dogruRolu(a))
        } else {
            dogru = Hucre(metin: "—", rol: .soluk)
        }
        return Ders(
            baslik: hazir && puanlanan != nil
                ? soz.cogul("sk.train.p09.cumleSonra", pMetin, Int(puanlanan ?? 0))
                : soz.t("sk.train.p09.sonuclar", "READ RESULTS"),
            dogru: dogru,
            sayilar: [
                Satir(etiket: soz.t("sk.train.p09.kutudaBiten", "ENDED IN THE BOX"), deger: n(sayi(bitis["yatay"])), rol: .metin),
                Satir(etiket: soz.t("sk.train.p09.kutudanCikan", "LEFT THE BOX"), deger: n(sayi(bitis["trend"])), rol: .metin),
                Satir(etiket: soz.t("sk.train.p09.durum.mixed", "UNDECIDED"), deger: n(sayi(bitis["kararsiz"])), rol: .metin),
                Satir(etiket: soz.t("sk.train.p09.atrOrt", "ATR AT LOCK · AVG"),
                      deger: hazir ? sayi(d["atrOrt"]).map { SKSayi.fiyat($0, dil: dil, hane: 2) } ?? "—" : "—", rol: .veri),
            ],
            bos: hazir ? nil : String(format: soz.t("sk.train.p09.cumleBos",
                                                    "The sentence comes after 3 scored reads, from your own reads. Scored so far: %@."), pMetin))
    }

    /// Sonuç rozeti: söz pilot `stTxt`'ten (sonucun ADI), renk YALNIZ doğruluktan — kare 3 ile tek kural (I-P09a d1 D2,
    /// `SKP09OkumaDurumu.renk`; plan §2 «doğru = kazanç · yanlış = zarar · KARARSIZ = soluk · VOID = soluk»; P09 kapanış
    /// AÇIK-2: TREND adı yanlış okumada yeşil basılıyordu).
    static func durum(_ st: String, dogru: SKHamJSON?, _ soz: Sozluk) -> Hucre {
        let metin: String
        switch st {
        case "run": metin = soz.t("sk.train.p09.durum.run", "IN WINDOW")
        case "trend": metin = soz.t("sk.train.p09.durum.trend", "TREND")
        case "range": metin = soz.t("sk.train.p09.durum.range", "RANGE")
        case "mixed": metin = soz.t("sk.train.p09.durum.mixed", "UNDECIDED")
        case "void": metin = soz.t("sk.train.p09.durum.void", "VOID · NO DATA")
        default: return Hucre(metin: "—", rol: .soluk)
        }
        return Hucre(metin: metin, rol: sonucRolu(st, dogru))
    }

    /// Kare 3 eşlemesi (`SKP09OkumaDurumu.renk`): doğru → kazanç · yanlış → zarar · sonuçsuz: süren veri, öteki soluk.
    static func sonucRolu(_ st: String, _ dogru: SKHamJSON?) -> Rol {
        switch dogru {
        case .mantik(true)?: return .kazanc
        case .mantik(false)?: return .zarar
        default: return st == "run" ? .veri : .soluk
        }
    }

    /// DOĞRU OKUMA: kazanç rengi yalnız en az bir doğru okuma varken (renk = doğruluk; «0 / 1» yeşil değil, AÇIK-2).
    static func dogruRolu(_ dogru: Double?) -> Rol {
        guard let dogru, dogru > 0 else { return .metin }
        return .kazanc
    }

    /// Pilot `mark` (:589): doğru (up) · yanlış (dn) · puansız «—» (soluk). Sözcükle (RDL: ham ✓/✗ glifi yok).
    static func isaret(_ v: SKHamJSON?, _ soz: Sozluk) -> Hucre {
        switch v {
        case .mantik(true)?: return Hucre(metin: soz.t("sk.train.p09.dogru", "RIGHT"), rol: .kazanc)
        case .mantik(false)?: return Hucre(metin: soz.t("sk.train.p09.yanlis", "WRONG"), rol: .zarar)
        default: return Hucre(metin: "—", rol: .soluk)
        }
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
// P09-SAF:SON

// MARK: - Görünüm

/// P09 karne bölümü (`SKKalipKarnesi` › `case "P09"`): kare 4 tur karnesi + kare 5 okuma sonuçları.
struct SKP09Karnesi: View {
    let karne: [String: SKHamJSON]
    /// Seferin gold ödülü (`SKTrainOdulDTO.gold`); Z4: çip pilot sırasıyla «Round close» bölümünde.
    var gold: Int? = nil

    var body: some View {
        let t = SKP09KarneSunum.tur(karne, gold: gold, soz: .uygulama)
        let d = SKP09KarneSunum.ders(karne, soz: .uygulama)
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            turBolumu(t)
            Rectangle().fill(Color.rdlCizgi).frame(height: 1)
            dersBolumu(d)
        }
    }

    private func turBolumu(_ t: SKP09KarneSunum.Tur) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: t.baslik).rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: AppLocale.t("sk.train.p09.okumalarin", value: "Your reads"))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
            SKP09TabloSatiri(hucreler: [
                .init(metin: "#", rol: .soluk),
                .init(metin: AppLocale.t("sk.train.p09.okuma", value: "READ"), rol: .soluk),
                .init(metin: AppLocale.t("sk.train.p09.kutu", value: "BOX"), rol: .soluk),
                .init(metin: AppLocale.t("sk.train.p09.sonuc", value: "RESULT"), rol: .soluk),
                .init(metin: "", rol: .soluk),
            ], baslik: true)
            ForEach(Array(t.okumalar.enumerated()), id: \.offset) { _, o in
                SKP09TabloSatiri(hucreler: [o.no, o.okuma, o.kutu, o.sonuc, o.isaret])
            }
            Text(verbatim: AppLocale.t("sk.train.p09.kilitteKutuYuksekligi", value: "BOX HEIGHT IN ATR AT LOCK"))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            ForEach(Array(t.sayilar.enumerated()), id: \.offset) { _, s in
                SKKotasyonSatiri(etiket: s.etiket, deger: s.deger, degerRengi: s.deger == "—" ? .rdlSoluk : Self.renk(s.rol))
            }
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: AppLocale.t("sk.train.p09.turKapanisi", value: "Round close"))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                Spacer(minLength: 0)
                SKRozet(metin: t.rozet.metin.buyukHarf(.dil), renk: Self.renk(t.rozet.rol))
            }
            .padding(.top, normalizeHeight(4))
            // Pilot :602: rozetin altındaki satır; SERI'de gerçek gold geldiyse çip satırın sonunda (Z4: SKKarne'nin
            // sefer bölümünde değil, pilotun yerinde).
            if t.aciklama != nil || (t.rozet.rol == .kazanc && gold != nil) {
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    if let a = t.aciklama {
                        Text(verbatim: a).rdlYazi(.satirMetni).foregroundStyle(t.rozet.rol == .kazanc ? Color.rdlMetin : Color.rdlSoluk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    if t.rozet.rol == .kazanc, let gold {
                        SKParaCipi(deger: "+\(gold)", birim: .gold)
                    }
                }
            }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p09.tumTurlar", value: "ALL ROUNDS"), deger: t.tumTurlar,
                             degerRengi: t.tumTurlar == "—" ? .rdlSoluk : .rdlMetin)
        }
    }

    private func dersBolumu(_ d: SKP09KarneSunum.Ders) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: d.baslik).rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
            // Pilot :643: etiket üstte, büyük değer altında.
            Text(verbatim: AppLocale.t("sk.train.p09.dogruOkuma", value: "READ RIGHT"))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: d.dogru.metin)
                .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Self.renk(d.dogru.rol)).skTekSatir()
                .padding(.bottom, normalizeHeight(4))
            ForEach(Array(d.sayilar.enumerated()), id: \.offset) { _, s in
                SKKotasyonSatiri(etiket: s.etiket, deger: s.deger, degerRengi: s.deger == "—" ? .rdlSoluk : Self.renk(s.rol))
            }
            // Pilot kare 5 boş hâli (:631): cümle 3 puanlanmış okumadan sonra; kalan sayı sunucunun.
            if let bos = d.bos {
                SKKarakterSatiri(metin: bos)
            }
        }
    }

    /// Rol → renk (tek tablo; P06/P07/P08 karnesiyle aynı roller).
    static func renk(_ r: SKP09KarneSunum.Rol) -> Color {
        switch r {
        case .metin: return .rdlMetin
        case .soluk: return .rdlSoluk
        case .veri: return .rdlVeri
        case .kazanc: return .rdlKazanc
        case .zarar: return .rdlZarar
        case .vurgu: return .rdlVurgu
        }
    }
}

/// Pilot `.tablo` ızgarası (# · READ · BOX · RESULT · işaret): ilk iki sütun solda, kalanlar sağa dayalı. Pilot :588
/// satırında #, okuma ve sonuç `rozet` (çerçeveli, rolün renginde); kutu ve işaret düz metin.
private struct SKP09TabloSatiri: View {
    let hucreler: [SKP09KarneSunum.Hucre]
    var baslik = false

    private static let genislik: [CGFloat] = [36, 72, 36, 104, 52]
    private static let rozetli: Set<Int> = [0, 1, 3]

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            ForEach(Array(hucreler.enumerated()), id: \.offset) { i, h in
                hucre(i, h)
                    .frame(maxWidth: i == 3 ? .infinity : normalizeWidth(Self.genislik[min(i, Self.genislik.count - 1)]),
                           alignment: i < 2 ? .leading : .trailing)
                    // Z5: başlığın boş işaret sütunu VoiceOver'da okunmaz.
                    .accessibilityHidden(h.metin.isEmpty)
            }
        }
        // Z5: satır tek öğe — VoiceOver «#1, TREND, 3.6, TREND, RIGHT» diye bir kez okur.
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func hucre(_ i: Int, _ h: SKP09KarneSunum.Hucre) -> some View {
        if !baslik, Self.rozetli.contains(i), h.metin != "—" {
            SKRozet(metin: h.metin, renk: SKP09Karnesi.renk(h.rol))
        } else {
            Text(verbatim: h.metin)
                .rdlYazi(baslik ? .etiket : .satirMetni)
                .monospacedDigit()
                .foregroundStyle(SKP09Karnesi.renk(h.rol))
                .skTekSatir()
        }
    }
}

extension SKP09KarneSunum.Sozluk {
    /// Uygulama dili (`AppLocale`).
    static var uygulama: Self {
        .init(dil: AppLocale.paraDili, t: { AppLocale.t($0, value: $1) }, cogul: { AppLocale.plural($0, $1, $2) })
    }
}
