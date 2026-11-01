//
//  SKP06Karnesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · iki planlı karne (kalıp `zamana-yayma`; P06 · P14 ortak payı)
//
//  ═══ NE (P06-PLAN §2 kare 4 · §3 I-P06b) ════════════════════════════════════
//  Biten seferin karnesi, pilot P06-Y012 kare 4 (:138-156, `karneCiz` :550-603) sırasıyla:
//    · başlık rozeti `BTC · 7 × 1D` (sembol · parça × aralık). Pilot kare 4 :569 `ivAd` UZUN adı basar («7 × 1 DAY»); iOS rol kuralı KISA ad
//      (`SKTrainZaman.aralik`, KARAR 58 d) — I-P06a kare 2 rozeti ve defterle aynı rol (denetim P06b Z1)
//    · BİTİŞTE ÖNDE / BİTİŞTE + plan adı (rolü) + fark (büyük) — berabere: «NEAR TIE $x»
//    · `tutar $5,000 · bitiş fiyatı $64,264.20`
//    · iki plan tablosu (`SKIkiPlanTablosu`, I-P06a'nın bileşeni — kare 3 ile tek ızgara): AVG + FEE ·
//      adet · FINAL VALUE · GROSS · FEE · NET · BREAK-EVEN MOVE · BREAK-EVEN $ ║ WORST · BEST · RANGE ·
//      ABOVE CAMPAIGN LOW + CAMPAIGN LOW–HIGH (tam satır, veri)
//    · YOUR PICK rozeti · karne notu (sunucunun `not[]`, dersin `sonucCumleleri` şablonu; pilot :152 soluk satır)
//  Kare 5 özet dl'si (pilot :564/:597) aynı sayıların tekrarıdır; tek kartta ikinci kez çizilmez (P01 NET
//  emsali). Öğretmen cümlesi `SKKarne` › `SKOgretmenCumlesi` yolundan (KARAR 141, 0 sn). Ödül satırı yalnız
//  `SKTrainOdulDTO`; «Two Roads» rozeti sunucuda yok → çizilmez (§4 S5).
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1) ════════════════════
//  Her sayı sunucunun karnesinden (`karne.plan` = `ZamanaYaymaSonucu`): brüt/ücret/net P1X (defterle aynı
//  birim), öteki $ alanları olduğu gibi. Başlıkta ÖNDE olan karnenin `defterFarki.onde`si (S-P06 d1: NET
//  satırlarıyla aynı cent; alanı olmayan eski karnede `plan.onde`); fark büyüklüğü sunucunun cümle değeri
//  `gap` = |`defterFarki.farkP1x`| (işaretsiz P1X, aynı kaynak; istemci `abs` almaz). Burada yalnız birim çevirisi (P1X → $, oran → baz puan) ve biçim; alan yoksa «—».
//  Adet hanesi pilotun sembol tablosu (`SYMS.q`, :327) — sunucuda alanı yok, biçim kuralıdır.
//
//  ═══ SAF KATMAN ═════════════════════════════════════════════════════════════
//  `IKIPLAN-SAF:BAS … IKIPLAN-SAF:SON` yalnız Foundation: `sk_ikiplan_karne_p06b_guard` bloğu keser, swiftc'de
//  probe ile derler ve pilot kuralından ELLE yazılmış beklenen tabloyla EN + TR karşılaştırır.
//

import SwiftUI

// IKIPLAN-SAF:BAS
/// İki planlı karnenin sunumu — girdi sunucunun karne sözlüğü, çıktı hazır dize + rol.
enum SKIkiPlanKarneSunum {
    /// Hücre rolü; View tek tabloda renge çevirir (`SKIkiPlanKarnesi.renk`).
    enum Rol: String, Equatable {
        case metin, soluk, veri, zarar, simdi, parcali, vurgu
    }

    struct Hucre: Equatable {
        let metin: String
        let rol: Rol
    }

    struct Satir: Equatable {
        let etiket: String
        let simdi: Hucre
        let parcali: Hucre
    }

    struct Karne: Equatable {
        /// `BTC · 7 × 1D`.
        let rozet: String
        /// AHEAD AT THE FINISH · AT THE FINISH.
        let ondeEtiketi: String
        /// Önde olan planın adı + rolü; berabere → `nil`.
        let onde: Hucre?
        /// `+$54.92` · `NEAR TIE $1.20`.
        let fark: String
        /// `on $5,000 · end price $64,264.20`.
        let alt: String
        /// Pilot `.kg` üst bölüm (çizgiye kadar) ve alt bölüm.
        let ust: [Satir]
        let alt2: [Satir]
        /// CAMPAIGN LOW–HIGH: etiket + değer (`$62,100 – $66,840 · 7.63%`).
        let dipTepeEtiketi: String
        let dipTepe: String
        /// YOUR PICK değeri (plan adı); seçim yoksa «—».
        let secim: String
        /// Oyuncunun planı (`SKIkiPlanTablosu` PICK sütunu); yoksa `nil`.
        let secimAnahtari: String?
    }

