//
//  SKKalipKarnesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıbın karne bölümü (Blok 534-e · R2 madde 3)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Sunucunun sefer karnesi (`sefer.karne ?? sefer.araKarne`, ham sözlük) dersin
//  kendi sayılarıyla, pilotun kare 4/5 sırasıyla:
//   · P01 «Tur defteri» (`p01Karne`, pilot P01-T024:145–162): KAZANILAN TUR ·
//     NET · BRÜT SONUÇ · ÜCRET · BAŞA BAŞ · ORT. · BAŞA BAŞ · ATR · GİRİŞ ATR ·
//     ORT. · TP'DE / SL'DE ORTALAMA · ORTALAMA R:R. NET satırı seferin kendi
//     satırıdır (KARAR 39: Σ tur net), burada ikinci kez yazılmaz.
//   · P05 «Geç giriş · senin sayıların» (`p05Karne`, P05-T030:680–716): GİRİŞ ·
//     ORT. İŞARET ÖTESİ · ORT. GECİKME · ORT. STOP · BRÜT · ÜCRET · NET (kısa sütun
//     sözü `etiket.brutKisa/netKisa`, Onay 160 rol kararı; yalnız
//     girişler) · BAŞA BAŞ · ORT. + YAKIN / KOVALAMA tablosu (GİRİŞ · YEŞİL ·
//     ORT. NET R · ORT. STOP ATR).
//   · P03 tur sonu üçlüsü BREAKS · HELD · FELL BACK (`kirilim` · `tuttu` ·
//     `geriDondu`, P03-T014 kare 5; Brif 549 `SKP03Uclusu`) +
//     «Kırılım defterin» (`cagriKarnesi`, P03-T014:179–192/774): SEÇİM · N ·
//     TUT · DÖN · NET K/Z tablosu (HEMEN GİR · BEKLE · GEÇ · SEÇİLMEDİ) · ÜCRET ·
//     BRÜT → NET + SEÇMEDİKLERİN (BEKLE ŞARTI DURDURDU · …BUNLARDAN GERİ DÖNEN ·
//     GEÇTİKLERİN, GİRSEYDİN · NET · VOID · VERİ YOK; başlık `p03.almadiginDefter`).
//   · P02 «Sefer karnesi» (`p02Karnesi`, P02-T022:684-773, R3 I6 · Brif 548):
//     iflas rozeti «Campaign over» (zarar; sunucunun `durum` = IFLAS) + bakiye
//     eğrisi (`SKP02BakiyeEgrisi`: sefer sürerken k4 96 pt, bitince k5 140 pt;
//     dip + «+n% ↑» sunucunun `geriCikisYuzde`si). Sefer sürerken pilotun
//     bekleyen `.karakter` satırı (P02:752) `SKKarakterSatiri` ile (KARAR 141;
//     tek rol bileşeni). Bitince öğretmen cümlesi `SKKarne` › `SKOgretmenCumlesi`
//     yolundan 2,4 sn sonra gelir — burada ikinci kez çizilmez.
//   · P06 «İki plan» (`SKIkiPlanKarnesi`, P06-Y012 kare 4 :550-603, I-P06b): `SKP06Karnesi.swift`.
//   · P07 TOTAL SCORE (`likiditeEki.karne` `puanToplam` · `puanTavani`, I-P07b): `SKP07Karnesi.swift`; kapanan turun
//     defteri (pilot P07-A017 kare 3/4) `SKKarne` tur bölümünde (`SKP07TurDefteri`, P04 `SKBolgeKarnesi` emsali).
//   · P08 POSITIONS + iflas rozeti (`tasfiyeKarnesi`, I-P08b): `SKP08Karnesi.swift`; son kapanış kartı (pilot P08-T004
//     kare 5) `SKKarne` tur bölümünde (`SKP08SonKapanis`).
//   · P09 tur karnesi + okuma sonuçları (`rejimEki.karne` `tur` · `ders`, I-P09b): `SKP09Karnesi.swift`.
//   · P10 korelasyon tablosu + tahmin defteri + tur karnesi (`ikiliEki.karne` `tur` · `ders`, I-P10b): `SKP10Karnesi.swift`.
//   · P11 tur defteri + karne (`p11Karne`, I-P11b): `SKP11Karnesi.swift` (defterin tek sahibi, sefer sürerken de).
//   · P12 kayıp aynası + defter (`p12Karne`, I-P12b): `SKP12Karnesi.swift` (defterin tek sahibi, sefer sürerken de).
//   · P15 akış + seçim tabloları + tur karnesi (`sikismaKarnesi`, I-P15b): `SKP15Karnesi.swift`.
//   · P17 bölge tablosu + tur + ders karnesi (`tur` · `ders`, I-P17b): `SKP17Karnesi.swift`.
//  Pilotta olup sunucu karnesinde alanı olmayan satır (P05 «TODAY/BUGÜN»)
//  çizilmez — uydurma sayı yok (DURUM notu).
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1/T18) ════════════════
//  Her sayı sunucunun karnesinden; burada yalnız birim çevirisi (P1X → $) ve
//  biçim. Alan yoksa ya da sayı değilse «—»; sayım 0 iken pilot gibi «—».
//

