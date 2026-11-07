//
//  SKP14Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P14 «Valuation pace» parçaları (zamana-yayma ikinci dersi)
//
//  P14-PLAN §3 ders 9 (KARAR 149) · I-P14a. DTO'lar `SKTrainModelleri`nde (Server S-P14-1/2a şeması, sözleşme probu
//  `sk_p14_gosterge_guard` G9); burada kip, kurulum, gösterge şeridi ve kare 3'ün saf parçaları (I-P14b bağlar).
//  Kip YALNIZ sabitlerden: P14 = ayırt edici anahtarların HEPSİ ∧ `PARCALAR` / `KUR_MUM_*` YOK. Bu yüzden eski
//  build (`SKYaymaKurulumu` `PARCALAR` + `KUR_MUM_*` ister) P14'ü açamaz, dürüst iskelet çizer; P06 dalı değişmez.
//  Gösterge puanı, bölgesi ve paylar SUNUCUDAN (T1: istemci puan/pay hesaplamaz); şerit yalnız `ALIM_BOLGESI`
//  sınırını çizer. Renk yargısız (plan S7): UCUZ `veri`, ORTA ve PAHALI `soluk` — pahalı «kötü» değil, amber
//  TP'nin seviye rengidir (Blok 539).
//

import SwiftUI

// P14-KIP-SAF:BAS
// ⚠ Bu blok (BAS…SON) YALNIZ Swift standart kütüphanesini kullanır: `tools/numbers/sk_p14_gosterge_guard.py`
// onu kesip `swiftc` ile derler ve P14 · P06 · karışım · eksik sabit kümelerine karşı koşar.
/// P14 kipinin sabit anahtarları (P14-PLAN §3 ders 9).
enum SKP14Kip {
    /// P14'ün ayırt edici anahtarları — hepsi gerekir.
    static let ayirtEdici: Set<String> = ["GOSTERGE_PENCERE", "HIZ_EGRISI", "ALIM_BOLGESI", "YETIS_KAT",
                                          "MIN_DOLUM", "BASLANGICLAR", "ADIMLAR"]
    /// P06 kurulumunun anahtarları — P14 sabitlerinde hiçbiri olmaz (eski build iskelet çizsin, P06 P14'ü açmasın).
    static let p06Kurulum: Set<String> = ["PARCALAR", "KUR_MUM_IV", "KUR_MUM_N"]

    static func p14Mu(_ anahtarlar: Set<String>) -> Bool {
        ayirtEdici.isSubset(of: anahtarlar) && p06Kurulum.isDisjoint(with: anahtarlar)
    }

    /// Göstergenin bölgesi — sunucunun ham değeri (pilot `band`: `cheap` · `mid` · `exp`); tanınmazsa `nil` («—»).
    enum Bolge: String { case ucuz = "cheap", orta = "mid", pahali = "exp" }
}
// P14-KIP-SAF:SON

/// P14 kurulum seçenekleri — ders sabitlerinden (saf; okuma, hesap değil). Kip P14 değilse ya da biri okunamazsa `nil`.
struct SKP14Kurulumu: Equatable {
    let semboller: [String]
    let tutarlar: [Int]
    let adimlar: [Int]
    let araliklar: [String]
    let baslangiclar: [String]
    let varsayilanSembol: String
    let varsayilanTutar: Int
    let varsayilanAdim: Int
    let varsayilanAralik: String
    /// Şeridin UCUZ bölgesinin üst sınırı (0–100); pay eğrisi istemcide KULLANILMAZ.
    let alimBolgesi: Double