    /// Sözlük: uygulamada `AppLocale.t`, sınavda `Localizable.strings`.
    struct Sozluk {
        let dil: SKParaDili
        let t: (_ anahtar: String, _ varsayilan: String) -> String
    }

    /// Pilot `SYMS.q` (P06-Y012:327): adet hanesi. Tabloda olmayan sembol 6 hane.
    static func adetHanesi(_ sembol: String) -> Int {
        switch tabanSembol(sembol) {
        case "BTC": return 6
        case "ETH": return 5
        case "SOL": return 3
        default: return 6
        }
    }

    /// `BTCUSDT` → `BTC` (pilot `SYMS.k`); USDT eki yoksa olduğu gibi.
    static func tabanSembol(_ s: String) -> String {
        s.hasSuffix("USDT") && s.count > 4 ? String(s.dropLast(4)) : s
    }

    static func planAdi(_ p: String?, _ soz: Sozluk) -> String? {
        switch p {
        case "now": return soz.t("sk.train.ikiplan.simdi", "ALL NOW")
        case "spread": return soz.t("sk.train.ikiplan.parcali", "SPREAD")
        default: return nil
        }
    }

    static func planRolu(_ p: String?) -> Rol { p == "now" ? .simdi : .parcali }

    /// Karnenin hâli; `plan` (sunucunun `ZamanaYaymaSonucu`) yoksa `nil` — bölüm çizilmez.
    static func karne(_ k: [String: SKHamJSON], ucretOrani: Double?, soz: Sozluk) -> Karne? {
        guard case .nesne(let s)? = k["plan"], case .nesne(let planlar)? = s["planlar"] else { return nil }
        let dil = soz.dil
        let karar = nesne(s["plan"])
        let sembol = metin(karar["sembol"]) ?? ""
        let a = nesne(planlar["now"])
        let b = nesne(planlar["spread"])
        // S-P06 d1: önde olan defterden (`defterFarki`); alanı olmayan eski karnede pilot kaydı `plan.onde`.
        let onde: String?
        if case .nesne(let df)? = k["defterFarki"] { onde = metin(df["onde"]) } else { onde = metin(s["onde"]) }
        let ondeAdi = planAdi(onde, soz)
        let gap = farkP1x(k["cumle"])
        // Önde plan varken `gap` > berabere eşiği → `pnl` `+$` basar (pilot `+CK.usd`); berabere «NEAR TIE $x».
        let gapUsd = gap.map(SKTrainPara.dolar)
        let fark = ondeAdi != nil
            ? gapUsd.map { SKSanalDolar.pnl($0, dil: dil) } ?? "—"
            : String(format: soz.t("sk.train.ikiplan.berabere", "NEAR TIE %@"), gapUsd.map { SKSanalDolar.metin($0, dil: dil) } ?? "—")
        let parca = sayi(karar["parca"]).map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—"
        let aralik = metin(karar["aralik"]).map { SKTrainZaman.aralik($0, dil: dil) } ?? "—"
        let tutar = sayi(karar["tutar"]).map { SKSayi.fiyat($0, dil: dil, hane: 0) } ?? "—"
        let bitis = sayi(s["bitisFiyati"]).map { SKSayi.fiyat($0, dil: dil, hane: 2) } ?? "—"
        let q = adetHanesi(sembol)
        let ucretEtiketi = String(format: soz.t("sk.train.etiket.ucret", "FEE · %@"),
                                  ucretOrani.map { SKSayi.bps($0 * 10_000, dil: dil) } ?? "—")

        func satir(_ anahtar: String, _ v: String, _ f: ([String: SKHamJSON]) -> Hucre) -> Satir {
            Satir(etiket: soz.t(anahtar, v), simdi: f(a), parcali: f(b))
        }
        func duz(_ x: String?) -> Hucre { Hucre(metin: x ?? "—", rol: .metin) }
        func pnl(_ usd: Double?) -> Hucre {
            guard let usd else { return Hucre(metin: "—", rol: .soluk) }
            return Hucre(metin: SKSanalDolar.pnl(usd, dil: dil), rol: yonRolu(usd))
        }
        let p1x: (SKHamJSON?) -> Double? = { v in sayi(v).flatMap { Int(exactly: $0) }.map(SKTrainPara.dolar) }

        let ust = [
            satir("sk.train.ikiplan.ortUcret", "AVG + FEE") { duz(sayi($0["ort"]).map { SKSayi.fiyat($0, dil: dil, hane: 2) }) },
            Satir(etiket: tabanSembol(sembol), simdi: duz(sayi(a["adet"]).map { SKSayi.sayi($0, hane: q, dil: dil) }),
                  parcali: duz(sayi(b["adet"]).map { SKSayi.sayi($0, hane: q, dil: dil) })),
            satir("sk.train.ikiplan.sonDeger", "FINAL VALUE") { duz(sayi($0["sonDeger"]).map { SKSanalDolar.metin($0, dil: dil) }) },
            satir("sk.train.ikiplan.brut", "GROSS P/L") { pnl(p1x($0["brutP1x"])) },
            Satir(etiket: ucretEtiketi, simdi: duz(p1x(a["ucretP1x"]).map { eksi($0, dil) }),
                  parcali: duz(p1x(b["ucretP1x"]).map { eksi($0, dil) })),
            satir("sk.train.ikiplan.net", "NET P/L") { pnl(p1x($0["netP1x"])) },
            satir("sk.train.ikiplan.basaBasHareketi", "BREAK-EVEN MOVE") {
                duz(sayi(nesne($0["basabas"])["yuzde"]).map { SKSayi.yuzde($0, dil: dil, hane: 2) })
            },
            satir("sk.train.ikiplan.basaBasDolar", "BREAK-EVEN · $") {
                duz(sayi(nesne($0["basabas"])["fark"]).map { SKSanalDolar.pnl($0, dil: dil) })
            },
        ]
        let alt2 = [
            satir("sk.train.ikiplan.enKotu", "WORST MOMENT") { pnl(sayi($0["enKotu"])) },
            satir("sk.train.ikiplan.enIyi", "BEST MOMENT") { pnl(sayi($0["enIyi"])) },
            satir("sk.train.ikiplan.genislik", "RANGE") { duz(sayi($0["genislik"]).map { SKSanalDolar.metin($0, dil: dil) }) },
            satir("sk.train.ikiplan.diptenUzak", "ABOVE CAMPAIGN LOW") {
                duz(sayi($0["diptenUzakYuzde"]).map { SKSayi.yuzde($0, dil: dil, hane: 2) })
            },
        ]
        let dipTepe: String
        if let dip = sayi(s["dip"]), let tepe = sayi(s["tepe"]) {
            let yuzde = sayi(s["dipTepeYuzde"]).map { SKSayi.yuzde($0, dil: dil, hane: 2).replacingOccurrences(of: "+", with: "") } ?? "—"
            dipTepe = kaba(dip, dil) + " – " + kaba(tepe, dil) + " · " + yuzde
        } else {
            dipTepe = "—"
        }
        let secim = metin(karar["secim"])
        return Karne(
            rozet: tabanSembol(sembol) + " · " + parca + " × " + aralik,
            ondeEtiketi: ondeAdi != nil ? soz.t("sk.train.ikiplan.ondeBitis", "AHEAD AT THE FINISH") : soz.t("sk.train.ikiplan.bitis", "AT THE FINISH"),
            onde: ondeAdi.map { Hucre(metin: $0, rol: planRolu(onde)) },
            fark: fark,
            alt: String(format: soz.t("sk.train.ikiplan.tutarBitis", "on %1$@ · end price %2$@"), tutar, bitis),
            ust: ust, alt2: alt2,
            dipTepeEtiketi: soz.t("sk.train.ikiplan.dipTepe", "CAMPAIGN LOW–HIGH"), dipTepe: dipTepe,
            secim: planAdi(secim, soz) ?? "—",
            secimAnahtari: planAdi(secim, soz) != nil ? secim : nil)
    }