import SwiftUI

/// Dersin karne bölümü; karnesi bu dosyada çizilmeyen kalıpta boş.
struct SKKalipKarnesi: View {
    let dersId: String
    let karne: [String: SKHamJSON]
    /// P02 eğrisinin yatay ekseni (dersin `TOTAL` sabiti); öteki dersler okumaz.
    var toplam: Int? = nil
    /// P09 «Round close» gold çipi (seferin `odul.gold`u, pilot sırası); öteki dersler okumaz.
    var odulGold: Int? = nil
    /// P10 Z1: sefer sürüyor mu (karne defteri yalnız biten seferde); öteki dersler okumaz.
    var seferAcik = false
    /// P06 ücret satırının oranı (dersin `FEE` sabiti, pilot `FEE · 0.1%`); öteki dersler okumaz.
    var ucretOrani: Double? = nil
    /// P06 karne notu (`not[]`) dersin `sonucCumleleri` şablonuyla yazılır; öteki dersler okumaz.
    var sablonlar: [String: String] = [:]
    /// P11 defterinin satır sayısı (seferin `hedefTur`u, ders sabiti `N`) ve bekleme satırının sayacı; öteki dersler okumaz.
    var hedefTur: Int? = nil
    var bitenTur = 0
    /// P11-PLAN §6 S1: süren P11 turu (defterin açık satırı, sunucunun `gorunurDurum`u); öteki dersler okumaz.
    var p11Acik: SKP11KarneSunum.AcikTur? = nil
    /// P15 VOID dipnotunun sebepleri (seferin VOID turlarının `sonuc.void`u); öteki dersler okumaz.
    var p15VoidSebepleri: [String]? = nil
    /// I-P16b: P16 kare 4 bağlamı — sefer kimliği (önizlemenin piyasa yolları), son tur yeri + `ROUND`, VOID sebepleri;
    /// öteki dersler okumaz.
    var seferId: String? = nil
    var p16TurYeri: SKTrainTurYeri? = nil
    var p16TurBoyu: Int? = nil
    var p16VoidSebepleri: [String]? = nil
    /// I-P17b: P17 tablosunun bölge kayıtları + «Round close» rozetinin sunucu durumu; öteki dersler okumaz.
    var p17Bolgeler: [SKHamJSON] = []
    var seferDurumu = ""
    var p17TurVoid = false

    /// I-P17b: P17 bağlamı (öteki dersler okumaz).
    func p17Baglami(bolgeler: [SKHamJSON], seferDurumu: String, turVoid: Bool) -> Self {
        var k = self
        k.p17Bolgeler = bolgeler
        k.seferDurumu = seferDurumu
        k.p17TurVoid = turVoid
        return k
    }

