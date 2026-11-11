//
//  SKTusVitrini.swift
//  CryptoHighway · Satoshi's Keyboard · ortak tuşun üç hâli — çağrı yeri başına görsel kabul (YALNIZ DEBUG)
//
//  ═══ NE · NİYE ═════════════════════════════════════════════════════════════
//  K4 bulgu 1 (2026-11-06): meşgul tuş kapalıyla aynı %45 soluklukta çiziliyordu; düzeltme ORTAK bileşende
//  (`SKPiyasaBirincilTus` · `SKPiyasaIkincilTus`, `SKTusHali`). Orkestra: rol kuralının görsel kabulü her çağrı yerinden
//  meşgul/kapalı birer karedir. Meşgul hâl canlıda bir istek süresince (≈ 10–200 ms) görünür ve çoğu yer canlı bir
//  pozisyon/sefer ister → simde yakalanamaz. Bu vitrin her çağrı yerinin GERÇEK sözünü, rengini ve sebep satırını aynı
//  bileşene verip üç hâli (açık · kapalı + sebep · meşgul) 375 pt'lik genişlikte ImageRenderer'la `SK_KARE_DIZIN`e
//  çizer. `-sk_tus_vitrini` ile açılır (`CryptoHighwayUITests/TusVitriniKare.swift`). Ağ yok, yazım yok. Release'te yok.
//  K31 (2026-11-06): tema `-sk_tema <ad>` başlatma argümanıyla (TemaYonetici argüman alanı, kalıcı yazım yok); kare adı
//  `tus-<tema>-<yer>.png` (TR: `tus-tr-<tema>-<yer>.png`, I-P14 rol düzeltmesi — uzun TR sebebin sarması), renk şeması
//  temanın (`SKTema.renkSemasi`: simple/focus açık).
//

#if DEBUG
import SwiftUI

struct SKTusVitrini: View {
    static var acik: Bool { ProcessInfo.processInfo.arguments.contains("-sk_tus_vitrini") }

    @State private var sonuc = "tus-vitrini|ciziliyor"