    /// Pilot `CK.cls`: cent'e yuvarlanmış tutarın yönü (`SKSanalDolar.yon`); sıfır soluk.
    static func yonRolu(_ usd: Double) -> Rol {
        switch SKSanalDolar.yon(usd) {
        case 1: return .veri
        case -1: return .zarar
        default: return .soluk
        }
    }

    /// Pilot `eksi` (:324): ücret eksi işaretiyle (KARAR 52 d, ASCII `-` `$`dan önce); sıfır işaretsiz.
    static func eksi(_ usd: Double, _ dil: SKParaDili) -> String {
        let m = SKSanalDolar.metin(usd, dil: dil)
        return SKSanalDolar.yon(usd) == 0 ? m : "-" + m
    }

    /// Pilot `kaba` (:417): `$` + 1000 üstü 0 hane, altı 2 hane.
    static func kaba(_ f: Double, _ dil: SKParaDili) -> String {
        SKSayi.fiyat(f, dil: dil, hane: f > 1000 ? 0 : 2)
    }

    /// Sunucunun fark büyüklüğü: karne cümlesinin `gap` değeri (`tutar`, işaretsiz P1X; Server `zamanaYaymaCumleleri`).
    static func farkP1x(_ cumle: SKHamJSON?) -> Int? {
        guard case .dizi(let satirlar)? = cumle else { return nil }
        for case .nesne(let o) in satirlar {
            if case .nesne(let d)? = o["degerler"], case .nesne(let g)? = d["gap"],
               let n = sayi(g["deger"]), let p = Int(exactly: n) {
                return p
            }
        }
        return nil
    }