    init?(_ sabitler: [String: SKTrainDersSabitiDTO]) {
        guard SKP14Kip.p14Mu(Set(sabitler.keys)) else { return nil }
        func metin(_ a: String) -> String? {
            if case .metin(let s) = sabitler[a]?.deger ?? .yok { return s }
            return nil
        }
        func liste(_ a: String) -> [String]? {
            metin(a).map { $0.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) } }.flatMap { $0.isEmpty ? nil : $0 }
        }
        func tam(_ a: String) -> Int? { sabitler[a]?.deger.sayi.flatMap { Int(exactly: $0) } }
        guard let s = liste("SEMBOLLER"), let t = liste("TUTARLAR"), let n = liste("ADIMLAR"), let a = liste("ARALIKLAR"),
              let b = liste("BASLANGICLAR"), let vs = metin("CFG_SYM"), let vt = tam("CFG_AMOUNT"), let vn = tam("CFG_N"),
              let va = metin("CFG_IV"), let z = sabitler["ALIM_BOLGESI"]?.deger.sayi, (0...100).contains(z) else { return nil }
        let ti = t.compactMap { Int($0) }, ni = n.compactMap { Int($0) }
        guard ti.count == t.count, ni.count == n.count else { return nil }
        semboller = s; tutarlar = ti; adimlar = ni; araliklar = a; baslangiclar = b
        varsayilanSembol = vs; varsayilanTutar = vt; varsayilanAdim = vn; varsayilanAralik = va
        alimBolgesi = z
    }
}

/// Sunum — yalnız biçim ve rol; değer sunucudan.
enum SKP14Sunum {
    /// Bölgenin rol rengi: UCUZ `veri`, öteki ikisi ve bilinmeyen `soluk` (yargısız, plan S7).
    static func renk(_ b: SKP14Kip.Bolge?) -> Color { b == .ucuz ? .rdlVeri : .rdlSoluk }

    static func ad(_ b: SKP14Kip.Bolge?) -> String {
        switch b {
        case .ucuz: return AppLocale.t("sk.train.p14.bolge.ucuz", value: "CHEAP")
        case .orta: return AppLocale.t("sk.train.p14.bolge.orta", value: "MIDDLE")
        case .pahali: return AppLocale.t("sk.train.p14.bolge.pahali", value: "EXPENSIVE")
        case nil: return "—"
        }
    }

    /// İbrenin yeri (0…1): sunucunun puanı ÷ 100, şeridin içine kırpılır.
    static func ibre(_ puan: Double) -> Double { min(max(puan / 100, 0), 1) }

    /// Şerit sağ satırı (pilot :528): gösterge yoksa «—»; sunucunun bu başlangıç için `pay`ı > 0 → «paced buys n% of cash»
    /// (1 hane), 0 → «paced buys nothing». Tanınmayan başlangıç «—». Pay SUNUCUDAN (T1).
    static func payMetni(_ g: SKTrainP14GostergeDTO?, baslangic: String?, dil: SKParaDili) -> String {
        guard let g else { return "—" }
        let pay: Double
        switch baslangic {
        case "gentle": pay = g.pay.gentle
        case "catch": pay = g.pay.catch
        default: return "—"
        }
        return pay > 0
            ? String(format: AppLocale.t("sk.train.p14.serit.pay", value: "paced buys %@ of cash"), SKSayi.yuzdeIsaretsiz(pay, dil: dil, hane: 1))
            : AppLocale.t("sk.train.p14.serit.payYok", value: "paced buys nothing")
    }
}

/// Pilot kare 2–3 «VALUATION GAUGE»: 0–100 şerit, UCUZ bölge `ALIM_BOLGESI`'ne dek, ibre sunucunun puanında.
/// Gösterge yoksa (önizleme `null`, OFFLINE) ibre çizilmez, değerler «—».
struct SKP14GostergeSeridi: View {
    let baslik: String
    let gosterge: SKTrainP14GostergeDTO?
    let alimBolgesi: Double
    /// Seçili hızlı başlangıç (`gentle` · `catch`): sağ satır sunucunun o başlangıç için `pay`ını yazar (pilot :528).
    var baslangic: String? = nil
    var etiketler = true

