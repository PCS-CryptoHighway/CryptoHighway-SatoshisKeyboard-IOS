//
//  SKKalipZamanaYayma.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `zamana-yayma` (P06)
//
//  P06-PLAN §3 I-P06a (Dalga 1) · pilot `P06-Y012-zamana-yayma.html` kare 2 (plan kurulumu).
//  Segmentler yalnız sunucunun ders sabitlerinden (`SEMBOLLER` · `TUTARLAR` · `PARCALAR` · `ARALIKLAR`;
//  varsayılan `CFG_*`); liste koda gömülmez. Seçim (`secim`) zorunlu: seçilmeden START kilitli. Besleme
//  canlı değilse START kilitli + sebep satırı (KARAR 97). Özet satırlarının değerleri ve coin altındaki canlı
//  fiyat sunucunun önizleme ucundan (`GET /sefer/:id/onizleme`, S-P06; KARAR 61 · `sk_train_guard` T1 — istemci
//  tutar/ücret/takvim hesaplamaz, yalnız biçimler); önizleme yoksa ya da seçimle eşleşmiyorsa «—». Önizleme
//  `canli[sembol] == nil` derse OFFLINE (START kilitli). START → `POST /sefer/:id/tur` gövdesi `ZamanaYaymaKarariSemasi` (sembol · tutar ·
//  parca · aralik · secim). Kare 3 (canlı sefer) `gorunurDurum`a bağlanınca Dalga 2'de.
//

import SwiftUI

