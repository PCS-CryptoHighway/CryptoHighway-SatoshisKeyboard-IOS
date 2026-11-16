//
//  SKP14Kosu.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P14 «Valuation pace» kare 3 — canlı sefer (I-P14b)
//
//  Pilot `P14-Y032-degerleme-hizi.html` kare 3 (:112-140, `seferCiz` :568-606, `adimSatir` :612-619) sırasıyla:
//    · başlık `BTC · $5,000 · 14 × 1D` + STEP k / n rozeti (`veri`)
//    · sayaç kartı: NEXT STEP IN / CAMPAIGN ENDS IN / STEP DUE / END DUE / CAMPAIGN COMPLETE + LIVE fiyat; altında son adımın
//      uzun satırı ya da adım beklerken OFFLINE satırı
//    · VALUATION GAUGE (kısa başlık; kare 2'nin şeridi, bölge etiketsiz) · iki plan tablosu (FLAT · PACED, PICK rozeti)
//    · PACED VS FLAT · NET · SINCE START grafiği (iki ortalama + hızlı dolumlar) · FILL LOG (yeniden eskiye)
//    · `Ends …` + LEAVE CAMPAIGN (iki basış, P06 yolu) · bekleyen cümle satırı
//  HESAP YOK (T1): her sayı sunucunun `gorunurDurum`undan (`SKTrainP14GorunurDurumu`); istemci yalnız biçimler ve sayacın
//  evresini sunucunun anlarından seçer. Sözler Server S-P14-2d (`train:p14.*`, Onay 233 mühürlü 10d19142; defter kaynak
//  etiketi `defter.kayit` ve sayacı `defter.sayac` 73329955 ekinden).
//

import SwiftUI

// P14-KOSU-SAF:BAS
// ⚠ Bu blok YALNIZ Swift standart kütüphanesini kullanır (`sk_p14_gosterge_guard` keser ve swiftc ile koşar).
enum SKP14KosuSaf {
    /// Sayacın evresi (pilot :585-588). Değerler sunucunun anlarından; «şimdi» sunucu saatinde (çağıran verir).
    enum Sayac: Equatable {
        /// Sıradaki adıma kalan (ms).
        case siradaki(Double)
        /// Bütün adımlar alındı; plan bitişine kalan (ms).
        case bitis(Double)
        /// Adım anı geçti, sunucu henüz işlemedi.
        case adimAni
        /// Bitiş anı geçti, sunucu turu henüz kapatmadı.
        case bitisAni
        /// Sunucu turu kapattı (`turBitisMs` dolu).
        case tamam
    }

    static func sayac(siradakiAdimMs: Int?, planBitisMs: Int, turBitisMs: Int?, simdiMs: Double) -> Sayac {
        if turBitisMs != nil { return .tamam }
        if let s = siradakiAdimMs {
            let kalan = Double(s) - simdiMs
            return kalan > 0 ? .siradaki(kalan) : .adimAni
        }
        let kalan = Double(planBitisMs) - simdiMs
        return kalan > 0 ? .bitis(kalan) : .bitisAni
    }

    /// OFFLINE adım satırı (pilot :590-596; X35, KARAR 61): sunucu saati sunucunun `cevrimdisiSatirMs` anına geldi VE canlı
    /// fiyat yok. An sunucunundur (bekleyen olay + 60 sn); istemci yalnız karşılaştırır. Tur bittiyse an `nil` → satır yok.
    static func cevrimdisiSatiri(cevrimdisiSatirMs: Int?, simdiMs: Double, canliVar: Bool) -> Bool {
        guard let an = cevrimdisiSatirMs, !canliVar else { return false }
        return simdiMs >= Double(an)
    }
}
// P14-KOSU-SAF:SON