    var body: some View {
        let bolge = gosterge.flatMap { SKP14Kip.Bolge(rawValue: $0.bolge) }
        let dil = AppLocale.paraDili
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack {
                Text(verbatim: baslik).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                SKRozet(metin: SKP14Sunum.ad(bolge), renk: SKP14Sunum.renk(bolge))
            }
            GeometryReader { g in
                let w = g.size.width, h = normalizeHeight(8)
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.rdlSoluk.opacity(0.25))
                    Capsule().fill(Color.rdlVeri.opacity(0.55)).frame(width: w * alimBolgesi / 100)
                    if let p = gosterge?.puan {
                        Rectangle().fill(Color.rdlMetin)
                            .frame(width: normalizeWidth(2), height: h * 2.4)
                            .offset(x: w * SKP14Sunum.ibre(p) - normalizeWidth(1))
                    }
                }
                .frame(height: h)
                .frame(maxHeight: .infinity)
            }
            .frame(height: normalizeHeight(20))
            .accessibilityHidden(true)
            if etiketler {
                HStack {
                    Text(verbatim: AppLocale.t("sk.train.p14.serit.ucuz", value: "CHEAP · BUY ZONE"))
                    Spacer(minLength: normalizeWidth(4))
                    Text(verbatim: AppLocale.t("sk.train.p14.serit.orta", value: "MIDDLE · NO BUY"))
                    Spacer(minLength: normalizeWidth(4))
                    Text(verbatim: AppLocale.t("sk.train.p14.serit.pahali", value: "EXPENSIVE"))
                }
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
            HStack {
                Text(verbatim: gosterge.map {
                    String(format: AppLocale.t("sk.train.p14.gosterge.deger", value: "gauge %1$@ · %2$@ days"),
                           SKSayi.yuzdeIsaretsiz($0.puan, dil: dil, hane: 0), SKSayi.sayi(Double($0.gun), hane: 0, dil: dil))
                } ?? AppLocale.t("sk.train.p14.gosterge.bos", value: "gauge: —"))
                Spacer(minLength: normalizeWidth(4))
                Text(verbatim: SKP14Sunum.payMetni(gosterge, baslangic: baslangic, dil: dil))
            }
            .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
        }
        .padding(normalize(12))
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Kare 3 · iki plan tablosu ve dolum defteri (saf; etiket ÇAĞIRANDAN — ders 3, yeni söz yok)

/// Bir planın sunucudaki değerleri (S-P14-1 `gorunurDurum.planlar.{flat,paced}`; DTO ayna diliminde bu yapıya
/// eşlenir). Canlıya bağlı olanlar (`deger` · `net`) besleme yoksa «—».
struct SKP14PlanDegeri: Equatable {
    let ort: Double?
    let adet: Double
    let kalan: Double
    let deger: Double?
    let dolum: Int
    let ucret: Double
    let net: Double?
    let enKotu: Double?
}

extension SKP14PlanDegeri {
    /// Sunucunun canlı tablo satırı (`P14GorunurDurumSemasi.planlar.*`) → kare 3 hücre değerleri. P1X → dolar tek yardımcıdan
    /// (`SKTrainPara.dolar`); `deger`/`net` sunucu null verince nil kalır (canlı fiyat yok → «—»).
    init(_ s: SKTrainP14GorunurDurumu.PlanSatiri) {
        self.init(ort: s.ort, adet: s.adet, kalan: SKTrainPara.dolar(s.kalanP1x), deger: s.deger, dolum: s.dolumSayisi,
                  ucret: SKTrainPara.dolar(s.ucretP1x), net: s.net, enKotu: s.enKotu)
    }
}

extension SKP14Not {
    /// Defter satırının ham notu → not; yoksa ya da tanınmazsa `nil`.
    init?(ham: String?) {
        guard let ham else { return nil }
        self.init(rawValue: ham)
    }
}

enum SKP14Tablo {
    /// Satır etiketleri çağırandan (pilot kare 3 sırası: AVG + FEE · coin · CASH LEFT · VALUE · FILLS · FEE · NET P/L · WORST).
    struct Etiketler: Equatable {
        let ortUcret, kalan, deger, dolum, ucret, net, enKotu: String
    }