struct SKKalipZamanaYayma: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .zamanaYayma
    let baglam: SKKalipBaglami

    @State private var sembol: String?
    @State private var tutar: Int?
    @State private var parca: Int?
    @State private var aralik: String?
    @State private var secim: SKIkiPlan?
    @State private var mesgul = false
    @State private var kararHatasi: SKTrainHatasi?
    @State private var onizleme: SKTrainZamanaYaymaOnizlemeDTO?
    /// d1 Z3 (P01 `SKKalipTpSlTur` emsali): önizleme yalnız ekranda + öndeyken sorulur.
    @State private var gorunur = false
    @State private var onde = UIApplication.shared.applicationState == .active
    /// d1 Z2: segment dokunuşları peş peşe gelirse tek istek (son seçim).
    static let onizlemeErtelemesi: Duration = .milliseconds(400)
    /// LEAVE CAMPAIGN çift dokunuş: ilk dokunuş «TAP AGAIN», `birakOnaySuresi` içinde ikincisi bırakır.
    @State private var birakOnay = false
    static let birakOnaySuresi: TimeInterval = 3

    /// Önizleme ritmi: seçim değişince hemen, sonra 15 sn'de bir (Server önizleme sınırının altında).
    static let onizlemeAraligi: TimeInterval = 15

    private struct OnizlemeAnahtari: Equatable {
        let sefer: String
        let plan: SKTrainZamanaYaymaOnizlemeDTO.Plan
        let etkin: Bool
    }

    var body: some View {
        // P14-PLAN §3 ders 9 (KARAR 149): kip YALNIZ sabitlerden — P14 kendi dosyasında, P06 dalı aşağıda aynen.
        if let p14 = SKP14Kurulumu(baglam.ders.sabitler) {
            SKKalipZamanaYaymaP14(baglam: baglam, kurulum: p14)
        } else if let k = SKYaymaKurulumu(baglam.ders.sabitler) {
            if let t = baglam.tur, t.durum == .acik || t.durum == .bekliyor,
               let g = SKTrainZamanaYaymaGorunurDurumu(t.gorunurDurum) {
                canliSefer(g, tur: t)
            } else {
                kurulum(k)
            }
        } else {
            SKKalipIskeleti()
        }
    }

    // MARK: - Kare 3 · canlı sefer (S-P06 `gorunurDurum`; tablo · fark · sayaç · PARÇA n/N yalnız sunucudan)

    private func canliSefer(_ g: SKTrainZamanaYaymaGorunurDurumu, tur: SKTrainTurDTO) -> some View {
        let dil = AppLocale.paraDili
        let sembol = SKTerminalBeslemeSaati.temizle(g.plan.sembol)
        let sayac = SKIkiPlanSunum.sayac(g)
        // d1 D2 (KARAR 97 · P05 `cevrimdisi(canliVar:)` + P04 `okumaHatasi` emsali): sunucu canlı fiyat vermediyse ya da
        // istemci son okumayı alamadıysa canlı hücreler «—» soluk; dolumdan gelen sayılar kalır.
        let canliVar = g.canli != nil && baglam.okumaHatasi == nil
        let ucretEtiketi = String(format: AppLocale.t("sk.train.etiket.ucret", value: "FEE · %@"),
                                  baglam.ders.sabitler["FEE"]?.deger.sayi.map { SKSayi.bps($0 * 10_000, dil: dil) } ?? "—")
        return VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            HStack {
                Text(verbatim: [sembol, SKSanalDolar.metin(Double(g.plan.tutar), dil: dil),
                                [String(g.plan.parca), SKTrainZaman.aralik(g.plan.aralik)].joined(separator: " × ")].joined(separator: " · "))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                SKRozet(metin: String(format: AppLocale.t("sk.train.ikiplan.parcaNN", value: "SLICE %1$@ / %2$@"),
                                      String(g.parca), String(g.toplamParca)), renk: .rdlVeri)
            }
            HStack(alignment: .top) {
                TimelineView(CountdownSchedule(deadline: Date(timeIntervalSince1970: sayac.hedefMs / 1_000))) { an in
                    // d1 D1: «şimdi» SUNUCU saatinde (P01/P03–P05 emsali; `CountdownSchedule` farkı çağıran uygular).
                    let kalanMs = sayac.hedefMs - SKTrainZaman.simdi(an.date).timeIntervalSince1970 * 1_000
                    VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                        Text(verbatim: sayac.etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                        // d3: sayaç 0'a varınca — sıradaki parça bekleniyorsa (`siradakiParcaMs` dolu, worker henüz almadı)
                        // pilot :495 «WAITING FOR PRICE»; sefer bitişine sayarken (parça kalmadı) sunucu turu kapatana dek
                        // (`turBitisMs == nil`) «ENDING…» (sayaç başlığı CAMPAIGN ENDS IN ile tek söz). 00:00'da donmaz.
                        Text(verbatim: kalanMs > 0 ? SKM3Bicim.geriSayim(kalanMs / 1_000)
                             : g.siradakiParcaMs != nil ? AppLocale.t("sk.train.ikiplan.fiyatBekleniyor", value: "WAITING FOR PRICE")
                             : g.turBitisMs == nil ? AppLocale.t("sk.train.ikiplan.kapaniyor", value: "ENDING…")
                             : SKM3Bicim.geriSayim(kalanMs / 1_000))
                            .rdlYazi(.buyukDeger).monospacedDigit()
                            .foregroundStyle(SKTrainRolSunum.geriSayimRengi(kalan: kalanMs / 1_000)).skTekSatir()
                            // X347 (plan § 0.3 rol kuralı): sayaç uygulamanın ortak canlı geri sayım biçiminde (`SKM3Bicim.geriSayim`,
                            // kadansın çözünürlüğü); VoiceOver kısaltmayı değil süreyi okur, sayaç bitince görünen sözü.
                            .accessibilityLabel(kalanMs > 0 ? SKM3Bicim.geriSayimSesli(kalanMs / 1_000)
                                                : g.siradakiParcaMs != nil ? AppLocale.t("sk.train.ikiplan.fiyatBekleniyor", value: "WAITING FOR PRICE")
                                                : g.turBitisMs == nil ? AppLocale.t("sk.train.ikiplan.kapaniyor", value: "ENDING…")
                                                : SKM3Bicim.geriSayimSesli(0))
                    }
                }
                .id(sayac.hedefMs)   // X347b: parça geçişinde hedef değişir — takvim yeni hedefle kurulur (eski yineleyici 60 sn adımda kalmaz)
                Spacer(minLength: normalizeWidth(8))
                VStack(alignment: .trailing, spacing: normalizeHeight(4)) {
                    Text(verbatim: String(format: AppLocale.t("sk.train.ikiplan.canli", value: "LIVE %@"), sembol))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Text(verbatim: canliVar ? g.canli.map { SKSanalDolar.fiyat($0.fiyat, dil: dil) } ?? "—" : "—")
                        .rdlYazi(.buyukDeger).monospacedDigit()
                        .foregroundStyle(canliVar ? Color.rdlVeri : Color.rdlSoluk).skTekSatir()
                }
            }
            SKIkiPlanTablosu(satirlar: SKIkiPlanSunum.satirlar(g, canliVar: canliVar, ucretEtiketi: ucretEtiketi, dil: dil),
                             secim: SKIkiPlan(rawValue: g.plan.secim))
            HStack {
                Text(verbatim: AppLocale.t("sk.train.ikiplan.fark", value: "SPREAD VS ALL NOW"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: canliVar ? g.fark.map { SKSanalDolar.pnl($0, dil: dil) } ?? "—" : "—")
                    .rdlYazi(.buyukDeger).monospacedDigit()
                    .foregroundStyle(canliVar ? g.fark.map { skParaYonRengi($0) } ?? Color.rdlSoluk : Color.rdlSoluk)
                    .skTekSatir()
            }
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text(verbatim: AppLocale.t("sk.train.ikiplan.bastanBeri", value: "SINCE START"))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                SKIkiPlanKosuGrafigi(sembol: sembol, aralik: g.grafik.aralik,
                                     simdiOrtalama: g.planlar["now"]?.ort, parcaliOrtalama: g.planlar["spread"]?.ort,
                                     parcalar: (g.dolumlar["spread"] ?? []).enumerated().map { i, d in
                                         SKTrainNoktasi(id: "ikiplan.parca.\(i)", zamanSn: d.zamanMs / 1_000, fiyat: d.fiyat,
                                                        renkHex: SKTemaHex.veri)
                                     },
                                     baslangicMs: Int(g.grafik.baslangicMs))
            }
            // 554 · rol 5: karar cevabı tuşun ÜSTÜNDE (tuşun altına düşen satır sekme çubuğunun arkasında kalıyordu — P08 pencere 09:09).
            if let h = kararHatasi {
                SKYuzeyDurumu(metin: h.metin, renk: .rdlZarar)
            }
            HStack {
                Text(verbatim: String(format: AppLocale.t("sk.train.ikiplan.biter", value: "Ends %@"), Self.an(Int(g.planBitisMs), dil: dil)))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                // d2 bulgu 4 · pilot `.btn.ghost` (`_zemin.css:58`): saydam zemin + ince kenar, içeriğe göre dar; istek
                // sürerken görsel kilit (denetim N3).
                SKPiyasaIkincilTus(metin: birakOnay ? AppLocale.t("sk.train.ikiplan.tekrarBas", value: "TAP AGAIN")
                                                    : AppLocale.t("sk.train.ikiplan.birak", value: "LEAVE CAMPAIGN"),
                                   renk: .rdlZarar, yukleniyor: mesgul) { Task { await birak(tur) } }
                    .fixedSize()
            }
            SKKarakterSatiri(metin: AppLocale.t("sk.train.ikiplan.bekleyenCumle",
                                                value: "The sentence comes when your campaign ends, from both plans' real fills."))
        }
    }

    /// Pilot `run-birak`: ilk dokunuş onay ister; süre içinde ikincisi `POST /tur/:id/karar {eylem:'birak'}` →
    /// sunucu VOID (`BIRAKILDI`); sefer açık kalır, kurulum yeniden çizilir.
    private func birak(_ tur: SKTrainTurDTO) async {
        guard !mesgul else { return }
        guard birakOnay else {
            birakOnay = true
            try? await Task.sleep(for: .seconds(Self.birakOnaySuresi))
            birakOnay = false
            return
        }
        mesgul = true
        birakOnay = false
        kararHatasi = await baglam.kararVer(tur.id, ["eylem": .metin("birak")])
        mesgul = false
    }

    // MARK: - Kare 2 · plan kurulumu

    private var suruyor: Bool {
        guard let t = baglam.tur else { return false }
        return t.durum == .acik || t.durum == .bekliyor
    }

    @ViewBuilder
    private func kurulum(_ k: SKYaymaKurulumu) -> some View {
        let s = sembol ?? k.varsayilanSembol
        let dil = AppLocale.paraDili
        SKTerminalBeslemeOkuyucu(sembol: s) { durum, _, _ in
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                HStack {
                    Text(verbatim: AppLocale.t("sk.train.yayma.kur", value: "SET UP YOUR CAMPAIGN"))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Spacer(minLength: 0)
                    SKRozet(metin: suruyor ? AppLocale.t("sk.train.yayma.suruyor", value: "RUNNING")
                                           : "\(parca ?? k.varsayilanParca) × \(SKTrainZaman.aralik(aralik ?? k.varsayilanAralik))",
                            renk: suruyor ? .rdlVeri : .rdlSoluk)
                }
                alan(AppLocale.t("sk.train.yayma.coin", value: "COIN")) {
                    SKSegmentSecici(ogeler: k.semboller.map { y in
                        .init(deger: y, ad: SKTerminalBeslemeSaati.temizle(y),
                              alt: durum == .canli ? canliFiyat(y, dil: dil) : "—")
                    }, secili: s, acik: !suruyor) { sembol = $0 }
                }
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    Text(verbatim: AppLocale.t("sk.train.yayma.mum24", value: "LAST 24H · 1H CANDLES"))
                        .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    SKTrainGrafigi(sembol: SKTerminalBeslemeSaati.temizle(s), aralik: SKTrainGrafikSunum.aralik(k.kurulumAraligi),
                                   mumSayisi: k.kurulumMumSayisi)
                }
                alan(AppLocale.t("sk.train.yayma.tutar", value: "AMOUNT · VIRTUAL $")) {
                    SKSegmentSecici(ogeler: k.tutarlar.map { .init(deger: $0, ad: SKSanalDolar.metin(Double($0), dil: dil)) },
                                    secili: tutar ?? k.varsayilanTutar, acik: !suruyor) { tutar = $0 }
                }
                HStack(alignment: .top, spacing: normalizeWidth(12)) {
                    alan(AppLocale.t("sk.train.yayma.parca", value: "SLICES")) {
                        SKSegmentSecici(ogeler: k.parcalar.map { .init(deger: $0, ad: "\($0)") },
                                        secili: parca ?? k.varsayilanParca, acik: !suruyor) { parca = $0 }
                    }
                    alan(AppLocale.t("sk.train.yayma.aralik", value: "EVERY")) {
                        SKSegmentSecici(ogeler: k.araliklar.map { .init(deger: $0, ad: SKTrainZaman.aralik($0)) },
                                        secili: aralik ?? k.varsayilanAralik, acik: !suruyor) { aralik = $0 }
                    }
                }
                ozet(k, dil: dil)
                alan(AppLocale.t("sk.train.yayma.secim", value: "YOUR PICK · BOTH STILL GO ON")) {
                    SKSegmentSecici(ogeler: SKIkiPlan.allCases.map { .init(deger: $0, ad: $0.ad) },
                                    secili: secim, acik: !suruyor) { secim = $0 }
                }
                SKPiyasaBirincilTus(metin: AppLocale.t("sk.train.yayma.baslat", value: "START BOTH PLANS"),
                                    acik: kilitSebebi(durum, sembol: s) == nil && !mesgul,
                                    sebep: kilitSebebi(durum, sembol: s),
                                    yukleniyor: mesgul) {
                    Task { await baslat(k) }
                }
                if kilitSebebi(durum, sembol: s) == nil {
                    SKYuzeyDurumu(metin: kararHatasi?.metin
                                  ?? AppLocale.t("sk.train.yayma.bilinmez", value: "Where the price goes next is unknown. Both start now."),
                                  renk: kararHatasi == nil ? .rdlSoluk : .rdlZarar)
                }
            }
            .task(id: OnizlemeAnahtari(sefer: baglam.sefer.id, plan: secilenPlan(k), etkin: onizlemeEtkin)) {
                await onizlemeDongusu(k)
            }
            .onAppear { gorunur = true }
            .onDisappear { gorunur = false }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
                onde = false
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                onde = true
            }
        }
    }

    /// Pilot `kur-ozet`: etiketler burada, değerler sunucunun önizlemesinden (S-P06) — istemci yalnız biçimler.
    /// Önizleme yoksa ya da şimdiki seçimle eşleşmiyorsa «—» (bayat satır yok).
    private func ozet(_ k: SKYaymaKurulumu, dil: SKParaDili) -> some View {
        let o = onizleme.flatMap { $0.plan == secilenPlan(k) ? $0 : nil }
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            SKKotasyonSatiri(etiket: SKIkiPlan.now.ad, deger: o.map {
                String(format: AppLocale.t("sk.train.yayma.ozet.simdi", value: "%@ at START"), SKSanalDolar.metin($0.hepsiSimdiUsd, dil: dil))
            } ?? "—")
            SKKotasyonSatiri(etiket: SKIkiPlan.spread.ad, deger: o.map {
                [String($0.plan.parca), SKSanalDolar.metin($0.parcaUsd, dil: dil)].joined(separator: " × ")
            } ?? "—")
            // d1 D1: eşitlik GÖSTERİLEN metinde (5000 × 7 parça → 4.999999999999999 ≠ 5 ama ikisi de «$5.00»).
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.yayma.ucret", value: "FEE · EACH PLAN"), deger: o.map {
                // d3 Z2: ücret işaretli (kare 3/4 ve pilot `eksi`) — tek biçimleyici `SKIkiPlanKarneSunum.eksi`.
                let simdi = SKIkiPlanKarneSunum.eksi($0.ucret.now, dil), parcali = SKIkiPlanKarneSunum.eksi($0.ucret.spread, dil)
                return simdi == parcali ? simdi : [simdi, parcali].joined(separator: " · ")
            } ?? "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.yayma.takvim", value: "SCHEDULE"), deger: o.map {
                String(format: AppLocale.t("sk.train.yayma.ozet.takvim", value: "now, then every %@"), Self.aralikUzun($0.plan.aralik, dil: dil))
            } ?? "—")
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.yayma.biter", value: "CAMPAIGN ENDS"), deger: o.map {
                "≈ " + Self.an($0.bitisMs, dil: dil)
            } ?? "—")
        }
        .padding(normalize(12))
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
    }

    /// Kilit sırası pilotla aynı: süren sefer → besleme → seçim. `nil` = açık.
    private func kilitSebebi(_ durum: SKBeslemeDurumu, sembol: String) -> String? {
        if suruyor { return AppLocale.t("sk.train.yayma.suruyorSatir", value: "Both plans are running.") }
        // X313 P14 (X302 emsali, plan § 0.3): besleme bağlanma süresi içindeyse (`SKTerminalTazelik.baglanmaMs`,
        // süre dolunca okuyucu `.cevrimdisi` verir) BAĞLANIYOR — OFFLINE yalnız bağlantı gerçekten yokken.
        if durum == .baglaniyor && !onizlemeCevrimdisi(sembol) { return AppLocale.t("sk.rozet.baglaniyor", value: "CONNECTING") }
        // KARAR 169 (#136): akış canlı, sembol sessiz ve önizleme sağlamsa «son işlem»; gerçek kopmada aşağıdaki OFFLINE.
        if durum == .sonIslem, SKTerminalTazelik.kilitSonIslem(durumSonIslem: true, veriTamam: !onizlemeCevrimdisi(sembol)) { return AppLocale.t("sk.train.yayma.sonIslem", value: "LAST TRADE: START waits for a fresh price.") }
        if durum != .canli || onizlemeCevrimdisi(sembol) { return AppLocale.t("sk.train.yayma.cevrimdisi", value: "OFFLINE: no live price, START waits.") }
        if secim == nil { return AppLocale.t("sk.train.yayma.secimYok", value: "Pick the plan you would commit to.") }
        return nil
    }

    private func alan<Icerik: View>(_ etiket: String, @ViewBuilder _ icerik: () -> Icerik) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            icerik()
        }
    }

    private func secilenPlan(_ k: SKYaymaKurulumu) -> SKTrainZamanaYaymaOnizlemeDTO.Plan {
        .init(sembol: sembol ?? k.varsayilanSembol, tutar: tutar ?? k.varsayilanTutar,
              parca: parca ?? k.varsayilanParca, aralik: aralik ?? k.varsayilanAralik)
    }

    /// d1 Z1: önizleme ŞİMDİKİ seçimin sembolü için canlı fiyatı `nil` diyorsa (bayat / yok) OFFLINE.
    private func onizlemeCevrimdisi(_ sembol: String) -> Bool {
        guard let o = onizleme, o.canli.keys.contains(sembol) else { return false }
        return (o.canli[sembol] ?? nil) == nil
    }

    /// d1 Z4 · pilot :442 `ivAd` uzun biçimi (`1 DAY` · TR `1 GÜN`): sayı + birim sunucunun aralık dizesinden;
    /// birim tanınmazsa kısa biçim (`SKTrainZaman.aralik`).
    static func aralikUzun(_ a: String, dil: SKParaDili) -> String {
        guard let birim = a.last, let n = Int(a.dropLast()) else { return SKTrainZaman.aralik(a) }
        let s = SKSayi.sayi(Double(n), hane: 0, dil: dil)
        switch birim {
        case "m": return String(format: AppLocale.t("sk.train.yayma.birim.dk", value: "%@ MIN"), s)
        case "h": return String(format: n == 1 ? AppLocale.t("sk.train.yayma.birim.saat", value: "%@ HOUR")
                                               : AppLocale.t("sk.train.yayma.birim.saatler", value: "%@ HOURS"), s)
        case "d": return String(format: n == 1 ? AppLocale.t("sk.train.yayma.birim.gun", value: "%@ DAY")
                                               : AppLocale.t("sk.train.yayma.birim.gunler", value: "%@ DAYS"), s)
        default: return SKTrainZaman.aralik(a)
        }
    }

    /// Coin alt satırı: sunucunun önizlemedeki canlı fiyatı; yoksa «—».
    private func canliFiyat(_ sembol: String, dil: SKParaDili) -> String {
        guard let c = onizleme?.canli[sembol] ?? nil else { return "—" }
        return SKSanalDolar.fiyat(c.fiyat, dil: dil)
    }

    /// Sunucunun bitiş anı (ms) → cihaz saatiyle gün + saat; yalnız gösterim.
    private static func an(_ ms: Int, dil: SKParaDili) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: dil == .tr ? "tr_TR" : "en_US")
        // d1 Z3 · pilot `tarih()` (:349): kısa hafta günü + gün + ay + saat.
        f.setLocalizedDateFormatFromTemplate("EEEdMMMHHmm")
        return f.string(from: Date(timeIntervalSince1970: TimeInterval(ms) / 1_000))
    }

    /// Seçim değişince hemen, sonra `onizlemeAraligi`nda bir; hata sürdükçe `IstekGeriCekilme` ile seyrelir
    /// (429 tek tik bekler); kalıcı hata (sefer kapalı · modül kapalı · hesap yok · önizleme yok) → biter.
    /// Önizleme sorulabilir mi: sefer açık · süren tur yok · ekranda · önde.
    private var onizlemeEtkin: Bool {
        baglam.sefer.durum == .acik && !suruyor && gorunur && onde
    }

    private func onizlemeDongusu(_ k: SKYaymaKurulumu) async {
        guard onizlemeEtkin, SKTrainServisi.istenebilir else { return }
        try? await Task.sleep(for: Self.onizlemeErtelemesi)
        var deneme = 0
        while !Task.isCancelled, onizlemeEtkin {
            let p = secilenPlan(k)
            do {
                let o = try await SKTrainServisi.ortak.zamanaYaymaOnizleme(seferId: baglam.sefer.id, sembol: p.sembol,
                                                                          tutar: p.tutar, parca: p.parca, aralik: p.aralik)
                if Task.isCancelled { return }
                onizleme = o
                deneme = 0
            } catch {
                if Task.isCancelled { return }
                onizleme = nil
                switch SKTrainHatasi.sinifla(error) {
                case .modulKapali, .hesapGerekli, .bulunamadi, .seferKapali: return
                case .sinirli: deneme = 0
                default: deneme += 1
                }
            }
            let bekle = deneme == 0 ? Self.onizlemeAraligi : max(Self.onizlemeAraligi, IstekGeriCekilme.gecikme(
                deneme: deneme, sinirli: false, rastgele: Double.random(in: 0...1)))
            try? await Task.sleep(for: .seconds(bekle))
        }
    }

    private func baslat(_ k: SKYaymaKurulumu) async {
        guard !mesgul, let secim else { return }
        mesgul = true
        let karar: [String: SKHamJSON] = [
            "sembol": .metin(sembol ?? k.varsayilanSembol),
            "tutar": .sayi(Double(tutar ?? k.varsayilanTutar)),
            "parca": .sayi(Double(parca ?? k.varsayilanParca)),
            "aralik": .metin(aralik ?? k.varsayilanAralik),
            "secim": .metin(secim.rawValue),
        ]
        kararHatasi = await baglam.turAc(karar)
        mesgul = false
    }
}