    var body: some View {
        switch dersId {
        case "P01": SKP01Karnesi(k: karne)
        case "P05": SKP05Karnesi(k: karne)
        case "P03": SKP03Karnesi(k: karne, seferAcik: seferAcik)
        case "P02": SKP02Karnesi(k: karne, toplam: toplam)
        // I-P06b (P06-PLAN §3): iki planın karnesi `SKP06Karnesi.swift` (bileşen kalıbın adıyla, P14 ortak payı).
        case "P06": SKIkiPlanKarnesi(karne: karne, ucretOrani: ucretOrani, sablonlar: sablonlar)
        // I-P07b (P07-PLAN §3): toplam puan `SKP07Karnesi.swift`; tur defteri (kare 3/4) `SKKarne`nin tur bölümünde.
        case "P07": SKP07Karnesi(karne: karne)
        // I-P08b (P08-PLAN §3): POSITIONS · IFLAS `SKP08Karnesi.swift`; son kapanış kartı (kare 5) `SKKarne` tur bölümünde.
        case "P08": SKP08Karnesi(karne: karne)
        // I-P09b (P09-PLAN §3): tur karnesi (kare 4) + okuma sonuçları (kare 5) `SKP09Karnesi.swift`; cümle `SKKarne`de.
        case "P09": SKP09Karnesi(karne: karne, gold: odulGold)
        // I-P10b (P10-PLAN §3): tablo + defter (kare 4) + tur karnesi (kare 5) `SKP10Karnesi.swift`; cümle `SKKarne`de.
        case "P10": SKP10Karnesi(karne: karne, gold: odulGold, seferAcik: seferAcik)
        // I-P11b (P11-PLAN §3 · §6 S1–S3): tur defteri (kare 4, TEK sahip) + karne satırları + bekleme satırı
        // `SKP11Karnesi.swift`; cümle `SKKarne`de.
        case "P11": SKP11Karnesi(karne: karne, hedef: hedefTur, seferAcik: seferAcik, bitenTur: bitenTur, acik: p11Acik,
                                  ucretOrani: ucretOrani)
        // I-P12b (P12-PLAN §3 · I-P12b): kayıp aynası + tur defteri (kare 4, TEK sahip) + bekleme satırı
        // `SKP12Karnesi.swift`; cümle `SKKarne`de (yalnız BITTI). Açık satır P11 ile aynı ekten (`p11Acik.girisMs`).
        case "P12": SKP12Karnesi(karne: karne, hedef: hedefTur, seferAcik: seferAcik, bitenTur: bitenTur,
                                  acikVar: p11Acik != nil, acikGirisMs: p11Acik?.girisMs, ucretOrani: ucretOrani)
        // I-P14b (P14-PLAN §3): iki planın karnesi P14 satırlarıyla `SKP14Karnesi.swift` (S-P14-2d sözleri); cümle `SKKarne`de.
        case "P14": SKP14Karnesi(karne: karne, ucretOrani: ucretOrani, sablonlar: sablonlar, seferAcik: seferAcik)
        // I-P15b (P15-PLAN §3): akış + seçim tabloları (kare 4) + tur karnesi (kare 5) + bekleme satırı `SKP15Karnesi.swift`;
        // olay listesi defterde (`SKDefterSunum.p15Satirlari`), cümle `SKKarne`de.
        case "P15": SKP15Karnesi(karne: karne, seferAcik: seferAcik, ucretOrani: ucretOrani, voidSebepleri: p15VoidSebepleri)
        // I-P16b (P16-PLAN §3): çağrı + piyasa tabloları (kare 4) + tur karnesi (kare 5) `SKP16Karnesi.swift`; olay listesi
        // defterde (`SKDefterSunum.p16Satirlari`), cümle `SKKarne`de.
        case "P16": SKP16Karnesi(karne: karne, seferId: seferId, seferAcik: seferAcik, gold: odulGold, turYeri: p16TurYeri,
                                  turBoyu: p16TurBoyu, voidSebepleri: p16VoidSebepleri)
        // I-P18b (S-P18-2 · e55c7669): tur karnesi (kare 5) + SURESI_DOLDU rozeti/satırı `SKP18Karnesi.swift`; kart defteri
        // ekranda (`SKKalipAkis`), cümle `SKKarne`de.
        case "P18": SKP18Karnesi(karne: karne, seferAcik: seferAcik, seferId: seferId)
        // I-P17b (P17-PLAN §3): tur + ders karnesi (kare 4–5) `SKP17Karnesi.swift`; bölge defteri `SKDefterSunum.p17Satirlari`,
        // cümle `SKKarne`de (`ders.cumle`).
        case "P17": SKP17Karnesi(karne: karne, bolgeler: p17Bolgeler, seferDurumu: seferDurumu, turVoid: p17TurVoid, gold: odulGold,
                                  sablonlar: sablonlar)
        default: EmptyView()
        }
    }

