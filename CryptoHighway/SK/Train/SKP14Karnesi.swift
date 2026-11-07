//
//  SKP14Karnesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P14 «Valuation pace» karnesi (kare 4) — I-P14b
//
//  Sunucunun karnesi (`SeferDto.karne`, `P14KarnesiSemasi`, S-P14-2b) `SKTrainP14KarnesiDTO`ya çözülür (sözleşme probu
//  `sk_p14_gosterge_guard` G12, Server'ın gerçek `p14Karnesi` çıktısına karşı). Pilot `P14-Y032` kare 4 (:144-162, `karneCiz`
//  :652-689) sırasıyla — P06 karnesinin (`SKIkiPlanKarnesi`) dizilişi ve ortak tablosu (`SKIkiPlanTablosu`), P14 satırlarıyla:
//    · AHEAD AT THE FINISH / AT THE FINISH + rozet `BTC · 14 × 1D` · önde planın adı (rolü) + fark / NEAR TIE $x
//    · `on $5,000 · end price $x` (`p14.karne.nakitBitis`, Onay 233; TR «nakit …», P06'nın «tutar …»ı değil)
//    · tablo AVG + FEE · adet · CASH LEFT · FINAL VALUE · GROSS P/L · FEE · NET P/L · FILLS ║ WORST MOMENT · BEST MOMENT ·
//      CHEAP STEPS n / N [· cash gone at step k] · VOID STEPS v [· from record r]
//    · YOUR PICK rozeti · sunucunun `not[]` satırları (dersin `sonucCumleleri` şablonu; VOID notu) · sabit karne notu
//  Öğretmen cümlesi (`cumle[]`, kare 5) `SKKarne` › `SKOgretmenCumlesi` yolundan; burada ikinci kez çizilmez. Ödül satırı
//  yalnız `SKTrainOdulDTO` (`SKKarne`); «Cheap Days» rozeti KARAR 35 tablosu dolana dek çizilmez (P14-PLAN §2.1).
//  HESAP YOK (T1): her sayı karneden. Önde olan `defterFarki.onde` (nil = NEREDEYSE BERABERE); fark büyüklüğü `defterFarki.
//  farkP1x` (hızlı − düz NET, cent) — önde planın yönünde okunur. Adım numarası sunucunun 0 tabanlı `nakitTukendiAdim`ı + 1 (pilot
//  `r.B.dry+1`, defter numarasıyla aynı biçim).
//

import SwiftUI

struct SKP14Karnesi: View {
    let karne: [String: SKHamJSON]
    var ucretOrani: Double? = nil
    var sablonlar: [String: String] = [:]
    /// Sefer sürüyor ve karne henüz yok → pilot kare 4 boş hâli «No campaign finished yet.».
    var seferAcik = false

    /// Karnenin P14 DTO'su; P14 değilse ya da çözülemezse `nil` (eski Server · başka kip).
    static func cozumle(_ karne: [String: SKHamJSON]) -> SKTrainP14KarnesiDTO? { SKTrainP14KarnesiDTO(.nesne(karne)) }