/// Kare 3 sunumu — biçim ve söz; değer sunucudan.
enum SKP14KosuSunum {
    /// Sayaç başlığı + değeri. Adım beklerken değer canlıya göre (pilot :586): canlı → WAITING FOR PRICE, değil → OFFLINE · WAITING.
    static func sayacMetni(_ s: SKP14KosuSaf.Sayac, canliVar: Bool) -> (etiket: String, deger: String) {
        let bekle = canliVar ? AppLocale.t("sk.train.ikiplan.fiyatBekleniyor", value: "WAITING FOR PRICE")
                             : AppLocale.t("sk.train.p14.kosu.cevrimdisiBekliyor", value: "OFFLINE · WAITING")
        switch s {
        // X347: sayaç kadansın çözünürlüğünde, tek kapıdan (`SKM3Bicim.geriSayim`): uzakken «23 sa 59 dk», son 5 dakikada
        // saniye. 5 dk – 1 sa bandında «59:50» onar onar atlıyordu (takvim 10 sn).
        case .siradaki(let ms): return (AppLocale.t("sk.train.p14.kosu.siradaki", value: "NEXT STEP IN"), SKM3Bicim.geriSayim(ms / 1_000))
        case .bitis(let ms): return (AppLocale.t("sk.train.ikiplan.bitiseKalan", value: "CAMPAIGN ENDS IN"), SKM3Bicim.geriSayim(ms / 1_000))
        case .adimAni: return (AppLocale.t("sk.train.p14.kosu.adimAni", value: "STEP DUE"), bekle)
        case .bitisAni: return (AppLocale.t("sk.train.p14.kosu.bitisAni", value: "END DUE"), bekle)
        case .tamam: return (AppLocale.t("sk.train.p14.kosu.seferTamam", value: "CAMPAIGN COMPLETE"),
                             AppLocale.t("sk.train.p14.kosu.karneOk", value: "SCORECARD →"))
        }
    }

    /// Kare 3 tablosunun satır etiketleri (pilot `planTablo` :621-633).
    static var tabloEtiketleri: SKP14Tablo.Etiketler {
        .init(ortUcret: AppLocale.t("sk.train.ikiplan.ortUcret", value: "AVG + FEE"),
              kalan: AppLocale.t("sk.train.p14.karne.kalanNakit", value: "CASH LEFT"),
              deger: AppLocale.t("sk.train.ikiplan.deger", value: "VALUE"),
              dolum: AppLocale.t("sk.train.p14.karne.dolum", value: "FILLS"),
              ucret: ucretEtiketi(nil),
              net: AppLocale.t("sk.train.ikiplan.net", value: "NET P/L"),
              enKotu: AppLocale.t("sk.train.ikiplan.enKotuKisa", value: "WORST"))
    }

    /// Pilot `feeAd()`: `FEE · 0.1%` (dersin `FEE` sabiti; P06 ile tek etiket). Oran yoksa «—».
    static func ucretEtiketi(_ oran: Double?) -> String {
        String(format: AppLocale.t("sk.train.etiket.ucret", value: "FEE · %@"),
               oran.map { SKSayi.bps($0 * 10_000, dil: AppLocale.paraDili) } ?? "—")
    }

    /// Defter satırının metni (pilot `adimSatir`): VOID → «VOID · no record»; değilse [Step n ·] saat · fiyat · gösterge
    /// [· not | · pay] [· record]. Kayıt etiketi sunucunun `kayit` bayrağından (X35; karnenin `kayittanAdim`ı ile aynı kural).
    static func satirMetni(_ s: SKTrainP14GorunurDurumu.AdimSatiri, uzun: Bool, dil: SKParaDili) -> String {
        let not = SKP14Not(ham: s.not)
        if not == .void { return notEtiketi(.void) }
        var parca: [String] = []
        if uzun {
            parca.append(String(format: AppLocale.t("sk.train.p14.defter.adim", value: "Step %@"),
                                SKSayi.sayi(Double(s.k + 1), hane: 0, dil: dil)))
        }
        parca.append(saat(s.zamanMs ?? s.planMs))
        parca.append(s.fiyat.map { SKSanalDolar.fiyat($0, dil: dil) } ?? "—")
        parca.append(s.puan.map {
            String(format: AppLocale.t("sk.train.p14.defter.gosterge", value: "gauge %@"), SKSayi.yuzdeIsaretsiz($0, dil: dil, hane: 0))
        } ?? AppLocale.t("sk.train.p14.defter.gostergeYok", value: "gauge —"))
        if let not {
            parca.append(notEtiketi(not))
        } else if s.pay > 0 {
            parca.append(SKP14Defter.payHucresi(pay: s.pay, not: nil, notEtiketi: notEtiketi, dil: dil))
        }
        if s.kayit { parca.append(AppLocale.t("sk.train.p14.defter.kayit", value: "record")) }
        return parca.joined(separator: " · ")
    }