    /// Karnesi bu dosyada (P06: `SKP06Karnesi.swift`) çizilen dersler (karne kartında ayırıcı çizgi için).
    static func varMi(_ dersId: String) -> Bool { ["P17", "P01", "P02", "P03", "P05", "P06", "P07", "P08", "P09", "P10", "P11", "P12", "P14", "P15", "P16", "P18"].contains(dersId) }
}

// MARK: - Ortak okuma ve biçim

private extension Dictionary where Key == String, Value == SKHamJSON {
    func n(_ a: String) -> Double? {
        guard let v = self[a]?.sayi, v.isFinite else { return nil }
        return v
    }

    func nesne(_ a: String) -> [String: SKHamJSON]? { self[a]?.nesneDegeri }
}

private enum KB {
    static var dil: SKParaDili { AppLocale.paraDili }
    static func sayi(_ x: Double?) -> String { x.map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—" }
    /// Pilot `CK.kx(f1(x))+' ATR'`.
    static func atr(_ x: Double?) -> String { x.map { SKSayi.carpan($0, dil: dil, hane: 1...1) + " ATR" } ?? "—" }
    /// Pilot `CK.kx(x2(x))+' ATR'` (P01 `bexTxt`).
    static func atr2(_ x: Double?) -> String { x.map { SKSayi.carpan($0, dil: dil, hane: 2...2) + " ATR" } ?? "—" }
    /// Pilot `pc2(p)`: EN `0.20%` · TR `%0,20`.
    static func yuzde(_ p: Double) -> String { SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: 2) }
    static func pnl(_ p1x: Double?) -> String { p1x.map(SKTrainPara.pnl(ortalama:)) ?? "—" }
    static func renk(_ p1x: Double?) -> Color { p1x.map(SKTrainPara.renk(ortalama:)) ?? .rdlSoluk }
    static func ucret(_ p1x: Double?) -> String {
        AppLocale.t("sk.train.etiket.ucret", p1x.map(SKTrainPara.metin(ortalama:)) ?? "—")
    }
    /// X261 S18: ücret tutarı DEĞER sütununda (pilot P01-T024 kare 4 `<dd class="dn">`), etikette değil — `SKUcretSatiri`.
    static func ucretDegeri(_ p1x: Double?) -> String {
        guard let p1x else { return "—" }
        let m = SKTrainPara.metin(ortalama: p1x)
        return SKSanalDolar.yon(SKTrainPara.dolar(ortalama: p1x)) == 0 ? m : "-" + m
    }
    static func ucretRengi(_ p1x: Double?) -> Color {
        guard let p1x, SKSanalDolar.yon(SKTrainPara.dolar(ortalama: p1x)) != 0 else { return .rdlSoluk }
        return .rdlZarar
    }
}