    /// Pilot kare 3 tablosu — sütun 1 DÜZ, sütun 2 HIZLI. Değerler sunucudan; istemci yalnız biçimler.
    static func satirlar(duz a: SKP14PlanDegeri, hizli b: SKP14PlanDegeri, sembol: String, canliVar: Bool,
                         etiket e: Etiketler, dil: SKParaDili) -> [SKIkiPlanTablosu.Satir] {
        let q = SKIkiPlanSaf.adetHanesi(sembol)
        func usd(_ x: Double?) -> String { x.map { SKSanalDolar.metin($0, dil: dil) } ?? "—" }
        func pnl(_ x: Double?) -> String { x.map { SKSanalDolar.pnl($0, dil: dil) } ?? "—" }
        func fiyat(_ x: Double?) -> String { x.map { SKSanalDolar.fiyat($0, dil: dil) } ?? "—" }
        func canli(_ x: Double?) -> Double? { canliVar ? x : nil }
        func renk(_ x: Double?) -> Color { x.map { skParaYonRengi($0) } ?? .rdlSoluk }
        let canliRenk: Color = canliVar ? .rdlMetin : .rdlSoluk
        return [
            .init(etiket: e.ortUcret, simdi: fiyat(a.ort), parcali: fiyat(b.ort),
                  simdiRengi: a.ort == nil ? .rdlSoluk : .rdlMetin, parcaliRengi: b.ort == nil ? .rdlSoluk : .rdlMetin),
            .init(etiket: SKTerminalBeslemeSaati.temizle(sembol),
                  simdi: SKSayi.sayi(a.adet, hane: q, dil: dil), parcali: SKSayi.sayi(b.adet, hane: q, dil: dil)),
            .init(etiket: e.kalan, simdi: usd(a.kalan), parcali: usd(b.kalan)),
            .init(etiket: e.deger, simdi: usd(canli(a.deger)), parcali: usd(canli(b.deger)),
                  simdiRengi: canliRenk, parcaliRengi: canliRenk),
            .init(etiket: e.dolum, simdi: SKSayi.sayi(Double(a.dolum), hane: 0, dil: dil),
                  parcali: SKSayi.sayi(Double(b.dolum), hane: 0, dil: dil)),
            .init(etiket: e.ucret, simdi: SKIkiPlanKarneSunum.eksi(a.ucret, dil), parcali: SKIkiPlanKarneSunum.eksi(b.ucret, dil)),
            .init(etiket: e.net, simdi: pnl(canli(a.net)), parcali: pnl(canli(b.net)),
                  simdiRengi: renk(canli(a.net)), parcaliRengi: renk(canli(b.net))),
            .init(etiket: e.enKotu, simdi: pnl(a.enKotu), parcali: pnl(b.enKotu),
                  simdiRengi: renk(a.enKotu), parcaliRengi: renk(b.enKotu)),
        ]
    }
}

/// Dolum defteri satırının notu — sunucunun ham değeri (plan §3 ders 9: `nobuy` · `dry` · `void` · `nogauge`).
/// Tanınmayan ham değer `nil` (satır notsuz kalır, uydurma söz yok).
enum SKP14Not: String {
    case alimYok = "nobuy", nakitTukendi = "dry", void, gostergeYok = "nogauge"
}

enum SKP14Defter {
    /// «pay ya da not» hücresi (pilot kare 3 defteri): HIZLI'nın payı varsa yüzdesi; yoksa notun etiketi (çağırandan);
    /// ikisi de yoksa «—».
    static func payHucresi(pay: Double?, not: SKP14Not?, notEtiketi: (SKP14Not) -> String, dil: SKParaDili) -> String {
        if let not { return notEtiketi(not) }
        // Sunucunun `adimlar[].pay`ı ZATEN yüzde (0–100, `P14AdimSatiriSemasi` `yuzde`) — çarpan yok (I-P14b-0 düzeltmesi).
        return pay.map { SKSayi.yuzdeIsaretsiz($0, dil: dil, hane: 0...1) } ?? "—"
    }

    /// Hücre rengi: alım varsa `metin`; not satırı (alım yok · nakit tükendi · VOID · gösterge yok) `soluk` — yargı yok.
    static func payRengi(pay: Double?, not: SKP14Not?) -> Color {
        not == nil && pay != nil ? .rdlMetin : .rdlSoluk
    }
}