    /// Not sözü (« · » ayracı çağıranda; pilot :617).
    static func notEtiketi(_ n: SKP14Not) -> String {
        switch n {
        case .alimYok: return AppLocale.t("sk.train.p14.defter.not.nobuy", value: "paced: no buy")
        case .nakitTukendi: return AppLocale.t("sk.train.p14.defter.not.dry", value: "paced: cash gone")
        case .gostergeYok: return AppLocale.t("sk.train.p14.defter.not.nogauge", value: "paced: no gauge")
        case .void: return AppLocale.t("sk.train.p14.defter.void", value: "VOID · no record")
        }
    }

    /// Adımda planın harcadığı (cent, ücret hariç) → `$`; 0 → «—» (pilot `s.a?usd(s.a):'—'`).
    static func harcama(_ p1x: Int, dil: SKParaDili) -> String {
        p1x > 0 ? SKSanalDolar.metin(SKTrainPara.dolar(p1x), dil: dil) : "—"
    }

    /// Sunucunun anı (ms) → cihaz saatiyle `HH:mm` (pilot `hhmm`).
    static func saat(_ ms: Int) -> String {
        saatBicimi.string(from: Date(timeIntervalSince1970: TimeInterval(ms) / 1_000))
    }

    private static let saatBicimi: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "HH:mm"
        return f
    }()

    /// Sunucunun anı (ms) → cihaz saatiyle gün + saat (P06 / kare 2 `an` biçimi).
    static func an(_ ms: Int, dil: SKParaDili) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: dil == .tr ? "tr_TR" : "en_US")
        f.setLocalizedDateFormatFromTemplate("EEEdMMMHHmm")
        return f.string(from: Date(timeIntervalSince1970: TimeInterval(ms) / 1_000))
    }
}

/// Kare 3'ün çizimi (durumsuz): değerler çağırandan. Ürün `SKKalipZamanaYaymaP14`ten, 375 pt ölçümü (`SKP14GenislikOlcumu`,
/// DEBUG) Server'ın gerçek motorundan çıkan görünür durumla aynı yüzeyi çizer. `simdiMs` verilirse sayaç donuk (ölçüm karesi).
struct SKP14KosuYuzeyi: View {
    let g: SKTrainP14GorunurDurumu
    let alimBolgesi: Double
    let ucretOrani: Double?
    /// İstemci son okumayı alamadı (`baglam.okumaHatasi`) → canlı hücreler «—» (P06 d1 D2).
    var okumaHatasi = false
    var mesgul = false
    var birakOnay = false
    var kararHatasi: SKTrainHatasi? = nil
    var simdiMs: Double? = nil
    var birak: () -> Void = {}