// SK-KARNE-BASLIGI:BAS
/// Bölüm başlığı (pilot `kart-bas`, düz metin): satır rolü, karne kartının içinde. #454 (TF 2017 son tarama 9): P01–P18
/// karnelerinin HER bölüm / tablo / tur özeti başlığı bu tek bileşenden geçer — pilotların hepsi aynı `.kart-bas` sınıfını
/// kullanır (P10 «Your guesses» · P15 «Your choices» · P18 «Your reads», «Market readings», `k5-bas` «Delta round»), iOS
/// karnelerinin çoğunluğu da `.satirMetni` + `rdlMetin` karışık harf yazıyordu; sapanlar (P18 `.kartBasligi` «Fark turu»,
/// P18 gri etiket «OKUMALARIN») bu role bağlandı. Başlık SARAR (`skSatirSarar`, küçültme yok — P15 «Seçimlerin» ölçek
/// tabanına inip küçük görünüyordu); sağ öğe (rozet, sayaç) doğal eninde.
struct SKKarneBasligi<Sag: View>: View {
    let metin: String
    let sag: Sag

    init(metin: String, @ViewBuilder sag: () -> Sag) {
        self.metin = metin
        self.sag = sag()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            Text(verbatim: metin)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
                .skSatirSarar()
            Spacer(minLength: 0)
            sag.fixedSize()
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

extension SKKarneBasligi where Sag == EmptyView {
    init(metin: String) { self.init(metin: metin) { EmptyView() } }
}
// SK-KARNE-BASLIGI:SON

// MARK: - P01

private struct SKP01Karnesi: View {
    let k: [String: SKHamJSON]

    var body: some View {
        let n = k.n("n") ?? 0
        let be = k.nesne("beAvg")
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            SKKarneBasligi(metin: AppLocale.t("sk.train.p01.defter", value: "Round ledger"))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p01.kazanilanTur", value: "ROUNDS WON · NET"),
                             deger: n > 0 ? KB.sayi(k.n("w")) + " / " + KB.sayi(n) : "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.brut", value: "GROSS RESULT"),
                             deger: n > 0 ? KB.pnl(k.n("brutP1x")) : "—", degerRengi: KB.renk(k.n("brutP1x")))
            SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(), deger: KB.ucretDegeri(n > 0 ? k.n("ucretP1x") : nil),
                             degerRengi: KB.ucretRengi(n > 0 ? k.n("ucretP1x") : nil))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.basaBasOrt", value: "BREAK-EVEN · AVG"),
                             deger: be.flatMap(Self.basaBas) ?? "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p01.basaBasAtr", value: "BREAK-EVEN · ATR"),
                             deger: KB.atr2(be?.n("x")), degerRengi: .rdlVeri)
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p01.girisAtrOrt", value: "ATR AT ENTRY · AVG"),
                             deger: n > 0 ? k.n("atrAvg").map { SKSayi.fark($0, referans: nil, dil: KB.dil) } ?? "—" : "—",
                             degerRengi: .rdlVeri)
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p01.tpOrt", value: "AVERAGE AT TP"),
                             deger: KB.pnl(k.n("aw")), degerRengi: KB.renk(k.n("aw")))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p01.slOrt", value: "AVERAGE AT SL"),
                             deger: KB.pnl(k.n("al")), degerRengi: KB.renk(k.n("al")))  // X198: basılan değerden
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p01.rrOrt", value: "AVERAGE R:R"), deger: rrMetni)
        }
    }

    /// Pilot P01-T024:507 `beTxt`: `+$d · p%`.
    static func basaBas(_ b: [String: SKHamJSON]) -> String? {
        guard let d = b.n("d"), let p = b.n("p") else { return nil }
        return SKTrainPlanSatirlari.basaBasMetni((d: d, p: p, x: nil))
    }

    /// Pilot P01-T024:709 `1 : rr · NET 1 : rrN`.
    private var rrMetni: String {
        guard let rr = k.n("rr") else { return "—" }
        let net = k.n("rrN").map(SKTrainPlanSatirlari.rr) ?? "—"
        return SKTrainPlanSatirlari.rr(rr) + " · NET " + net
    }
}