/// Ders sabitlerinden kurulum seçenekleri (saf; okuma, hesap değil). Biri okunamazsa `nil` — uydurma yok.
struct SKYaymaKurulumu: Equatable {
    let semboller: [String]
    let tutarlar: [Int]
    let parcalar: [Int]
    let araliklar: [String]
    let varsayilanSembol: String
    let varsayilanTutar: Int
    let varsayilanParca: Int
    let varsayilanAralik: String
    let kurulumAraligi: String
    let kurulumMumSayisi: Int

    init?(_ sabitler: [String: SKTrainDersSabitiDTO]) {
        func metin(_ a: String) -> String? {
            if case .metin(let s) = sabitler[a]?.deger ?? .yok { return s }
            return nil
        }
        func liste(_ a: String) -> [String]? {
            metin(a).map { $0.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) } }.flatMap { $0.isEmpty ? nil : $0 }
        }
        func tam(_ a: String) -> Int? { sabitler[a]?.deger.sayi.flatMap { Int(exactly: $0) } }
        guard let s = liste("SEMBOLLER"), let t = liste("TUTARLAR"), let p = liste("PARCALAR"), let a = liste("ARALIKLAR"),
              let vs = metin("CFG_SYM"), let vt = tam("CFG_AMOUNT"), let vp = tam("CFG_N"), let va = metin("CFG_IV"),
              let ki = metin("KUR_MUM_IV"), let kn = tam("KUR_MUM_N") else { return nil }
        let ti = t.compactMap { Int($0) }, pi = p.compactMap { Int($0) }
        guard ti.count == t.count, pi.count == p.count else { return nil }
        semboller = s; tutarlar = ti; parcalar = pi; araliklar = a
        varsayilanSembol = vs; varsayilanTutar = vt; varsayilanParca = vp; varsayilanAralik = va
        kurulumAraligi = ki; kurulumMumSayisi = kn
    }
}