    private static func nesne(_ v: SKHamJSON?) -> [String: SKHamJSON] {
        if case .nesne(let o)? = v { return o }
        return [:]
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
// IKIPLAN-SAF:SON

// MARK: - Görünüm

/// İki planın karnesi (pilot kare 4). Satırlar saf katmandan; burada yalnız çizim.
struct SKIkiPlanKarnesi: View {
    let karne: [String: SKHamJSON]
    let ucretOrani: Double?
    let sablonlar: [String: String]

    var body: some View {
        if let k = SKIkiPlanKarneSunum.karne(karne, ucretOrani: ucretOrani, soz: .uygulama) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                HStack(spacing: normalizeWidth(6)) {
                    Text(verbatim: k.ondeEtiketi).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Spacer(minLength: 0)
                    SKRozet(metin: k.rozet, renk: .rdlSoluk)
                }
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    if let o = k.onde {
                        Text(verbatim: o.metin).rdlYazi(.buyukDeger).foregroundStyle(Self.renk(o.rol)).skTekSatir()
                    }
                    Text(verbatim: k.fark).rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
                }
                Text(verbatim: k.alt).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                SKIkiPlanTablosu(satirlar: k.ust.map(Self.tabloSatiri), secim: k.secimAnahtari.flatMap(SKIkiPlan.init(rawValue:)))
                    .padding(.top, normalizeHeight(4))
                Rectangle().fill(Color.rdlCizgi).frame(height: 1)
                SKIkiPlanTablosu(satirlar: k.alt2.map(Self.tabloSatiri))
                SKKotasyonSatiri(etiket: k.dipTepeEtiketi, deger: k.dipTepe, degerRengi: .rdlVeri)
                HStack(spacing: normalizeWidth(6)) {
                    Text(verbatim: AppLocale.t("sk.train.ikiplan.secimin", value: "YOUR PICK"))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Spacer(minLength: 0)
                    SKRozet(metin: k.secim, renk: .rdlVurgu)
                }
                ForEach(Array(notlar.enumerated()), id: \.offset) { _, m in
                    Text(verbatim: m).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    /// Pilot kare 4 :152 sabit satırı — sunucunun `not[]`u, dersin şablonuyla; şablonu yoksa satır yok.
    private var notlar: [String] {
        (karne["not"]?.dizi ?? []).compactMap(SKCumleSatiri.init).compactMap { $0.metin(sablonlar) }
    }

    private static func tabloSatiri(_ s: SKIkiPlanKarneSunum.Satir) -> SKIkiPlanTablosu.Satir {
        .init(etiket: s.etiket, simdi: s.simdi.metin, parcali: s.parcali.metin,
              simdiRengi: renk(s.simdi.rol), parcaliRengi: renk(s.parcali.rol))
    }

    /// Rol → renk (tek tablo). Plan rolleri `SKIkiPlan.renk` (§4 S3 karşılaştırma planı).
    static func renk(_ r: SKIkiPlanKarneSunum.Rol) -> Color {
        switch r {
        case .metin: return .rdlMetin
        case .soluk: return .rdlSoluk
        case .veri: return .rdlVeri
        case .zarar: return .rdlZarar
        case .simdi: return SKIkiPlan.now.renk
        case .parcali: return SKIkiPlan.spread.renk
        case .vurgu: return .rdlVurgu
        }
    }
}

extension SKIkiPlanKarneSunum.Sozluk {
    /// Uygulama dili (`AppLocale`).
    static var uygulama: Self {
        .init(dil: AppLocale.paraDili, t: { AppLocale.t($0, value: $1) })
    }
}