// MARK: - P05

private struct SKP05Karnesi: View {
    let k: [String: SKHamJSON]

    var body: some View {
        let n = k.n("n") ?? 0
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            SKKarneBasligi(metin: AppLocale.t("sk.train.p05.sayilar", value: "Late entry · your numbers"))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p05.giris", value: "ENTRIES"), deger: KB.sayi(n))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p05.isaretOtesiOrt", value: "AVG PAST FLAG"),
                             deger: n > 0 ? KB.atr(k.n("past")) : "—", degerRengi: .rdlVeri)
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p05.gecikmeOrt", value: "AVG DELAY"),
                             deger: n > 0 ? k.n("delay").map(SKM3Bicim.gecen) ?? "—" : "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p05.stopOrt", value: "AVG STOP"),
                             deger: n > 0 ? KB.atr(k.n("stop")) : "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.brutKisa", value: "GROSS"),
                             deger: n > 0 ? KB.pnl(k.n("brutP1x")) : "—", degerRengi: KB.renk(k.n("brutP1x")))
            SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(), deger: KB.ucretDegeri(n > 0 ? k.n("ucretP1x") : nil),
                             degerRengi: KB.ucretRengi(n > 0 ? k.n("ucretP1x") : nil))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.netKisa", value: "NET"),
                             deger: n > 0 ? KB.pnl(k.n("netP1x")) : "—", degerRengi: KB.renk(k.n("netP1x")))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.basaBasOrt", value: "BREAK-EVEN · AVG"),
                             deger: basaBas)
            karsilastirma
        }
    }

    /// Pilot P05-T030:709 `pc2(p) · kx(f1(x)) ATR`.
    private var basaBas: String {
        guard let b = k.nesne("basaBas"), let p = b.n("p") else { return "—" }
        return KB.yuzde(p) + " · " + KB.atr(b.n("x"))
    }

    /// Pilot P05-T030:711–717 `.kars`: YAKIN / KOVALAMA.
    private var karsilastirma: some View {
        let e = k.nesne("early") ?? [:]
        let l = k.nesne("late") ?? [:]
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            SKKarneTabloSatiri(hucreler: ["", AppLocale.t("sk.train.p05.yakin", value: "NEAR FLAG"),
                                          AppLocale.t("sk.train.p05.kovalama", value: "CHASING")], baslik: true)
            SKKarneTabloSatiri(hucreler: [AppLocale.t("sk.train.p05.giris", value: "ENTRIES"), KB.sayi(e.n("n") ?? 0), KB.sayi(l.n("n") ?? 0)])
            SKKarneTabloSatiri(hucreler: [AppLocale.t("sk.train.p05.yesil", value: "GREEN"), Self.dolu(e) { KB.sayi($0.n("win")) }, Self.dolu(l) { KB.sayi($0.n("win")) }],
                               renkler: [.rdlSoluk, .rdlKazanc, .rdlKazanc])
            SKKarneTabloSatiri(hucreler: [AppLocale.t("sk.train.p05.netROrt", value: "AVG NET R"), Self.dolu(e, Self.r), Self.dolu(l, Self.r)])
            SKKarneTabloSatiri(hucreler: [AppLocale.t("sk.train.p05.stopAtrOrt", value: "AVG STOP ATR"),
                                          Self.dolu(e) { SKSayi.carpan($0.n("stop") ?? .nan, dil: KB.dil, hane: 1...1) },
                                          Self.dolu(l) { SKSayi.carpan($0.n("stop") ?? .nan, dil: KB.dil, hane: 1...1) }])
        }
        .padding(.top, normalizeHeight(4))
    }

    /// Pilot: grup boşsa «—».
    private static func dolu(_ g: [String: SKHamJSON], _ f: ([String: SKHamJSON]) -> String) -> String {
        (g.n("n") ?? 0) > 0 ? f(g) : "—"
    }

    /// Pilot `f2(g.R)+'R'`.
    private static func r(_ g: [String: SKHamJSON]) -> String {
        g.n("R").map { SKSayi.sayi($0, hane: 2, dil: KB.dil) + "R" } ?? "—"
    }
}