    var body: some View {
        Text(verbatim: sonuc)
            .rdlYazi(.satirMetni)
            .foregroundStyle(Color.rdlMetin)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(12)
            .background(Color.rdlZemin)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: sonuc))
            .accessibilityIdentifier("tus.vitrini.sonuc")
            .task { sonuc = Self.ciz() }
    }

    /// Çağrı yeri: ad · birincil mi · söz (açık) · söz (meşgul; çoğu yer aynı sözü tutar) · kapalı sebebi · renk.
    struct Yer {
        let ad: String
        let birincil: Bool
        let soz: String
        var mesgulSozu: String? = nil
        let sebep: String?
        var renk: Color = .rdlVurgu
    }

    static var yerler: [Yer] {
        let t = { (a: String, v: String) in AppLocale.t(a, value: v) }
        let p08Ac = String(format: t("sk.train.p08.ac", "OPEN %1$@ %2$@"), SKP08Sunum.yon(.long),
                           SKP08Sunum.kaldirac(10, dil: AppLocale.paraDili))
        return [
            Yer(ad: "p10-kilit", birincil: true, soz: t("sk.train.p10.kilitle", "LOCK GUESS"),
                mesgulSozu: t("sk.train.p10.kilitleniyor", "LOCKING…"), sebep: t("sk.train.p10.kilit.TUR_DOLU", "")),
            Yer(ad: "p09-rejim", birincil: true, soz: t("sk.train.p09.kilitleniyor", "LOCKING…"), sebep: nil),
            Yer(ad: "p08-ac", birincil: true, soz: p08Ac, sebep: t("sk.train.p08.akisYok", "Price feed offline. Distance paused.")),
            Yer(ad: "p08-kapat", birincil: false, soz: t("sk.train.p08.kapat", "CLOSE POSITION"),
                sebep: t("sk.train.p08.akisYok", "Price feed offline. Distance paused."), renk: .rdlMetin),
            Yer(ad: "likidite-kilit", birincil: true, soz: t("sk.train.p07.kilitle", "LOCK & SELL"),
                mesgulSozu: t("sk.train.p07.satiliyor", "SELLING…"),
                sebep: t("sk.train.p07.cevrimdisi", "OFFLINE: no live book, LOCK & SELL waits.")),
            Yer(ad: "likidite-oyna", birincil: true, soz: t("sk.train.p07.oyna", "PLAY ROUND"), sebep: nil),
            Yer(ad: "oynatici-start", birincil: true, soz: t("sk.train.eylem.basla", "START"),
                sebep: t("sk.train.eylem.yeniSefer", "START A NEW CAMPAIGN")),
            // I-P14 rol düzeltmesi (kilit sebebi cümle rolü, 2 satır): sebep satırı çağrı yerinin GERÇEK sebebiyle çizilir.
            Yer(ad: "yayma-baslat", birincil: true, soz: t("sk.train.yayma.baslat", "START BOTH PLANS"),
                sebep: t("sk.train.yayma.cevrimdisi", "OFFLINE: no live price, START waits.")),
            Yer(ad: "p14-baslat", birincil: true, soz: t("sk.train.yayma.baslat", "START BOTH PLANS"),
                sebep: t("sk.train.p14.gostergeYok", "No gauge yet: daily closes have not arrived. START is locked.")),
            Yer(ad: "yayma-birak", birincil: false, soz: t("sk.train.ikiplan.tekrarBas", "TAP AGAIN"), sebep: nil, renk: .rdlZarar),
            Yer(ad: "launch-form", birincil: true, soz: SKPiyasaMetin.t("sk.m3.piyasa.form.baslat", "LAUNCH"),
                sebep: SKPiyasaMetin.t("sk.m3.piyasa.form.eksik", "Enter a name (2–24) and a ticker (2–8) first.")),
            Yer(ad: "launch-al", birincil: true, soz: SKPiyasaMetin.t("sk.m3.piyasa.al.tus", "BUY"), sebep: SKPiyasaHatasi.lansmanBitti.metin),
            Yer(ad: "launch-sat", birincil: false, soz: SKPiyasaMetin.t("sk.m3.piyasa.canta.sat", "SELL"), sebep: nil, renk: .rdlZarar),
            Yer(ad: "launch-talep", birincil: false, soz: SKPiyasaMetin.t("sk.m3.piyasa.lansman.talep", "CLAIM"),
                sebep: SKPiyasaHatasi.bugunTalepEdildi.metin),
            Yer(ad: "manip-bilet", birincil: true, soz: SKPiyasaMetin.t("sk.m3.piyasa.bilet.longAc", "OPEN LONG"),
                sebep: SKPiyasaHatasi.pozisyonAcik.metin),
            Yer(ad: "manip-emir", birincil: false, soz: SKPiyasaMetin.t("sk.m3.piyasa.emir.ver", "PLACE LIMIT ORDER"),
                sebep: SKPiyasaMetin.t("sk.m3.piyasa.emir.eksik", "Enter a price and a size first.")),
            Yer(ad: "manip-kapat", birincil: false, soz: SKPiyasaMetin.t("sk.m3.piyasa.pozisyon.kapat", "CLOSE"), sebep: nil),
        ]
    }

    @ViewBuilder
    static func tus(_ y: Yer, acik: Bool, yukleniyor: Bool) -> some View {
        let soz = yukleniyor ? (y.mesgulSozu ?? y.soz) : y.soz
        if y.birincil {
            SKPiyasaBirincilTus(metin: soz, acik: acik, sebep: y.sebep, yukleniyor: yukleniyor) {}
        } else {
            SKPiyasaIkincilTus(metin: soz, renk: y.renk, acik: acik, sebep: y.sebep, yukleniyor: yukleniyor) {}
        }
    }

    /// Her yer için tek kare: üstten açık · kapalı (+ sebep) · meşgul. `tus-vitrini|kare=n|yer=m|`.
    static func ciz() -> String {
        let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"]
        // 375 pt'lik cihazın (iPhone 13 mini, kullanılabilir 375×728) ölçeği; genişlik oynatıcının içi.
        Normalize.olcumBoyutu = CGSize(width: 375, height: 728)
        defer { Normalize.olcumBoyutu = nil }
        let w = 375 - 2 * normalize(12)
        var kare = 0
        for y in yerler {
            let r = ImageRenderer(content: VStack(alignment: .leading, spacing: 16) {
                tus(y, acik: true, yukleniyor: false)
                tus(y, acik: false, yukleniyor: false)
                tus(y, acik: false, yukleniyor: true)
            }
            .padding(normalize(12))
            .frame(width: w)
            // Ekranın düz zemini: kart malzemesi ImageRenderer'da saydam çizilir (açık gri) ve hâlleri yanlış gösterir.
            .background(Color.rdlZemin)
            .environment(\.colorScheme, TemaYonetici.ortak.etkinTema.renkSemasi))
            r.proposedSize = ProposedViewSize(width: w, height: nil)
            r.scale = 3
            if let dizin, let png = r.uiImage?.pngData(),
               (try? png.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("tus-\(AppLocale.paraDili == .tr ? "tr-" : "")\(TemaYonetici.ortak.etkinTema.rawValue)-\(y.ad).png"))) != nil {
                kare += 1
            }
        }
        // K32: zarar rolünün METİN kullanımı (tuş dışı) — ISKA rozeti, eksi korelasyon, eksi fiyat farkı; yazılar katalogdan ve
        // gerçek biçimleyicilerden (`SKP10Sunum.r`, `SKSayi`), rol rengi `rdlZarar`. Roller: rozet · büyük değer · satır metni (etiket
        // rolü zarar renginde çizilmez — `sk_etiket_rengi`).
        let dil = AppLocale.paraDili
        let metin = ImageRenderer(content: VStack(alignment: .leading, spacing: 16) {
            SKRozet(metin: AppLocale.t("sk.train.p10.iska", value: "MISS"), renk: .rdlZarar)
            Text(verbatim: SKP10Sunum.r(-0.95, dil: dil)).rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlZarar).skTekSatir()
            Text(verbatim: SKSayi.sayi(-12.5, hane: 2...2, dil: dil)).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlZarar)
                .skTekSatir()
            SKRozet(metin: AppLocale.t("sk.train.durum.iflas", value: "BUST"), renk: .rdlZarar)
        }
        .padding(normalize(12))
        .frame(width: w, alignment: .leading)
        .background(Color.rdlZemin)
        .environment(\.colorScheme, TemaYonetici.ortak.etkinTema.renkSemasi))
        metin.proposedSize = ProposedViewSize(width: w, height: nil)
        metin.scale = 3
        if let dizin, let png = metin.uiImage?.pngData(),
           (try? png.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("zarar-\(TemaYonetici.ortak.etkinTema.rawValue)-metin.png"))) != nil {
            kare += 1
        }
        // X127-1: VURGU ÜSTÜ METİN — gerçek veride açılamayan iki çağrı yeri (CoinDetail: çiftin fiyatı yokken fiyat bloğu
        // düğme değil; TruePosition: sinyal kartı yok) GERÇEK kurucularıyla: `CoinDetailView.tradeDugmesi` ve `TruePositionCard`
        // (satırsız — yalnız «Execute» tuşu ölçülür; açık + bloklu). Ağ yok, sayı yok.
        let vurgu = ImageRenderer(content: VStack(alignment: .leading, spacing: 16) {
            CoinDetailView.tradeDugmesi {}
            TruePositionCard(positionName: "Long", imageName: "Check", rows: [], description: "", isExecuteBlocked: false)
            TruePositionCard(positionName: "Long", imageName: "Check", rows: [], description: "", isExecuteBlocked: true)
        }
        .padding(normalize(12))
        .frame(width: w, alignment: .leading)
        .background(Color.rdlZemin)
        .environment(\.colorScheme, TemaYonetici.ortak.etkinTema.renkSemasi))
        vurgu.proposedSize = ProposedViewSize(width: w, height: nil)
        vurgu.scale = 3
        if let dizin, let png = vurgu.uiImage?.pngData(),
           (try? png.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("vurgu-\(TemaYonetici.ortak.etkinTema.rawValue)-cta.png"))) != nil {
            kare += 1
        }
        return ["tus-vitrini", "kare=\(kare)", "yer=\(yerler.count + 1)", "tema=" + TemaYonetici.ortak.etkinTema.rawValue, ""].joined(separator: "|")
    }
}
#endif