    var body: some View {
        if let k = Self.cozumle(karne) {
            dolu(k)
        } else if seferAcik {
            Text(verbatim: AppLocale.t("sk.train.p14.karne.bos", value: "No campaign finished yet."))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).fixedSize(horizontal: false, vertical: true)
        }
    }

    private func dolu(_ k: SKTrainP14KarnesiDTO) -> some View {
        let dil = AppLocale.paraDili
        let s = k.plan
        let onde = k.defterFarki.onde.flatMap(SKP14Plan.init(rawValue:))
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: onde != nil ? AppLocale.t("sk.train.ikiplan.ondeBitis", value: "AHEAD AT THE FINISH")
                                           : AppLocale.t("sk.train.ikiplan.bitis", value: "AT THE FINISH"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                SKRozet(metin: SKIkiPlanSaf.tabanSembol(s.plan.sembol) + " · " + SKSayi.sayi(Double(s.plan.adim), hane: 0, dil: dil)
                        + " × " + SKTrainZaman.aralik(s.plan.aralik, dil: dil), renk: .rdlSoluk)
            }
            HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                if let onde {
                    Text(verbatim: onde.ad).rdlYazi(.buyukDeger).foregroundStyle(onde.renk).skTekSatir()
                }
                Text(verbatim: Self.fark(k, onde: onde, dil: dil)).rdlYazi(.buyukDeger).monospacedDigit()
                    .foregroundStyle(Color.rdlMetin).skTekSatir()
            }
            // Onay 233: P14'ün kendi satırı «nakit … · bitiş fiyatı …» (P06'nın «tutar …» satırı değil).
            Text(verbatim: String(format: AppLocale.t("sk.train.p14.karne.nakitBitis", value: "on %1$@ · end price %2$@"),
                                  SKSayi.fiyat(Double(s.plan.tutar), dil: dil, hane: 0), SKSanalDolar.fiyat(s.bitisFiyati, dil: dil)))
                .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
            SKIkiPlanTablosu(satirlar: Self.ust(s, ucretOrani: ucretOrani, dil: dil), ek: Self.alt(s, dil: dil),
                             tamSatir: .init(etiket: AppLocale.t("sk.train.p14.karne.ucuzAdim", value: "CHEAP STEPS"),
                                             deger: Self.ucuzAdim(k, dil: dil), renk: .rdlMetin),
                             ekTamSatirlar: [.init(etiket: AppLocale.t("sk.train.p14.karne.voidAdim", value: "VOID STEPS"),
                                                   deger: Self.voidAdim(k, dil: dil), renk: .rdlMetin)],
                             basliklar: SKP14Plan.tabloBasliklari)
                .padding(.top, normalizeHeight(4))
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: AppLocale.t("sk.train.ikiplan.secimin", value: "YOUR PICK"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                SKRozet(metin: SKP14Plan(rawValue: s.plan.secim)?.ad ?? "—", renk: .rdlVurgu)
            }
            ForEach(Array((k.notSatirlari.compactMap { $0.metin(sablonlar) } + [Self.sabitNot]).enumerated()), id: \.offset) { _, m in
                Text(verbatim: m).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    static var sabitNot: String {
        AppLocale.t("sk.train.p14.karne.not",
                    value: "The result is what the market gave in this campaign. It does not say which plan is better in general.")
    }

    /// `+$x` (önde plan) · `NEAR TIE $x` (berabere). Büyüklük defterin cent farkı; önde planın yönünde okunur.
    static func fark(_ k: SKTrainP14KarnesiDTO, onde: SKP14Plan?, dil: SKParaDili) -> String {
        let f = k.defterFarki.farkP1x
        switch onde {
        case .paced: return SKSanalDolar.pnl(SKTrainPara.dolar(f), dil: dil)
        case .flat: return SKSanalDolar.pnl(SKTrainPara.dolar(-f), dil: dil)
        case nil: return String(format: AppLocale.t("sk.train.ikiplan.berabere", value: "NEAR TIE %@"),
                                SKSanalDolar.metin(SKTrainPara.dolar(abs(f)), dil: dil))
        }
    }

    static func ucuzAdim(_ k: SKTrainP14KarnesiDTO, dil: SKParaDili) -> String {
        let n = SKSayi.sayi(Double(k.ucuzAdim), hane: 0, dil: dil) + " / " + SKSayi.sayi(Double(k.plan.adimSayisi), hane: 0, dil: dil)
        guard let d = k.plan.nakitTukendiAdim else { return n }
        return n + " · " + String(format: AppLocale.t("sk.train.p14.karne.nakitTukendi", value: "cash gone at step %@"),
                                  SKSayi.sayi(Double(d + 1), hane: 0, dil: dil))
    }

    static func voidAdim(_ k: SKTrainP14KarnesiDTO, dil: SKParaDili) -> String {
        let v = SKSayi.sayi(Double(k.voidAdim), hane: 0, dil: dil)
        guard k.plan.kayittanAdim > 0 else { return v }
        return v + " · " + String(format: AppLocale.t("sk.train.p14.karne.kayittan", value: "from record %@"),
                                  SKSayi.sayi(Double(k.plan.kayittanAdim), hane: 0, dil: dil))
    }

    // MARK: - Tablo (pilot :670-679)

    private static func ust(_ s: SKTrainP14SonucDTO, ucretOrani: Double?, dil: SKParaDili) -> [SKIkiPlanTablosu.Satir] {
        let a = s.planlar.flat, b = s.planlar.paced
        let q = SKIkiPlanSaf.adetHanesi(s.plan.sembol)
        func fiyat(_ x: Double?) -> String { x.map { SKSanalDolar.fiyat($0, dil: dil) } ?? "—" }
        func usd(_ x: Double) -> String { SKSanalDolar.metin(x, dil: dil) }
        func p1x(_ x: Int) -> String { SKSanalDolar.pnl(SKTrainPara.dolar(x), dil: dil) }
        func renk(_ x: Int) -> Color { skParaYonRengi(SKTrainPara.dolar(x)) }
        return [
            .init(etiket: AppLocale.t("sk.train.ikiplan.ortUcret", value: "AVG + FEE"), simdi: fiyat(a.ort), parcali: fiyat(b.ort),
                  simdiRengi: a.ort == nil ? .rdlSoluk : .rdlMetin, parcaliRengi: b.ort == nil ? .rdlSoluk : .rdlMetin),
            .init(etiket: SKIkiPlanSaf.tabanSembol(s.plan.sembol),
                  simdi: SKSayi.sayi(a.adet, hane: q, dil: dil), parcali: SKSayi.sayi(b.adet, hane: q, dil: dil)),
            .init(etiket: AppLocale.t("sk.train.p14.karne.kalanNakit", value: "CASH LEFT"), simdi: usd(a.kalanNakit), parcali: usd(b.kalanNakit)),
            .init(etiket: AppLocale.t("sk.train.ikiplan.sonDeger", value: "FINAL VALUE"), simdi: usd(a.sonDeger), parcali: usd(b.sonDeger)),
            .init(etiket: AppLocale.t("sk.train.ikiplan.brut", value: "GROSS P/L"), simdi: p1x(a.brutP1x), parcali: p1x(b.brutP1x),
                  simdiRengi: renk(a.brutP1x), parcaliRengi: renk(b.brutP1x)),
            .init(etiket: SKP14KosuSunum.ucretEtiketi(ucretOrani),
                  simdi: SKIkiPlanKarneSunum.eksi(SKTrainPara.dolar(a.ucretP1x), dil),
                  parcali: SKIkiPlanKarneSunum.eksi(SKTrainPara.dolar(b.ucretP1x), dil)),
            .init(etiket: AppLocale.t("sk.train.ikiplan.net", value: "NET P/L"), simdi: p1x(a.netP1x), parcali: p1x(b.netP1x),
                  simdiRengi: renk(a.netP1x), parcaliRengi: renk(b.netP1x)),
            .init(etiket: AppLocale.t("sk.train.p14.karne.dolum", value: "FILLS"),
                  simdi: SKSayi.sayi(Double(a.dolumSayisi), hane: 0, dil: dil), parcali: SKSayi.sayi(Double(b.dolumSayisi), hane: 0, dil: dil)),
        ]
    }

    private static func alt(_ s: SKTrainP14SonucDTO, dil: SKParaDili) -> [SKIkiPlanTablosu.Satir] {
        let a = s.planlar.flat, b = s.planlar.paced
        func pnl(_ x: Double) -> String { SKSanalDolar.pnl(x, dil: dil) }
        return [
            .init(etiket: AppLocale.t("sk.train.ikiplan.enKotu", value: "WORST MOMENT"), simdi: pnl(a.enKotu), parcali: pnl(b.enKotu),
                  simdiRengi: skParaYonRengi(a.enKotu), parcaliRengi: skParaYonRengi(b.enKotu)),
            .init(etiket: AppLocale.t("sk.train.ikiplan.enIyi", value: "BEST MOMENT"), simdi: pnl(a.enIyi), parcali: pnl(b.enIyi),
                  simdiRengi: skParaYonRengi(a.enIyi), parcaliRengi: skParaYonRengi(b.enIyi)),
        ]
    }
}