// MARK: - P02

private struct SKP02Karnesi: View {
    let k: [String: SKHamJSON]
    let toplam: Int?

    var body: some View {
        let durum = k["durum"]?.metinDegeri
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(6)) {
                SKKarneBasligi(metin: AppLocale.t("sk.train.etiket.sefer", value: "CAMPAIGN"))
                Spacer(minLength: 0)
                // Pilot k5 (:762): iflas rozeti zarar «Campaign over».
                if durum == SKTrainSeferDurumu.iflas.rawValue {
                    SKRozet(metin: AppLocale.t("sk.train.p02.seferBitti", value: "Campaign over"), renk: .rdlZarar)
                }
            }
            if let e = SKP02Sunum.egri(k, toplam: toplam, dil: KB.dil) {
                SKP02BakiyeEgrisi(egri: e, yukseklik: durum == SKTrainSeferDurumu.acik.rawValue ? 96 : 140)
            }
            // Pilot k5 (:752): biten sefer yokken bekleyen `.karakter` satırı — cümle seferin sonunda gelir.
            if durum == SKTrainSeferDurumu.acik.rawValue {
                SKKarakterSatiri(metin: AppLocale.t("sk.train.p02.cumleBekliyor",
                                                    value: "The sentence comes when your campaign ends, from your own trades."))
            }
        }
    }
}

// MARK: - P03

private struct SKP03Karnesi: View {
    let k: [String: SKHamJSON]
    let seferAcik: Bool

    /// Server `CAGRI_SECIM_ANAHTARLARI` sırası; ad pilot P03-T014:622 `CH`.
    private struct Secim: Identifiable { let id: String; let ad: () -> String }
    private static let secimler: [Secim] = [
        Secim(id: "GIR") { AppLocale.t("sk.train.p03.gir", value: "ENTER NOW") },
        Secim(id: "BEKLE") { AppLocale.t("sk.train.p03.bekle", value: "WAIT") },
        Secim(id: "GEC") { AppLocale.t("sk.train.p03.gec", value: "PASS") },
        Secim(id: "YOK") { AppLocale.t("sk.train.p03.secilmedi", value: "NO CHOICE") },
    ]