    var body: some View {
        let dil = AppLocale.paraDili
        let sembol = SKTerminalBeslemeSaati.temizle(g.plan.sembol)
        let canliVar = g.canli != nil && !okumaHatasi
        let etiket = SKP14KosuSunum.tabloEtiketleri
        let e = SKP14Tablo.Etiketler(ortUcret: etiket.ortUcret, kalan: etiket.kalan, deger: etiket.deger, dolum: etiket.dolum,
                                     ucret: SKP14KosuSunum.ucretEtiketi(ucretOrani), net: etiket.net, enKotu: etiket.enKotu)
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            HStack {
                Text(verbatim: [sembol, SKSanalDolar.metin(Double(g.plan.tutar), dil: dil),
                                [String(g.plan.adim), SKTrainZaman.aralik(g.plan.aralik)].joined(separator: " × ")].joined(separator: " · "))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                SKRozet(metin: String(format: AppLocale.t("sk.train.p14.kosu.adimNN", value: "STEP %1$@ / %2$@"),
                                      String(g.adim), String(g.toplamAdim)), renk: .rdlVeri)
            }
            sayacKarti(sembol: sembol, canliVar: canliVar, dil: dil)
            SKP14GostergeSeridi(baslik: AppLocale.t("sk.train.p14.gosterge.kisa", value: "VALUATION GAUGE"),
                                gosterge: g.gosterge, alimBolgesi: alimBolgesi, baslangic: g.plan.baslangic, etiketler: false)
            SKIkiPlanTablosu(satirlar: SKP14Tablo.satirlar(duz: SKP14PlanDegeri(g.planlar.flat), hizli: SKP14PlanDegeri(g.planlar.paced),
                                                           sembol: g.plan.sembol, canliVar: canliVar, etiket: e, dil: dil),
                             secimSutunu: SKP14Plan(rawValue: g.plan.secim).flatMap { SKP14Plan.allCases.firstIndex(of: $0) },
                             secimRozeti: AppLocale.t("sk.train.p14.secimRozet", value: "PICK"),
                             basliktanSonraCizgi: true,
                             basliklar: SKP14Plan.tabloBasliklari)
                .frame(maxWidth: .infinity)
                .modifier(SKP14Kart())
            // Pilot :130-132: fark kendi kartında.
            HStack {
                Text(verbatim: AppLocale.t("sk.train.p14.kosu.fark", value: "PACED VS FLAT · NET"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: canliVar ? g.fark.map { SKSanalDolar.pnl($0, dil: dil) } ?? "—" : "—")
                    .rdlYazi(.buyukDeger).monospacedDigit()
                    .foregroundStyle(canliVar ? g.fark.map { skParaYonRengi($0) } ?? Color.rdlSoluk : Color.rdlSoluk)
                    .skTekSatir()
            }
            .modifier(SKP14Kart())
            grafik(sembol: sembol)
            defter(dil: dil)
            if let h = kararHatasi {
                SKYuzeyDurumu(metin: h.metin, renk: .rdlZarar)
            }
            HStack {
                Text(verbatim: [String(format: AppLocale.t("sk.train.ikiplan.biter", value: "Ends %@"),
                                       SKP14KosuSunum.an(g.planBitisMs, dil: dil)),
                                SKP14Plan.baslangicAdi(g.plan.baslangic)].joined(separator: " · "))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                SKPiyasaIkincilTus(metin: birakOnay ? AppLocale.t("sk.train.ikiplan.tekrarBas", value: "TAP AGAIN")
                                                    : AppLocale.t("sk.train.ikiplan.birak", value: "LEAVE CAMPAIGN"),
                                   renk: .rdlZarar, yukleniyor: mesgul, bas: birak)
                    .fixedSize()
            }
            SKKarakterSatiri(metin: AppLocale.t("sk.train.ikiplan.bekleyenCumle",
                                                value: "The sentence comes when your campaign ends, from both plans' real fills."))
        }
    }

    // MARK: - Sayaç kartı (pilot :117-123)