    var body: some View {
        let s = k.nesne("secimler") ?? [:]
        let islem = Self.secimler.contains { (s[$0.id]?.nesneDegeri?.n("islem") ?? 0) > 0 }
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            // Brif 549 · 3.10 (pilot P03-T014 kare 5 `.uc`): tur sonu üçlüsü — sunucunun `kirilim` · `tuttu` · `geriDondu`u.
            SKP03Uclusu(uclu: SKP03Sunum.uclu(kirilim: k.n("kirilim"), tuttu: k.n("tuttu"), geriDondu: k.n("geriDondu"),
                                               seferAcik: seferAcik, cumleVar: !(k["cumle"]?.dizi.isEmpty ?? true), dil: KB.dil))
                .padding(.bottom, normalizeHeight(4))
            SKKarneBasligi(metin: AppLocale.t("sk.train.p03.defter", value: "Your breakout ledger"))
            SKKarneTabloSatiri(hucreler: [AppLocale.t("sk.train.p03.tablo.secim", value: "CHOICE"), "N",
                                          AppLocale.t("sk.train.p03.tablo.tuttu", value: "HELD"),
                                          AppLocale.t("sk.train.p03.tablo.geriDondu", value: "BACK"),
                                          AppLocale.t("sk.train.p03.tablo.net", value: "NET P&L")], baslik: true)
            ForEach(Self.secimler) { c in
                satir(c.ad(), s[c.id]?.nesneDegeri ?? [:])
            }
            SKKotasyonSatiri(etiket: SKUcretSatiri.etiket(), deger: KB.ucretDegeri(islem ? k.n("ucretP1x") : nil),
                             degerRengi: KB.ucretRengi(islem ? k.n("ucretP1x") : nil))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p03.brutNet", value: "GROSS → NET"),
                             deger: islem ? KB.pnl(k.n("brutP1x")) + " → " + KB.pnl(k.n("netP1x")) : "—",
                             degerRengi: islem ? KB.renk(k.n("netP1x")) : .rdlSoluk)
            almadiklarin
        }
    }

    private func satir(_ ad: String, _ r: [String: SKHamJSON]) -> some View {
        let var_ = (r.n("n") ?? 0) > 0
        let net = r.n("netP1x")
        return SKKarneTabloSatiri(hucreler: [ad, var_ ? KB.sayi(r.n("n")) : "—", var_ ? KB.sayi(r.n("tuttu")) : "—",
                                             var_ ? KB.sayi(r.n("geriDondu")) : "—", KB.pnl(net)],
                                  renkler: [.rdlMetin, .rdlMetin, SKTrainRolSunum.bolgeSonucRengi(tuttu: true),
                                            SKTrainRolSunum.bolgeSonucRengi(tuttu: false), KB.renk(net)])
    }

    /// Pilot P03-T014:187–192 kart başlığı (`p03.almadiginDefter`; büyük harf `p03.almadigin` etiket rolüdür, Onay 160 kararı).
    private var almadiklarin: some View {
        let e = k.nesne("bekleEngel") ?? [:]
        let b = k.nesne("birakilan") ?? [:]
        let v = k.nesne("void") ?? [:]
        let en = e.n("n") ?? 0
        let bn = b.n("n") ?? 0
        let vn = v.n("n") ?? 0
        let vu = v.n("ucretP1x") ?? 0
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            SKKarneBasligi(metin: AppLocale.t("sk.train.p03.almadiginDefter", value: "Choices you did not take"))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p03.bekleEngel", value: "WAIT CHECK BLOCKED"),
                             deger: en > 0 ? KB.sayi(en) : "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p03.bekleEngelGeri", value: "…OF THOSE, FELL BACK"),
                             deger: en > 0 ? KB.sayi(e.n("geriDondu")) + "/" + KB.sayi(en) : "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p03.gecenGirseydin", value: "PASSED, IF ENTERED · NET"),
                             deger: bn > 0 ? KB.pnl(b.n("karsiOlguNetP1x")) + " (" + KB.sayi(bn) + ")" : "—",
                             degerRengi: bn > 0 ? KB.renk(b.n("karsiOlguNetP1x")) : .rdlSoluk)
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.durum.void", value: "VOID · NO DATA"),
                             deger: vn > 0 ? "\(KB.sayi(vn))\(vu > 0 ? " · " + KB.ucret(vu) : "")" : "—",
                             degerRengi: .rdlSoluk)
        }
        .padding(.top, normalizeHeight(4))
    }
}

// MARK: - Tablo satırı

/// Pilot `.dft`/`.kars` ızgarası: ilk hücre solda esnek, kalanlar sağa dayalı eşit sütun.
private struct SKKarneTabloSatiri: View {
    let hucreler: [String]
    var baslik = false
    var renkler: [Color] = []

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            ForEach(Array(hucreler.enumerated()), id: \.offset) { i, h in
                Text(verbatim: h)
                    .rdlYazi(baslik || i == 0 ? .etiket : .satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(baslik || i == 0 ? Color.rdlSoluk : (i < renkler.count ? renkler[i] : Color.rdlMetin))
                    .skTekSatir()
                    .frame(maxWidth: i == 0 ? .infinity : normalizeWidth(hucreler.count > 3 ? 52 : 84),
                           alignment: i == 0 ? .leading : .trailing)
            }
        }
    }
}