    @ViewBuilder
    private func sayacKarti(sembol: String, canliVar: Bool, dil: SKParaDili) -> some View {
        let hedef = g.siradakiAdimMs ?? g.planBitisMs
        Group {
            if let simdiMs {
                sayacIcerigi(SKP14KosuSaf.sayac(siradakiAdimMs: g.siradakiAdimMs, planBitisMs: g.planBitisMs, turBitisMs: g.turBitisMs,
                                                simdiMs: simdiMs), sembol: sembol, canliVar: canliVar, dil: dil)
            } else {
                SKSayacTakvimi(CountdownSchedule(deadline: Date(timeIntervalSince1970: TimeInterval(hedef) / 1_000))) { an in
                    // P06 d1 D1: «şimdi» SUNUCU saatinde.
                    let simdi = SKTrainZaman.simdi(an.date).timeIntervalSince1970 * 1_000
                    sayacIcerigi(SKP14KosuSaf.sayac(siradakiAdimMs: g.siradakiAdimMs, planBitisMs: g.planBitisMs,
                                                    turBitisMs: g.turBitisMs, simdiMs: simdi),
                                 sembol: sembol, canliVar: canliVar, dil: dil)
                }
            }
        }
        .modifier(SKP14Kart())
    }

    private func sayacIcerigi(_ s: SKP14KosuSaf.Sayac, sembol: String, canliVar: Bool, dil: SKParaDili) -> some View {
        let m = SKP14KosuSunum.sayacMetni(s, canliVar: canliVar)
        let kalanSn: Double = {
            switch s {
            case .siradaki(let ms), .bitis(let ms): return ms / 1_000
            default: return 0
            }
        }()
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    Text(verbatim: m.etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Text(verbatim: m.deger).rdlYazi(.buyukDeger).monospacedDigit()
                        .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: kalanSn)).skTekSatir()
                        // X347: sayarken VoiceOver kısaltmayı değil süreyi okur; öteki evrelerde görünen söz.
                        .accessibilityLabel(kalanSn > 0 ? SKM3Bicim.geriSayimSesli(kalanSn) : m.deger)
                }
                Spacer(minLength: normalizeWidth(8))
                VStack(alignment: .trailing, spacing: normalizeHeight(4)) {
                    Text(verbatim: String(format: AppLocale.t("sk.train.ikiplan.canli", value: "LIVE %@"), sembol))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Text(verbatim: canliVar ? g.canli.map { SKSanalDolar.fiyat($0.fiyat, dil: dil) } ?? "—" : "—")
                        .rdlYazi(.buyukDeger).monospacedDigit()
                        .foregroundStyle(canliVar ? Color.rdlVeri : Color.rdlSoluk).skTekSatir()
                }
            }
            // Pilot :590-596 `run-dolum`: sunucunun `cevrimdisiSatirMs` anı geldiyse ve bağlantı yoksa OFFLINE satırı; değilse
            // son adımın uzun satırı. Pilotun «Try n of 10» kayıt sayacı ürüne girmez (§2.1, KUYRUK S3-b).
            dolumSatiri(canliVar: canliVar, dil: dil)
        }
    }

    /// X35: OFFLINE satırının anı sayacın hedefinden 60 sn sonradır → kendi takvimi (sayaç takvimi hedeften sonra seyrekleşir).
    @ViewBuilder
    private func dolumSatiri(canliVar: Bool, dil: SKParaDili) -> some View {
        if let simdiMs {
            dolumSatirMetni(simdiMs: simdiMs, canliVar: canliVar, dil: dil)
        } else if let an = g.cevrimdisiSatirMs {
            SKSayacTakvimi(CountdownSchedule(deadline: Date(timeIntervalSince1970: TimeInterval(an) / 1_000))) { t in
                // P06 d1 D1: «şimdi» SUNUCU saatinde.
                dolumSatirMetni(simdiMs: SKTrainZaman.simdi(t.date).timeIntervalSince1970 * 1_000, canliVar: canliVar, dil: dil)
            }
        } else {
            dolumSatirMetni(simdiMs: 0, canliVar: canliVar, dil: dil)
        }
    }

    private func dolumSatirMetni(simdiMs: Double, canliVar: Bool, dil: SKParaDili) -> some View {
        Text(verbatim: SKP14KosuSaf.cevrimdisiSatiri(cevrimdisiSatirMs: g.cevrimdisiSatirMs, simdiMs: simdiMs, canliVar: canliVar)
             ? AppLocale.t("sk.train.p14.kosu.cevrimdisiAdim", value: "Offline: the step waits. Offline time does not count.")
             : g.adimlar.last.map { SKP14KosuSunum.satirMetni($0, uzun: true, dil: dil) } ?? "—")
            .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
    }

    // MARK: - SINCE START (pilot :133-136)

    private func grafik(sembol: String) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: AppLocale.t("sk.train.ikiplan.bastanBeri", value: "SINCE START"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                ForEach(SKP14Plan.allCases, id: \.self) { p in
                    HStack(spacing: normalizeWidth(4)) {
                        Circle().fill(p.renk).frame(width: normalize(6), height: normalize(6))
                        Text(verbatim: p.ad).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    }
                }
            }
            SKIkiPlanKosuGrafigi(sembol: sembol, aralik: g.grafik.aralik,
                                 simdiOrtalama: g.planlar.flat.ort, parcaliOrtalama: g.planlar.paced.ort,
                                 parcalar: g.adimlar.filter { $0.bP1x > 0 }.compactMap { a in
                                     a.fiyat.map { SKTrainNoktasi(id: "p14.hizli.\(a.k)", zamanSn: TimeInterval(a.zamanMs ?? a.planMs) / 1_000,
                                                                  fiyat: $0, renkHex: SKTemaHex.veri) }
                                 },
                                 baslangicMs: g.grafik.baslangicMs,
                                 simdiBaslik: SKP14Plan.flat.ad, parcaliBaslik: SKP14Plan.paced.ad)
        }
    }

    // MARK: - FILL LOG (pilot :137, :602)

    private func defter(dil: SKParaDili) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack {
                Text(verbatim: AppLocale.t("sk.train.p14.defter.baslik", value: "FILL LOG"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: normalizeWidth(8))
                // Pilot :603 `run-defter-say`: satır sayısı · VOID satır sayısı — sunucunun `defterSayaci` (X35, KARAR 61).
                // Server çoğulu (`i18n.cogul` p1): «1 STEP · …» / «n STEPS · …» — sayı adım sayısı.
                Text(verbatim: AppLocale.plural("sk.train.p14.defter.sayac", SKSayi.sayi(Double(g.defterSayaci.adim), hane: 0, dil: dil),
                                                SKSayi.sayi(Double(g.defterSayaci.void), hane: 0, dil: dil),
                                                g.defterSayaci.adim))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
            Grid(alignment: .leading, horizontalSpacing: normalizeWidth(8), verticalSpacing: normalizeHeight(4)) {
                ForEach(g.adimlar.reversed(), id: \.k) { a in
                    let soluk = a.not != nil
                    GridRow {
                        Text(verbatim: SKSayi.sayi(Double(a.k + 1), hane: 0, dil: dil))
                            .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                        // Pilot `.defter .sat span:nth-child(2)` sarar (taşma düzeltmesi 10-26): en çok 2 satır, küçültme yok.
                        Text(verbatim: SKP14KosuSunum.satirMetni(a, uzun: false, dil: dil))
                            .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(soluk ? Color.rdlSoluk : Color.rdlMetin)
                            .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(verbatim: SKP14KosuSunum.harcama(a.aP1x, dil: dil))
                            .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(SKP14Plan.flat.renk)
                            .fixedSize().gridColumnAlignment(.trailing)
                        Text(verbatim: SKP14KosuSunum.harcama(a.bP1x, dil: dil))
                            .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(SKP14Plan.paced.renk)
                            .fixedSize().gridColumnAlignment(.trailing)
                    }
                }
            }
        }
        .modifier(SKP14Kart())
    }
}

/// Pilot `.kart.yogun` (kare 3 kartları): kart zemini, köşe ve iç boşluk — tek yerden.
struct SKP14Kart: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(normalize(12))
            .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
    }
}
