//
//  TradingChart.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI
import WebKit
import LightweightCharts

private typealias LCLayoutOptions   = LayoutOptions
private typealias LCGridOptions     = GridOptions
private typealias LCGridLineOptions = GridLineOptions
private typealias LCPriceScaleOpts  = PriceScaleOptions
private typealias LCTimeScaleOpts   = TimeScaleOptions
private typealias LCChartOptions    = ChartOptions

private let tzOffset = TimeInterval(TimeZone.current.secondsFromGMT())

struct TradingChart: UIViewRepresentable {
    let candles: [Candle]
    let symbol: String
    let interval: String
    /// K6 · I-K6-3: eksenin dili — uygulamanın seçili dili (`AppLocale.paraDili`),
    /// cihazınki değil (KARAR 52 b). Varsayılan YOK: çağıran açıkça verir.
    /// Fiyat ekseni, son değer, artı imleci ve fiyat çizgisi etiketleri
    /// `SKEksenJS` biçimleyicisinden geçer (aşağıda, K6 notu §3.2).
    let dil: SKParaDili
    /// 2026-05-03 — Coin-specific tint. Pro tab tint'iyle uyumlu:
    /// BTC #F7931A (orange), ETH #627EEA (blue), SOL #9945FF (purple).
    /// Default brand teal — coin atanmamışsa eski renk korunur.
    var tintHex: String = "#33FFEB"
    /// M1-D (SK CryptoTerminal): yatay fiyat çizgileri — ENTRY · LIQ · TP · SL ·
    /// TRAIL (`SKFiyatCizgisi`). Boş = çizgi yok; Classic Pro'nun çağrısı
    /// değişmez. Coordinator kimliğe göre ekler/siler/günceller
    /// (`createPriceLine` / `removePriceLine` / `applyOptions`).
    var fiyatCizgileri: [SKFiyatCizgisi] = []
    /// Grafik motoru (WKWebView içindeki LWC) kurulamadıysa bir kez çağrılır —
    /// çağıran alanı boş bırakmaz, kendi satırını basar (`grafik_yukleme_guard` G3).
    var cizimHatasi: (() -> Void)? = nil
    /// X381 (denetim 2): grafik motoru yüklendi VE seriye ilk dolu veri yazıldı — bir kez çağrılır. Çağıran o ana dek
    /// «yükleniyor» satırını tutar (mumlar hazırken WKWebView ≈ 1 sn boş duruyordu; `grafik_yukleme_guard` G5).
    var ilkCizim: (() -> Void)? = nil
    /// P04 (Blok 531): dokunuşun dikey konumu → fiyat, grafik motorunun KENDİ
    /// ölçeğiyle (`coordinateToPrice`, log ölçek dahil). Boş = çevirici yok.
    var cevirici: SKGrafikCevirici? = nil
    /// sk-lwc-dikey d1 (orkestra 938ef051): fiyat ekseninde dikey sürükleme
    /// ölçeği elle açar/daraltır (LWC `axisPressedMouseMove.price`; çift
    /// dokunuş geri alır). CH 1.3'te vardı → varsayılan AÇIK (eksiltme yasak:
    /// Terminal · Pro · Classic · Arena · LSA). Train kalıp grafikleri `false`
    /// verir: pilot/M0 ölçeği sabit, TP/ENTRY/SL çizgisi ekrandan düşmez.
    /// Kurulum seçeneğidir (çağrı başına sabit). `lwc_dikey_guard` L6 çiviler.
    var fiyatEkseniOlceklenir: Bool = true
    /// R3-PLAN (b) · Blok 544: ana serinin türü. `.alan` = bugünkü AreaSeries,
    /// birebir (CH 1.3 · Terminal · Arena · LSA hiçbir parametre vermez).
    /// `.mum` = CandlestickSeries — Train kalıpları (`SKTrainGrafigi`): yükselen
    /// `yukselenHex`, düşen `dusenHex`; gövde + fitil aynı renk, kenar yok.
    /// Kurulum seçeneğidir (seri yüklemede bir kez kurulur); renk değişimi
    /// (OFFLINE solukluğu) `applyOptions` ile. `.cizgi` = LineSeries (kapanış
    /// yolu, tek renk) — zamana-yayma koşusu (P06/P14 · KARAR 142 yazılı istisnası).
    var seriTuru: SeriTuru = .alan
    /// R3-PLAN (b): isteğe bağlı hacim şeridi — HistogramSeries, ayrı (bindirme)
    /// ölçek, grafiğin alt bandında; ortalama hacim çizgisi SUNUCUNUN sayısıdır
    /// (`ortalama`, ör. P03 `karar.ortHacim`) — istemci ortalama hesaplamaz.
    /// `nil` = hacim yok (bugünkü davranış).
    /// Kurulum seçeneğidir: şerit yalnız yüklemede (`didLoad`) kurulur; sonradan `nil` → dolu olursa çizilmez.
    var hacim: Hacim? = nil
    /// Bant katmanı (`SKTrainGrafigi`): ölçek değişebilecek her veri yazımından
    /// (setData · son mum) sonra bir kez çağrılır — çağıran fiyat→y'yi yeniden
    /// sorar. `nil` = çağrı yok (bugünkü davranış).
    var olcekDegisti: (() -> Void)? = nil
    /// X231 (KARAR 159): görünür pencere. `nil` = her `setData`'da `fitContent` (bugünkü davranış: Classic · Arena · LSA ·
    /// Pro · Train). `n` = yalnız anahtar (sembol / aralık) değişip ilk dolu veri yazılınca bir kez son `n` mum + 4 boşluk
    /// (prototip / web LWC varsayılanı ~55 mum, RN `from n-60, to n+4`); sonra kullanıcının kaydırması korunur (yeni mum
    /// gelince zıplamaz). Yalnız SK Terminal verir (`SKFiyatGrafigi` `.mum`).
    var sonMumGorunumu: Int? = nil
    /// X249 (S9b, TF 2017 elle deneme 11 · 36): sembol sessizken (LAST TRADE, X135) başlıktaki fiyat SOLUK, grafikteki
    /// son değer etiketi ise canlı gibi parlak kalıyordu — aynı rol, iki renk. Hex verilince LWC'nin kendi etiketi ve
    /// kesik çizgisi gizlenir, aynı yerde (son yazılan mumun kapanışı) bu renkte etiketli kesik çizgi durur; mumlar SOLMAZ
    /// (X135: LAST TRADE'de grafik solmaz). `nil` = bugünkü davranış (LWC etiketi). Yalnız DEĞİŞİNCE köprüye yazılır.
    var sonDegerSolukHex: String? = nil

    enum SeriTuru: Equatable {
        case alan
        case mum(yukselenHex: String, dusenHex: String)
        case cizgi(hex: String)
    }

    struct Hacim: Equatable {
        /// Ortalamanın üstündeki mumun rengi (pilot: veri %90).
        let yuksekHex: String
        /// Ortalamada/altında ya da ortalama yokken (pilot: soluk %45).
        let dusukHex: String
        /// Sunucunun ortalama hacmi; `nil` = çizgi yok, her çubuk `dusukHex`.
        let ortalama: Double?
        let ortalamaHex: String
        let ortalamaBaslik: String

        /// Çubuğun rengi: yalnız sunucunun ortalamasıyla KIYAS (hesap değil).
        func renk(_ hacim: Double) -> String {
            guard let o = ortalama, hacim > o else { return TradingChart.rgba(hex: dusukHex, alpha: 0.45) }
            return TradingChart.rgba(hex: yuksekHex, alpha: 0.9)
        }
    }

    /// Hex (#RRGGBB) → "rgba(r, g, b, a)" — Lightweight Charts color format.
    // i18n:[K-BLOK] — OYUNCU METNİ DEĞİL: döndürülen dizeler WKWebView'e
    // giden CSS renk değeridir (`rgba(...)`). Kapı "≥4 kelimelik ham cümle"
    // gördüğü için sayıyordu; çevrilecek tek kelime yok ve çevrilirse GRAFİK
    // BOZULUR. ⚠ Mühür fonksiyonun ÜSTÜNDE durur — içeriden konulduğunda blok
    // ilk `return`de kapanıyor ve ikinci dize kapsam dışı kalıyordu (ölçüldü).
    static func rgba(hex: String, alpha: Double) -> String {
        let h = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        guard h.count == 6,
              let r = UInt8(h.prefix(2), radix: 16),
              let g = UInt8(h.dropFirst(2).prefix(2), radix: 16),
              let b = UInt8(h.suffix(2), radix: 16) else {
            return "rgba(51, 255, 235, \(alpha))"
        }
        return "rgba(\(r), \(g), \(b), \(alpha))"
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> LightweightCharts {
        var options = LCChartOptions()
        options.layout = LCLayoutOptions(
            background: .solid(color: "#00000000"),
            textColor: "#4A5568"
        )
        options.grid = LCGridOptions(
            verticalLines: LCGridLineOptions(color: "#1E2030"),
            horizontalLines: LCGridLineOptions(color: "#1E2030")
        )
        // X248 (S6, TF 2017 elle deneme 04): en üstteki eksen sayısı üst kenarda yarım kesikti («1.918,00»). LWC 4.0'ın
        // kendi kuralı: `entireTextOnly` açıkken sayının yarı yüksekliği panele sığmıyorsa o sayı hiç çizilmez (gömülü
        // `lightweight-charts.js` fiyat ekseni `aa()`: `entireTextOnly ? yükseklik/2 : 0` sınırının dışı atlanır). Son değer
        // etiketi ve fiyat çizgisi etiketleri bu kurala girmez (yalnız eksen sayıları). Bütün `TradingChart`lar: aynı rol.
        // X255 (1, TF 2017 yeni aday 03 · 05 · 06): en alttaki eksen sayısı öteki sayılarla aynı adımda değildi (1.886,00 ·
        // 0,26050 · 67.200,00). Kök: LWC log kipinde her işaretten sonra adımı kalan aralığa göre yeniden hesaplar (gömülü
        // `lightweight-charts.js` fiyat ekseni `aa()`: `t.ca()&&(_=this.sa(n*c,o))`) — adım aşağı indikçe küçülür. Kipi
        // kapatan seçenek yok; doğrusal kipte adım tek ve yuvarlak (web `CandleChart` / `PriceChart` varsayılanıyla aynı).
        // Log 1.3'ten (b341b2b6) kalmaydı; Train toplu ölçümü (`yler`) kipe göre ara değer seçer.
        // Orkestra kararı (9624ef27): TEK istisna Pro «Tümü» (`ALL`) — yıllara yayılan aralıkta log anlam taşır, 1.3 davranışı
        // korunur; orada adımların eşit olmaması log eksenin doğasıdır. Aralık değişince kip `olcegiUygula` ile bir kez yazılır.
        options.rightPriceScale = LCPriceScaleOpts(
            autoScale: true,
            mode: SKEksenJS.logaritmikMi(aralik: interval) ? .logarithmic : .normal,
            borderVisible: false,
            entireTextOnly: true
        )
        // sk-grafik-eksen (kabul 59799879, 10-08): zaman ekseninin UÇ etiketleri
        // kesikti — TR/EN "35:59" (05:35:59'un sağı) ve "05:5" (fiyat ekseninin
        // altında). Sebep sayı değil: LWC 4.0 uç etiketi ölçüp (`measureText`)
        // içeri kaydırır, ama YALNIZ `fixLeftEdge`/`fixRightEdge` açıkken
        // (gömülü `lightweight-charts.js`, zaman ölçeği `marks()`: `uu = fixLeftEdge
        // && ilk_bar_yakını || fixRightEdge && son_bar_yakını`). İki bayrak o
        // ölçümü açar; ek olarak kaydırma ilk/son mumda durur (`fitContent`
        // zaten tüm veriyi gösterir). `rozet_eksen_guard` R3 bu iki bayrağı ölçer.
        // X267 (KARAR 97): `fitContent` sonrası fiyat ekseni genişleyince (Pro «Tümü/All» log ekseni «100.000,00») çizim alanı
        // daralıyordu; `fixLeftEdge` sol kenarı tuttuğu için son çubuklar sağdan taşıyor, LWC son değer etiketini SON GÖRÜNÜR
        // çubuğun eski kapanışıyla yazıyordu (75.776,38 ↔ canlı 64.317,50; TR + EN, 18/18 kare). Yeniden boyutta görünür ZAMAN
        // aralığı korunur → son çubuk görünür kalır, etiket canlı fiyatı söyler.
        options.timeScale = LCTimeScaleOpts(fixLeftEdge: true, fixRightEdge: true, lockVisibleTimeRangeOnResize: true,
                                            borderVisible: false, timeVisible: true)
        // sk-lwc-dikey (KUYRUK başı, TF 2013 öncesi, 10-30): fiyat ekseninin
        // üstünde DİKEY sürükleme ölçeği açar ve öyle bırakır (SK-lwc Train P01
        // karesi: 79.200–81.000 → 76.800–82.000, TP/ENTRY/SL etiketleri üst üste;
        // canlı tik gelse de geri dönmüyor). Gömülü LWC 4.0'da ölçeği kapatan TEK
        // yol budur: fiyat ekseni widget'ı `handleScale.axisPressedMouseMove.price`
        // açıkken `scaleTo` çağırır ve o işlev `autoScale:false` yazar
        // (`ro(t){… this.La({Fn:!1}) …}`); çift dokunuş (`axisDoubleClickReset`)
        // geri alır. Paneldeki dikey sürükleme `autoScale` açıkken fiyatı hiç
        // kaydırmaz (`jo`: `i.Ia()||…`). Davranış çağıranın: `fiyatEkseniOlceklenir`
        // (yukarıda). Zaman ekseni ölçeklemesi ve çift dokunuş LWC varsayılanında.
        options.handleScale = .options(HandleScaleOptions(
            axisPressedMouseMove: .options(AxisPressedMouseMoveOptions(time: true, price: fiyatEkseniOlceklenir))
        ))
        // X97 #5: panelde dikey sürükleme SAYFAYA aittir. LWC varsayılanı (`vertTouchDrag: true`)
        // dokunuşu `preventDefault` ile tutuyordu; `autoScale` açıkken panel dikeyde zaten hiçbir şey
        // yapmaz (`jo`, yukarıda), yani tutulan hareket boşa gidiyor, sayfa kaymıyordu. Kapalıyken LWC
        // dikeyi sayfaya bırakır (`Xd`). Yatay sürükleme, artı imleci ve eksen ölçeği yerinde.
        options.handleScroll = .options(HandleScrollOptions.Options(vertTouchDrag: false))   // = SKGrafikDokunmaKarari.lwcDikeySurukleme (x365 W, x97 G5)
        // X396 · X397 (TF 2017, Pro): uzun basışla açılan inceleme (LWC «izleme kipi») parmak kalkınca kapanmıyordu (LWC
        // varsayılanı `onNextTap`): artı imleci ekranda kalıyor, kip sürdükçe bölme dikey sürüklemeyi sayfaya bırakmıyordu
        // (X97'nin ilk ölçümünü yanıltan da buydu). Kural Piyasa grafiğiyle aynı ve aynı saf yerden (`SKGrafikDokunmaKarari`):
        // inceleme bırakınca biter, dikey sürükleme sayfanın.
        options.trackingMode = TrackingModeOptions(exitMode: TrackingModeExitMode(rawValue: SKGrafikDokunmaKarari.lwcIzlemeCikisi))
        // K6: zaman ekseninin yereli kurulumda; fiyat biçimleyicisi (JS işlevi)
        // YÜKLEMEDEN SONRA `eksenUygula` ile (`lightweightChartsDidLoad`).
        // ⚠ Biçimleyici kurulum seçeneklerine girerse paketin `createChart`
        // betiğinin değeri o JS function olur; WKWebView onu Swift'e taşıyamaz
        // (WKErrorDomain 5) → paket `didFail` der, `isLoaded` hiç `true` olmaz,
        // gelen mumlar hiç çizilmez (ölçüldü 2026-10-08, `grafik_yukleme_guard`).
        let hane = SKEksenJS.hane(sonKapanis: candles.last?.close)
        options.localization = LocalizationOptions(locale: SKEksenJS.yerel(dil))

        let chart = LightweightCharts(options: options)
        chart.backgroundColor = .clear
        chart.clearWebViewBackground()
        chart.loadDelegate = context.coordinator
        context.coordinator.pendingCandles = candles
        context.coordinator.currentInterval = interval
        context.coordinator.pendingTint = tintHex
        context.coordinator.dil = dil
        context.coordinator.bekleyenHane = hane
        context.coordinator.cizimHatasi = cizimHatasi
        context.coordinator.ilkCizim = ilkCizim
        context.coordinator.seriTuru = seriTuru
        context.coordinator.sonMumGorunumu = sonMumGorunumu
        context.coordinator.sonDegerSoluk = sonDegerSolukHex
        context.coordinator.olcekLog = SKEksenJS.logaritmikMi(aralik: interval)
        context.coordinator.hacim = hacim
        context.coordinator.olcekDegisti = olcekDegisti
        cevirici?.coordinator = context.coordinator

        return chart
    }

    func updateUIView(_ uiView: LightweightCharts, context: Context) {
        let coordinator = context.coordinator
        coordinator.currentInterval = interval
        coordinator.dil = dil
        coordinator.cizimHatasi = cizimHatasi
        coordinator.ilkCizim = ilkCizim
        coordinator.olcekDegisti = olcekDegisti
        cevirici?.coordinator = coordinator

        guard coordinator.isLoaded else {
            coordinator.pendingCandles = candles
            coordinator.pendingTint = tintHex
            coordinator.seriTuru = seriTuru
            coordinator.hacim = hacim
            // 544-d1: çizgiler yüklemede basılsın (önce yalnız sonraki bir güncellemede basılıyordu).
            coordinator.sonDegerSoluk = sonDegerSolukHex
            coordinator.bekleyenCizgiler = fiyatCizgileri
            return
        }
        // X255: Pro «Tümü» ↔ öteki süreler — ölçek kipi yalnız DEĞİŞİNCE (aralık seçimi), tikte değil.
        coordinator.olcegiUygula(SKEksenJS.logaritmikMi(aralik: interval))
        // X249 (S9b): yalnız hâl değişince (LAST TRADE ↔ LIVE); fark yoksa köprüye yazılmaz.
        if sonDegerSolukHex != coordinator.sonDegerSoluk { coordinator.sonDegeriUygula(sonDegerSolukHex) }

        // Blok 544: mum renkleri (OFFLINE solukluğu) ve hacim ortalaması yalnız
        // DEĞİŞİNCE köprüye yazılır; `.alan` yolunda ikisi de hiç girmez.
        if case .mum = seriTuru, seriTuru != coordinator.seriTuru {
            coordinator.seriTuru = seriTuru
            coordinator.applyMumRenkleri()
        }
        // P06 d1 (KARAR 97): çizgi serisinin rengi de (OFFLINE solukluğu) değişince köprüye yazılır.
        if case .cizgi = seriTuru, seriTuru != coordinator.seriTuru {
            coordinator.seriTuru = seriTuru
            coordinator.applyCizgiRengi()
        }
        if hacim != coordinator.hacim {
            coordinator.hacim = hacim
            coordinator.hacmiUygula(candles)
        }

        // K6: dil değişti → eksen YENİDEN KURULMADAN biçimlenir (`applyOptions`,
        // renk farkı deseni). Hane aynı kalır: grafik başına sabit (K6-b).
        if let e = coordinator.eksen, e.dil != dil {
            coordinator.eksenUygula(hane: e.hane, dil: dil)
        }

        // 2026-05-03 — Tint diff: coin değişince series rengi de değişsin
        // (Pro tab tint'iyle uyumlu). applyOptions runtime'da renkleri günceller.
        if tintHex != coordinator.lastTint {
            coordinator.applyTint(tintHex)
            coordinator.lastTint = tintHex
        }

        let keyChanged = symbol != coordinator.lastSymbol || interval != coordinator.lastInterval
        if keyChanged {
            coordinator.gorunumKuruldu = false
            // 2026-05-07 — Coin geçişinde candles henüz fetch edilmediyse
            // (boş array) Lightweight Charts setData([]) çağrısında price
            // scale'i RESET ETMİYOR; eski coin'in Y-axis range'i korunuyor
            // (ETH $2300 axis BTC sayfasında görünüyor). Çözüm: candles
            // boşken lastSymbol/Interval'ı GÜNCELLEMEYIP setData skip et —
            // bir sonraki render'da (candles dolduğunda) keyChanged hâlâ
            // true olur, setData tetiklenir, autoScale yeni coin range'ine
            // snap eder.
            // 544-d1 (denetim D1 karesi): ilk veri bu daldan geçer ve erken döner; besleme o an
            // OFFLINE ise (tik yok → başka güncelleme yok) TP/ENTRY/SL · RANGE çizgileri hiç
            // basılmıyordu. Çizgiler her dönüşte uygulanır (fark yoksa köprüye yazılmaz).
            // X212 (P18 canlı 193022: ETH kartında «Loading the chart…» altında bir dakikaya dek BTC mumları + son değer
            // etiketi): yeni anahtarın verisi yokken ESKİ seri hemen boşaltılır — yükleniyor yazısının altında başka coinin
            // fiyatı olmaz. `lastSymbol` güncellenmez (05-07 kuralı aynen): veri gelince keyChanged hâlâ doğru → setData.
            guard !candles.isEmpty else {
                if coordinator.yaziliSonMum != nil {
                    coordinator.setData(candles: [])
                    coordinator.lastCount = 0
                    coordinator.lastCandle = nil
                    // X248 (S2, TF 2017 elle deneme 03 · 10): LWC boş `setData`da fiyat ölçeğini SIFIRLAMAZ (05-07 notu) —
                    // mumlar silinse de eksen yeni seri gelene dek ESKİ coinin sayılarını gösteriyordu (ETH yüklenirken
                    // 67.500,00…). Eksen sayıları da boşalır; ilk dolu `setData` biçimleyiciyi yeniden yazar.
                    coordinator.eksenBosalt()
                }
                coordinator.fiyatCizgileriniUygula(fiyatCizgileri)
                return
            }
            coordinator.setData(candles: candles)
            coordinator.lastCount = candles.count
            coordinator.lastCandle = candles.last
            coordinator.lastSymbol = symbol
            coordinator.lastInterval = interval
            coordinator.fiyatCizgileriniUygula(fiyatCizgileri)
            return
        }

        // Blok 544 `.mum`: geçmiş yeniden okununca pencere kayabilir (sayı aynı,
        // ilk mum farklı) → kapanan mumlar da yeniden yazılır. `.alan` yolu
        // bu dala hiç girmez (terminalin 400 tavanı `update` ile ilerler).
        let pencereKaydi: Bool = {
            if case .alan = seriTuru { return false }
            return candles.first?.openTime != coordinator.lastFirstOpen
        }()
        coordinator.lastFirstOpen = candles.first?.openTime
        if candles.count != coordinator.lastCount || pencereKaydi {
            coordinator.setData(candles: candles)
            coordinator.lastCount = candles.count
        } else if let last = candles.last, last != coordinator.lastCandle {
            coordinator.updateLast(candle: last)
        }
        coordinator.lastCandle = candles.last
        coordinator.fiyatCizgileriniUygula(fiyatCizgileri)
    }

    class Coordinator: LightweightChartsDelegate {
        var series: AreaSeries?
        /// Blok 544 `.mum`: alan serisi yerine (ikisi birlikte kurulmaz).
        var mumSerisi: CandlestickSeries?
        var cizgiSerisi: LineSeries?
        var hacimSerisi: HistogramSeries?
        var hacimCizgisi: PriceLine?
        var seriTuru: SeriTuru = .alan
        var hacim: Hacim?
        var olcekDegisti: (() -> Void)?
        /// X231: `TradingChart.sonMumGorunumu`; `gorunumKuruldu` anahtar değişince sıfırlanır.
        var sonMumGorunumu: Int?
        var gorunumKuruldu = false
        var lastFirstOpen: Double?
        /// Fiyat çizgilerinin, çeviricinin ve eksen biçiminin oturduğu seri.
        var anaSeri: (any SeriesApi)? { series ?? mumSerisi ?? cizgiSerisi }
        var isLoaded = false
        var pendingCandles: [Candle] = []
        var pendingTint: String = "#33FFEB"
        var lastCount: Int = 0
        var lastCandle: Candle?
        var lastSymbol: String = ""
        var lastInterval: String = ""
        var lastTint: String = ""
        /// K6: eksenin dili (her `updateUIView`de) ve ÇİZİLEN biçim (hane, dil).
        /// Çizilenle aynıysa JS köprüsüne yazılmaz.
        var dil: SKParaDili = .en
        var eksen: (hane: Int, dil: SKParaDili)?
        /// X102: eksenin şu an gizlediği (çizilen) ve istenen yuvarlak-sayı kuralı.
        var cizilenGizle: SKEksenJS.Gizle = .bos
        var eksenGizle: SKEksenJS.Gizle = .bos
        /// X208: biçimleyiciye merkez olarak yazılan canlı fiyat (son değer etiketi); `nil` = henüz ölçülmedi.
        var yazilanCanli: Double?
        /// Kurulumda ölçülen hane; yüklemede eksen bununla kurulur.
        var bekleyenHane: Int = 2
        var cizimHatasi: (() -> Void)?
        /// X381: `TradingChart.ilkCizim`; ilk dolu `setData`da bir kez.
        var ilkCizim: (() -> Void)?
        private var ilkCizimBildirildi = false
        weak var chartRef: LightweightCharts?
        var currentInterval: String = ""
        /// Kimlik → çizilen çizgi + son seçenekleri (fark yoksa JS köprüsüne yazılmaz).
        var cizgiler: [String: (cizgi: PriceLine, spec: SKFiyatCizgisi)] = [:]
        var bekleyenCizgiler: [SKFiyatCizgisi] = []
        /// 544-b: ana seriye son yazılan ölçek sağlayıcısı; `nil` = hiç kurulmadı.
        var olcekBetigi: String?
        /// 544-d: seriye EN SON yazılan mum (`setData`in sonu · `updateLast`). Yalnız
        /// bu iki yazım yolu günceller — grafikte duranın aynısı, eskisi değil.
        var yaziliSonMum: Candle?
        /// X248 (S2): eksen sayıları boş biçimleyicide (seri boş, yeni anahtarın verisi bekleniyor).
        var eksenBos = false
        /// X249 (S9b): istenen soluk son değer rengi (`TradingChart.sonDegerSolukHex`) · köprüye yazılan · çizgi.
        var sonDegerSoluk: String?
        private var uygulananSonDeger: String?
        private var sonDegerCizgisi: PriceLine?
        private var sonDegerYazili: (fiyat: Double, hex: String)?
        /// X255 (3, X254): görünür aralık aboneliği — `timeScale()` her çağrıda yeni nesne kurar, temsilci burada tutulur.
        private var zamanOlcegi: TimeScaleApi?
        /// X255: kaydırma ölçümü bekliyor (en çok `SKEksenJS.kaydirmaOlcumAraligi`da bir).
        private var kaydirmaOlcumuBekliyor = false
        /// X255: köprüye yazılan fiyat ölçeği kipi (`true` = log, yalnız Pro «Tümü»).
        var olcekLog = false
        /// X255 (3): LWC son değer etiketi GÖRÜNÜR son mumun kapanışını gösterir (S3: `lastValueData(false)`); geçmişe
        /// kaydırınca etiket canlı fiyatta değil o mumda durur. X208 gizleme merkezi etiketin durduğu fiyattır.
        private var kapanislar: [Double] = []
        /// Görünür aralığın son mum indeksi (`LogicalRange.to`); `nil` = henüz olay yok (canlı uç).
        private var gorunurSon: Int?
        /// Etiketin şu an durduğu fiyat: görünür son mum canlı uçtaysa son yazılan mum, değilse o mumun kapanışı.
        var etiketMerkezi: Double? {
            guard let i = gorunurSon, !kapanislar.isEmpty, i < kapanislar.count - 1 else { return yaziliSonMum?.close }
            return kapanislar[max(0, i)]
        }

        func lightweightChartsDidLoad(_ lightweightCharts: LightweightCharts) {
            isLoaded = true
            chartRef = lightweightCharts

            switch seriTuru {
            case .alan:
                series = lightweightCharts.addAreaSeries(options: AreaSeriesOptions(
                    priceFormat: SKEksenJS.fiyatBicimi(hane: bekleyenHane),
                    topColor: ChartColor(rawValue: TradingChart.rgba(hex: pendingTint, alpha: 0.3)),
                    bottomColor: ChartColor(rawValue: TradingChart.rgba(hex: pendingTint, alpha: 0.0)),
                    lineColor: ChartColor(rawValue: pendingTint),
                    lineWidth: .two
                ))
            case .mum(let yukselen, let dusen):
                mumSerisi = lightweightCharts.addCandlestickSeries(options: CandlestickSeriesOptions(
                    priceFormat: SKEksenJS.fiyatBicimi(hane: bekleyenHane),
                    upColor: ChartColor(rawValue: yukselen),
                    downColor: ChartColor(rawValue: dusen),
                    wickVisible: true,
                    borderVisible: false,
                    wickUpColor: ChartColor(rawValue: yukselen),
                    wickDownColor: ChartColor(rawValue: dusen)
                ))
            case .cizgi(let hex):
                cizgiSerisi = lightweightCharts.addLineSeries(options: LineSeriesOptions(
                    priceFormat: SKEksenJS.fiyatBicimi(hane: bekleyenHane),
                    color: ChartColor(rawValue: hex), lineWidth: .two
                ))
            }
            if hacim != nil { hacimSeridiniKur(lightweightCharts) }
            lastTint = pendingTint
            // X248 (S1): zaman ekseni etiketi ya TAM görünür ya HİÇ çizilmez. Yüklemede BİR KEZ (kurulum seçeneğine giremez —
            // yukarıdaki ⚠ WKErrorDomain 5); tik yolunda köprü çağrısı yok.
            lightweightCharts.applyOptions(options: LCChartOptions(timeScale: LCTimeScaleOpts(
                tickMarkFormatter: .javaScript(SKEksenJS.tamEtiket))))
            // K6: fiyat biçimleyicisi burada (kurulumda değil — yukarıdaki ⚠).
            eksenUygula(hane: bekleyenHane, dil: dil)

            setData(candles: pendingCandles)
            lastCount = pendingCandles.count
            lastCandle = pendingCandles.last
            sonDegeriUygula(sonDegerSoluk)
            fiyatCizgileriniUygula(bekleyenCizgiler)
            // X255 (3, X254): kaydırınca ölçek değişir, X208'in fiyat cinsinden gizleme bandı bayatlıyordu (X248 kareleri:
            // sürükleme bittikten 1,2 sn sonra «1.905,57» ↔ «1.906,00» üst üste). Görünür aralık değişince band yeniden ölçülür.
            // Olay yalnız kaydırma / yakınlaştırma / yeni dakika mumunda gelir (tikte değil); ölçüm seyreltilir.
            let ts = lightweightCharts.timeScale()
            ts.delegate = self
            ts.subscribeVisibleLogicalRangeChange()
            zamanOlcegi = ts
            olcegiUygula(SKEksenJS.logaritmikMi(aralik: currentInterval))
        }

        /// Kimliğe göre fark: yeni → ekle · giden → sil · değişen → `applyOptions`.
        func fiyatCizgileriniUygula(_ istenen: [SKFiyatCizgisi]) {
            guard let series = anaSeri, isLoaded else { bekleyenCizgiler = istenen; return }
            let istenenKimlikler = Set(istenen.map(\.id))
            var degisti = false
            for (id, c) in cizgiler where !istenenKimlikler.contains(id) {
                series.removePriceLine(line: c.cizgi)
                cizgiler[id] = nil
                degisti = true
            }
            for spec in istenen {
                if let mevcut = cizgiler[spec.id] {
                    guard mevcut.spec != spec else { continue }
                    mevcut.cizgi.applyOptions(options: spec.secenekler)
                    cizgiler[spec.id] = (mevcut.cizgi, spec)
                } else {
                    cizgiler[spec.id] = (series.createPriceLine(options: spec.secenekler), spec)
                }
                degisti = true
            }
            // X102: ölçek bir sonraki turda oturur; eksen gizlemesi o zaman ölçülür.
            // X208: yalnız çizgi değişince — canlı merkez her grafikte var, her güncellemede iki köprü turu olmasın.
            if degisti { DispatchQueue.main.async { [weak self] in self?.eksenGizlemeyiOlc() } }
            // X269: pozisyon çizgisi (`olcegeGirer == false`) ölçeği zorlamaz; çizgi yukarıda yine çizilir.
            olcegiKapsa(istenen.filter(\.olcegeGirer).map(\.fiyat))
        }

        /// 544-b: LWC'nin otomatik ölçeği fiyat çizgilerini KAPSAMAZ (gömülü paket: `Pl` yalnız seri
        /// verisinden; ölçüldü — Terminal ±%0,5 TP/SL, P02 TP 1,5 ATR, P03 RANGE LOW ekran dışı). Ana
        /// serinin `autoscaleInfoProvider`ı çizgilerin aralığını tabana ekler. `.javaScript`: köprüsüz
        /// (`.closure` her ölçek hesabında `prompt` turu kurar → main thread). Çizgi HİÇ olmadıysa
        /// sağlayıcı kurulmaz (ölçek bugünküyle birebir); çizgiler kalkınca özdeş işlev yazılır.
        /// Elle ölçek (`fiyatEkseniOlceklenir` sürüklemesi `autoScale:false`) sağlayıcıyı hiç çağırmaz;
        /// çift dokunuş otomatik ölçeğe döner ve kapsama geri gelir. Aynı betik yeniden yazılmaz.
        func olcegiKapsa(_ fiyatlar: [Double]) {
            let aralik = SKOlcekKapsami.aralik(fiyatlar)
            if aralik == nil && olcekBetigi == nil { return }
            let betik = SKOlcekKapsami.betik(aralik)
            guard betik != olcekBetigi else { return }
            olcekBetigi = betik
            let saglayici = AutoscaleInfoProvider(.javaScript(betik))
            if let series {
                var opts = AreaSeriesOptions()
                opts.autoscaleInfoProvider = saglayici
                series.applyOptions(options: opts)
            } else if let mumSerisi {
                var opts = CandlestickSeriesOptions()
                opts.autoscaleInfoProvider = saglayici
                mumSerisi.applyOptions(options: opts)
            } else if let cizgiSerisi {
                var opts = LineSeriesOptions()
                opts.autoscaleInfoProvider = saglayici
                cizgiSerisi.applyOptions(options: opts)
            }
            // 544-d (denetim D1, ölçüldü `olcek_yeniden_hesap_544d_olcum.py`): `applyOptions`
            // sonrası ÇİZİM bir sonraki karede yeniden ölçeklenir, ama fiyat aralığı o kareye dek
            // ESKİ kalır — araya giren sorgu (bant katmanı `cevirici.y`, `olcegiBildir()`) eski
            // y'yi okur; OFFLINE'da düzelten ikinci olay gelmez. Son mum AYNEN yeniden yazılır:
            // `update` yolu (`bl`) aralığı EŞZAMANLI hesaplar, veri değişmez, elle ölçek
            // (autoScale kapalı) sıfırlanmaz. Bildirim bu hesaptan SONRA.
            if let son = yaziliSonMum { sonMumuYenidenYaz(son) }
            olcegiBildir()
        }

        /// Ölçeği yeniden hesaplatan TEK yazım: seride zaten duran son mum, aynı değerle.
        private func sonMumuYenidenYaz(_ son: Candle) {
            series?.update(bar: AreaData(time: .utc(timestamp: son.openTime + tzOffset), value: son.close))
            mumSerisi?.update(bar: Self.mumVerisi(son))
            cizgiSerisi?.update(bar: LineData(time: .utc(timestamp: son.openTime + tzOffset), value: son.close))
        }

        func applyTint(_ hex: String) {
            guard series != nil else { return }
            var opts = AreaSeriesOptions()
            opts.topColor = ChartColor(rawValue: TradingChart.rgba(hex: hex, alpha: 0.3))
            opts.bottomColor = ChartColor(rawValue: TradingChart.rgba(hex: hex, alpha: 0.0))
            opts.lineColor = ChartColor(rawValue: hex)
            series?.applyOptions(options: opts)
        }

        /// K6 (§3.2): hane `fiyatBasamagi(son kapanış)` — grafik başına sabit,
        /// etiket başına değil (999,5 ↔ 1.000 sınırında 3 ve 2 haneli etiket
        /// karışmaz). Ölçek adımı `minMove = 10^-hane` haneyle aynı; biçimleyici
        /// sağ ekseni, son değer etiketini, artı imlecini ve fiyat çizgilerinin
        /// eksen etiketlerini BİRLİKTE biçimler. Değişmeyen biçim yazılmaz.
        func eksenUygula(hane: Int, dil: SKParaDili) {
            guard let chartRef, anaSeri != nil else { return }
            if let e = eksen, e.hane == hane, e.dil == dil, cizilenGizle == eksenGizle { return }
            if eksen?.hane != hane {
                if let series {
                    var opts = AreaSeriesOptions()
                    opts.priceFormat = SKEksenJS.fiyatBicimi(hane: hane)
                    series.applyOptions(options: opts)
                } else if let mumSerisi {
                    var opts = CandlestickSeriesOptions()
                    opts.priceFormat = SKEksenJS.fiyatBicimi(hane: hane)
                    mumSerisi.applyOptions(options: opts)
                } else if let cizgiSerisi {
                    var opts = LineSeriesOptions()
                    opts.priceFormat = SKEksenJS.fiyatBicimi(hane: hane)
                    cizgiSerisi.applyOptions(options: opts)
                }
            }
            #if DEBUG
            SKEksenKopruOlcumu.yazim += 1
            #endif
            chartRef.applyOptions(options: LCChartOptions(localization: SKEksenJS.yerellestirme(hane: hane, dil: dil, gizle: eksenGizle)))
            eksen = (hane, dil)
            cizilenGizle = eksenGizle
            eksenBos = false
        }

        /// X248 (S2): yeni anahtarın verisi yokken eksen sayıları boş yazılır (tek köprü çağrısı, yalnız coin değişince).
        /// `eksen` unutulur → ilk dolu `setData` (`eksenUygula`) yeni coinin hanesiyle biçimleyiciyi geri yazar; o ana dek
        /// dil değişimi ve X102 gizleme yazımı da biçimleyiciye dokunmaz (`if let e = eksen`).
        func eksenBosalt() {
            guard let chartRef, !eksenBos else { return }
            #if DEBUG
            SKEksenKopruOlcumu.yazim += 1
            #endif
            chartRef.applyOptions(options: LCChartOptions(localization: LocalizationOptions(
                locale: SKEksenJS.yerel(dil), priceFormatter: .javaScript(SKEksenJS.bosBicimleyici))))
            eksen = nil
            eksenBos = true
        }

        /// X249 (S9b): soluk son değer hâline geç / çık. Hâl değişince LWC'nin etiketi + kesik çizgisi kapanır ya da açılır
        /// (seri seçeneği, tek çağrı); etiketli çizgi `sonDegerCizgisiniTasi`de.
        func sonDegeriUygula(_ hex: String?) {
            sonDegerSoluk = hex
            guard isLoaded, anaSeri != nil else { return }
            if hex != uygulananSonDeger {
                lwcSonDegeriGoster(hex == nil)
                uygulananSonDeger = hex
            }
            sonDegerCizgisiniTasi()
        }

        private func lwcSonDegeriGoster(_ goster: Bool) {
            if let series {
                var o = AreaSeriesOptions(); o.lastValueVisible = goster; o.priceLineVisible = goster
                series.applyOptions(options: o)
            } else if let mumSerisi {
                var o = CandlestickSeriesOptions(); o.lastValueVisible = goster; o.priceLineVisible = goster
                mumSerisi.applyOptions(options: o)
            } else if let cizgiSerisi {
                var o = LineSeriesOptions(); o.lastValueVisible = goster; o.priceLineVisible = goster
                cizgiSerisi.applyOptions(options: o)
            }
        }

        /// Soluk etiketli çizgi son YAZILAN mumun kapanışında (grafikte duranın aynısı). Yalnız fiyat ya da renk değişince
        /// köprüye yazılır; LIVE hâlde (`uygulananSonDeger == nil`) hiçbir şey yapmaz — tik yolunda ek köprü çağrısı yok.
        func sonDegerCizgisiniTasi() {
            guard let seri = anaSeri else { return }
            guard let hex = uygulananSonDeger, let f = yaziliSonMum?.close else {
                if let c = sonDegerCizgisi { seri.removePriceLine(line: c) }
                sonDegerCizgisi = nil
                sonDegerYazili = nil
                return
            }
            if let y = sonDegerYazili, y.fiyat == f, y.hex == hex { return }
            let o = PriceLineOptions(id: "x249.sonDeger", price: f, color: ChartColor(rawValue: hex), lineWidth: .one,
                                     lineStyle: .dashed, lineVisible: true, axisLabelVisible: true, title: "")
            if let c = sonDegerCizgisi { c.applyOptions(options: o) } else { sonDegerCizgisi = seri.createPriceLine(options: o) }
            sonDegerYazili = (f, hex)
        }

        /// X102: etiketli fiyat çizgilerinin fiyatları + etiket yüksekliğinin fiyat oranı (ilk çizginin ölçekteki konumundan,
        /// iki köprü çağrısı). Çizgi değişince ve veri yeniden yazılınca; canlı tikte değil (120 Hz kapısı).
        /// X208: LWC'nin son değer etiketi (canlı fiyat, `lastValueVisible`) de merkezdir — çizgisiz grafikte de ölçülür.
        /// X255: görünür aralık değişti → gizleme bandı yeniden ölçülür. Ard arda gelen olaylar tek ölçümde birleşir; son olaydan
        /// sonra en geç `kaydirmaOlcumAraligi` içinde bir ölçüm kesin koşar (durağan hâlde binme kalmaz).
        /// X255: ölçek kipi farklıysa bir kez yazılır (yüklemeden önce istenen, yüklemede uygulanır).
        func olcegiUygula(_ log: Bool) {
            guard isLoaded, let chartRef, log != olcekLog else { return }
            olcekLog = log
            chartRef.applyOptions(options: LCChartOptions(rightPriceScale: LCPriceScaleOpts(mode: log ? .logarithmic : .normal)))
        }

        func gorunurAralikDegisti(_ aralik: LogicalRange? = nil) {
            if let aralik, aralik.to.isFinite { gorunurSon = Int(aralik.to.rounded(.down)) }
            guard !kaydirmaOlcumuBekliyor else { return }
            kaydirmaOlcumuBekliyor = true
            DispatchQueue.main.asyncAfter(deadline: .now() + SKEksenJS.kaydirmaOlcumAraligi) { [weak self] in
                guard let self else { return }
                self.kaydirmaOlcumuBekliyor = false
                self.eksenGizlemeyiOlc()
            }
        }

        func eksenGizlemeyiOlc() {
            let canli = etiketMerkezi
            let etiketli = cizgiler.values.filter { $0.spec.eksenEtiketi }.map(\.spec)
            let merkezler = etiketli.map(\.fiyat) + (canli.map { [$0] } ?? [])
            // X269: oran ölçeğe giren merkezde ölçülür — ölçek dışı pozisyon çizgisi (1,0× LIQ $189, giriş $64k)
            // en düşük merkez olunca 20 pt ≈ fiyatın %15'i çıkıyor, görünür bütün eksen sayıları gizleniyordu.
            let c0 = SKOlcekKapsami.olcumMerkezi(olcekte: [canli].compactMap { $0 } + etiketli.filter(\.olcegeGirer).map(\.fiyat),
                                                 olcekDisi: etiketli.filter { !$0.olcegeGirer }.map(\.fiyat))
            guard let seri = anaSeri, let c = c0 else { yazilanCanli = nil; eksenGizleYaz(.bos); return }
            yazilanCanli = canli
            #if DEBUG
            SKEksenKopruOlcumu.olcum += 1
            #endif
            seri.priceToCoordinate(price: c) { [weak self] y in
                guard let self, let y else { return }
                seri.coordinateToPrice(coordinate: y - SKEksenJS.etiketPayi) { [weak self] p2 in
                    guard let self, let p2 else { return }
                    self.eksenGizleYaz(SKEksenJS.gizle(merkezler: merkezler, c: c, p2: p2))
                }
            }
        }

        private func eksenGizleYaz(_ g: SKEksenJS.Gizle) {
            guard g != eksenGizle else { return }
            eksenGizle = g
            if let e = eksen { eksenUygula(hane: e.hane, dil: e.dil) }
        }

        func setData(candles: [Candle]) {
            if let son = candles.last {
                eksenUygula(hane: SKEksenJS.hane(sonKapanis: son.close), dil: dil)
            }
            series?.setData(data: candles.map {
                AreaData(time: .utc(timestamp: $0.openTime + tzOffset), value: $0.close)
            })
            mumSerisi?.setData(data: candles.map(Self.mumVerisi))
            cizgiSerisi?.setData(data: candles.map {
                LineData(time: .utc(timestamp: $0.openTime + tzOffset), value: $0.close)
            })
            yaziliSonMum = candles.last
            kapanislar = candles.map(\.close)
            // X381 (G5): motor yüklü + seri dolu → çağıranın «yükleniyor» satırı kalkar (bir kez). Köprü yazımı sıraya girer ve
            // sayfa onu sonraki karede boyar (ölçüldü 11-19: yazımdan boyamaya ≤ 0,85 sn boş alan) → bildirim sayfanın
            // yazımdan SONRAKİ ikinci karesinde gelir (`requestAnimationFrame` × 2; betikler sırayla koşar).
            if isLoaded, !candles.isEmpty, !ilkCizimBildirildi {
                ilkCizimBildirildi = true
                boyaninca { [weak self] in self?.ilkCizim?() }
            }
            if uygulananSonDeger != nil || sonDegerCizgisi != nil { sonDegerCizgisiniTasi() }
            if hacim != nil { hacmiUygula(candles) }
            // Interval değişince yeni candle aralığı eski zoom'a sığmıyordu;
            // sadece "ALL"da fitContent yapılıyordu. Her setData çağrısında
            // zoom yeni veriye uyarlanır → kullanıcı interval seçer seçmez
            // chart anlık görsel olarak yenilenir.
            if let n = sonMumGorunumu {
                // X231: yalnız anahtarın ilk dolu yazımında son n mum; sonraki yazımlar (yeni mum · pencere kaydı) kaydırmaya dokunmaz.
                if !gorunumKuruldu, !candles.isEmpty {
                    let c = Double(candles.count)
                    chartRef?.timeScale().setVisibleLogicalRange(range: FromToRange(from: c - Double(n), to: c + 4))
                    gorunumKuruldu = true
                }
            } else {
                chartRef?.timeScale().fitContent()
            }
            olcegiBildir()
            // X208: canlı fiyat (son değer etiketi) merkez — çizgisiz grafikte de ölçülür.
            DispatchQueue.main.async { [weak self] in self?.eksenGizlemeyiOlc() }
        }

        /// X381 (G5): sayfa, sıradaki köprü yazımlarını boyadıktan sonra `bitti` (ana iş parçacığı, bir kez). Web görünümü
        /// bulunamazsa ya da betik düşerse yine çağrılır — «yükleniyor» satırı çizilmiş grafiğin üstünde asılı kalmaz.
        static let boyamaBetigi = "await new Promise(r => requestAnimationFrame(() => requestAnimationFrame(r)))"
        private func boyaninca(_ bitti: @escaping () -> Void) {
            guard let web = chartRef?.subviews.compactMap({ $0 as? WKWebView }).first else {
                DispatchQueue.main.async(execute: bitti)
                return
            }
            web.callAsyncJavaScript(Self.boyamaBetigi, arguments: [:], in: nil, in: .page) { _ in bitti() }
        }

        func updateLast(candle: Candle) {
            #if DEBUG
            SKEksenKopruOlcumu.basla()
            SKEksenKopruOlcumu.tik += 1
            let t0 = CFAbsoluteTimeGetCurrent()
            defer { SKEksenKopruOlcumu.sure += CFAbsoluteTimeGetCurrent() - t0 }
            #endif
            series?.update(bar: AreaData(
                time: .utc(timestamp: candle.openTime + tzOffset),
                value: candle.close
            ))
            mumSerisi?.update(bar: Self.mumVerisi(candle))
            cizgiSerisi?.update(bar: LineData(time: .utc(timestamp: candle.openTime + tzOffset), value: candle.close))
            yaziliSonMum = candle
            if !kapanislar.isEmpty { kapanislar[kapanislar.count - 1] = candle.close }
            // X249: yalnız soluk hâldeyken (LIVE'da köprü çağrısı yok).
            if uygulananSonDeger != nil { sonDegerCizgisiniTasi() }
            // X208: canlı fiyat merkezi yalnız gizlenen yuvarlak sayı kümesi değişince (ya da yeni fiyat yuvarlakken)
            // yeniden ölçülüp yazılır — her tikte köprü yok.
            // X255: geçmişe kaydırılmışken etiket canlı tikte kıpırdamaz (görünür son mumda durur) → canlı merkez yazılmaz.
            let uctaMi = gorunurSon.map { $0 >= kapanislar.count - 1 } ?? true
            if uctaMi, eksenGizle.oran > 0,
               SKEksenJS.canliYenidenYazilir(yazili: yazilanCanli, yeni: candle.close, oran: eksenGizle.oran) {
                yazilanCanli = candle.close
                DispatchQueue.main.async { [weak self] in self?.eksenGizlemeyiOlc() }
            }
            if let hacim, let hacimSerisi {
                hacimSerisi.update(bar: HistogramData(time: .utc(timestamp: candle.openTime + tzOffset),
                                                      value: candle.volume,
                                                      color: ChartColor(rawValue: hacim.renk(candle.volume))))
            }
            olcegiBildir()
        }

        // MARK: Blok 544 · mum + hacim (R3-PLAN (b))

        static func mumVerisi(_ c: Candle) -> CandlestickData {
            CandlestickData(time: .utc(timestamp: c.openTime + tzOffset),
                            open: c.open, high: c.high, low: c.low, close: c.close)
        }

        /// OFFLINE solukluğu: iki yönün rengi birlikte (KARAR 97).
        func applyMumRenkleri() {
            guard let mumSerisi, case .mum(let yukselen, let dusen) = seriTuru else { return }
            var opts = CandlestickSeriesOptions()
            opts.upColor = ChartColor(rawValue: yukselen)
            opts.downColor = ChartColor(rawValue: dusen)
            opts.wickUpColor = ChartColor(rawValue: yukselen)
            opts.wickDownColor = ChartColor(rawValue: dusen)
            mumSerisi.applyOptions(options: opts)
        }

        /// P06 d1 · `.cizgi` rengi (OFFLINE'da soluk) — LineSeries rengi kurulumda bir kez yazılır, değişim burada.
        func applyCizgiRengi() {
            guard let cizgiSerisi, case .cizgi(let hex) = seriTuru else { return }
            var opts = LineSeriesOptions()
            opts.color = ChartColor(rawValue: hex)
            cizgiSerisi.applyOptions(options: opts)
        }

        /// Hacim şeridi: bindirme ölçeği `hacim` grafiğin alt %20'si; ana fiyat
        /// ölçeği alttan %25 boşluk bırakır (mum ile çubuk üst üste binmez).
        /// Otomatik ölçek AÇIK kalır (`lwc_dikey_guard` L4/L5) — yalnız kenar payı.
        func hacimSeridiniKur(_ chart: LightweightCharts) {
            hacimSerisi = chart.addHistogramSeries(options: HistogramSeriesOptions(
                lastValueVisible: false,
                priceScaleId: Self.hacimOlcegi,
                priceLineVisible: false,
                priceFormat: .builtIn(BuiltInPriceFormat(type: .volume, precision: nil, minMove: nil))
            ))
            chart.priceScale(priceScaleId: Self.jsDizesi(Self.hacimOlcegi))
                .applyOptions(options: LCPriceScaleOpts(scaleMargins: PriceScaleMargins(top: 0.8, bottom: 0)))
            chart.priceScale(priceScaleId: Self.jsDizesi(Self.sagOlcek))
                .applyOptions(options: LCPriceScaleOpts(scaleMargins: PriceScaleMargins(top: 0.1, bottom: 0.25)))
        }

        static let hacimOlcegi = "hacim"
        static let sagOlcek = "right"

        /// 544-d1 (denetim D1 karesi): paket `priceScale(priceScaleId:)` kimliği JS'e TIRNAKSIZ
        /// basar (`chart.priceScale(hacim)` → ReferenceError, kenar payı hiç uygulanmaz; ölçüldü
        /// fk-en-P03 karesi: hacim çubukları grafiğin tüm boyunu kapladı). Kimlik JS dizesi verilir.
        static func jsDizesi(_ kimlik: String) -> String { "'\(kimlik)'" }

        /// Çubuklar + sunucunun ortalama çizgisi (değişince yeniden kurulur).
        func hacmiUygula(_ candles: [Candle]) {
            guard let hacimSerisi else { return }
            let h = hacim
            hacimSerisi.setData(data: candles.map { c in
                HistogramData(time: .utc(timestamp: c.openTime + tzOffset), value: c.volume,
                              color: h.map { ChartColor(rawValue: $0.renk(c.volume)) })
            })
            if let c = hacimCizgisi { hacimSerisi.removePriceLine(line: c); hacimCizgisi = nil }
            if let h, let o = h.ortalama {
                hacimCizgisi = hacimSerisi.createPriceLine(options: PriceLineOptions(
                    price: o, color: ChartColor(rawValue: h.ortalamaHex), lineWidth: .one, lineStyle: .dashed,
                    lineVisible: true, axisLabelVisible: false, title: h.ortalamaBaslik))
            }
        }

        /// Ölçek bir sonraki çizimde oturur (LWC `requestAnimationFrame`) — bant
        /// katmanı sorusu o kareden sonra gelsin diye bir runloop turu ertelenir.
        private func olcegiBildir() {
            guard let olcekDegisti else { return }
            DispatchQueue.main.async { olcekDegisti() }
        }

        func lightweightCharts(_ lightweightCharts: LightweightCharts, didFailLoadWithError error: Error) {
            // Sessiz kalmaz: çağıran alanına satır basar (G3).
            DispatchQueue.main.async { [cizimHatasi] in cizimHatasi?() }
        }
    }
}

#if DEBUG
/// X208 perf (yalnız DEBUG · `-sk_x208_kopru`): dakikada eksen biçimleyici yazımı (`applyOptions(localization)`), gizleme ölçümü
/// (iki köprü turu) ve canlı tik sayısı; `updateLast`in ana thread süresi. Birleşik günlüğe basar (`log show`).
enum SKEksenKopruOlcumu {
    nonisolated(unsafe) static var yazim = 0, olcum = 0, tik = 0
    nonisolated(unsafe) static var sure: Double = 0
    nonisolated(unsafe) private static var basladi = false
    static func basla() {
        guard !basladi, ProcessInfo.processInfo.arguments.contains("-sk_x208_kopru") else { return }
        basladi = true
        Task { @MainActor in
            while true {
                let (y, o, k, s) = (yazim, olcum, tik, sure)
                let t0 = Date()
                try? await Task.sleep(for: .seconds(60))
                let dt = Date().timeIntervalSince(t0)
                NSLog("%@", String(format: "SKX208-KOPRU dk %.0f sn · yazim %d · olcum %d · tik %d · updateLast ana %.3f ms (%%%.4f)",
                                   dt, yazim - y, olcum - o, tik - k, (sure - s) * 1000, (sure - s) / dt * 100))
            }
        }
    }
}
#endif

// MARK: - Eksen biçimleyicisi (K6 · I-K6-3)

// EKSEN-JS-SAF:BAS
// ⚠ Bu blok (BAS…SON) YALNIZ Foundation + `SKParaDili` / `SKSanalDolar`
// kullanır: N6 (`tools/numbers/eksen_js_guard.py`) onu kesip `swiftc` ile
// derler ve ürettiği JS'i `jsc`de (WKWebView'in motoru) Server vektörlerine
// karşı koşar. LightweightCharts türü bu bloğa girmez.
/// Grafik ekseninin TEK biçimleyicisi (K6 notu §3.2 · K6-a/b/c): JS metni,
/// WKWebView içinde KÖPRÜSÜZ koşar (`.closure` her etikette `prompt` köprüsü
/// kurar → perf, K6-c). `$` yok (eksen ölçektir, K6-a); ayraç uygulamanın
/// dilinden; hane grafik başına sabit (K6-b). Kural `SKSayi.eksen` ile aynı:
/// `toFixed` = KESİN değer, tam yarım yukarı; eksi ASCII; sıfıra yuvarlanan
/// negatif işaretsiz.
enum SKEksenJS {
    /// RN `src/sk/sayi/sayi.ts › EKSEN_JS` ile BAYT AYNI (üç istemci tek metin).
    /// `(n, hane, binlik, ondalık) → metin`.
    static let govde = #"function(n,h,b,o){if(!isFinite(n))return '—';var s=Math.abs(n).toFixed(h).split('.');var k=s[1]||'';var z=/^0*$/.test(s[0]+k);return (n<0&&!z?'-':'')+s[0].replace(/\B(?=(\d{3})+(?!\d))/g,b)+(k?o+k:'');}"#

    /// Grafiğin hanesi: son kapanışın `fiyatBasamagi`si (KARAR 52 i, tek hane
    /// tablosu). Veri yokken 2.
    static func hane(sonKapanis: Double?) -> Int {
        guard let f = sonKapanis, f.isFinite else { return 2 }
        return SKSanalDolar.fiyatBasamagi(f)
    }

    /// `localization.priceFormatter`a gömülen işlev ifadesi: `p → metin`. `gizle` boşken metin bugünküyle bayt aynı.
    static func bicimleyici(hane: Int, dil: SKParaDili, gizle: Gizle = .bos) -> String {
        let ayrac = "'\(dil.binlik)','\(dil.ondalik)'"
        guard !gizle.merkezler.isEmpty, gizle.oran > 0, gizle.oran.isFinite else {
            return "(function(E,h,b,o){return function(p){return E(p,h,b,o);};})(\(govde),\(hane),\(ayrac))"
        }
        let g = gizle.merkezler.map { "\($0)" }.joined(separator: ",")
        return "(function(E,h,b,o,G,r){return function(p){if(Number(p.toPrecision(4))===p){for(var i=0;i<G.length;i++){"
            + "if(p!==G[i]&&Math.abs(p-G[i])<G[i]*r)return '';}}return E(p,h,b,o);};})"
            + "(\(govde),\(hane),\(ayrac),[\(g)],\(gizle.oran))"
    }

    /// X102 (P17 iniş kusuru · fiyat çizgisi etiketi rolü): eksenin YUVARLAK sayısı (≤ 4 anlamlı basamak, LWC adımı) bir fiyat
    /// çizgisi etiketinin arkasına düşerse boş yazılır; çizginin kendi etiketi (`p === merkez`) ve yuvarlak olmayan değerler
    /// (canlı fiyat, artı imleci) aynen. `oran` = etiket yüksekliğinin fiyat karşılığı / fiyat (log ölçekte fiyattan bağımsız).
    struct Gizle: Equatable {
        let merkezler: [Double]
        let oran: Double
        static let bos = Gizle(merkezler: [], oran: 0)
    }

    /// Etiket yüksekliği (pt): fiyat çizgisi etiketi + eksen sayısının yarısı; bu kadar yakın yuvarlak sayı gizlenir.
    static let etiketPayi: Double = 18

    /// X208: biçimleyicinin yuvarlak sayı sınaması (`Number(p.toPrecision(4))===p`) Swift'te; ≤ 4 anlamlı basamak.
    static func yuvarlakMi(_ p: Double) -> Bool {
        guard p.isFinite else { return false }
        return Double(String(format: "%.3e", p)) == p
    }

    /// X208: `merkez` (canlı fiyat) için biçimleyicinin GİZLEDİĞİ yuvarlak sayılar (`p ≠ merkez`, `|p − merkez| < merkez·oran`),
    /// küçükten büyüğe. Kümede yer alacak değerler ondalık sabitin ayrıştırılmış hâli (n / 10^k) — LWC'nin yuvarlak tik değeriyle
    /// aynı `Double`. `nil`: sayılamaz (oran / merkez geçersiz ya da aday çok) → çağıran her değişimde yazar.
    static func gizliYuvarlaklar(merkez L: Double, oran r: Double) -> [Double]? {
        guard L > 0, L.isFinite, r > 0, r.isFinite, r < 1 else { return nil }
        let alt = L * (1 - r), ust = L * (1 + r)
        let us = floor(log10(alt)) - 3
        let adim = pow(10, us)
        let n0 = ceil(alt / adim), n1 = floor(ust / adim)
        guard n1 >= n0, n1 - n0 <= 4000 else { return n1 < n0 ? [] : nil }
        var sonuc: [Double] = []
        var n = n0
        while n <= n1 {
            let p = us >= 0 ? n * adim : n / pow(10, -us)
            if p != L, abs(p - L) < L * r, yuvarlakMi(p) { sonuc.append(p) }
            n += 1
        }
        return sonuc
    }

    /// X208: canlı fiyat merkezi biçimleyiciye yeniden yazılır mı? Yalnız gizlenen yuvarlak sayı kümesi değişince — her tikte
    /// değil. Canlı etiket asla boş kalmaz: yeni fiyat yuvarlak ve eski merkezin bandındaysa eski kümede VAR, yeni kümede
    /// (kendisi hariç) YOK → küme değişti → yazılır (nöbet X208 vektörü 68203,17 → 68200,00).
    static func canliYenidenYazilir(yazili: Double?, yeni: Double, oran: Double) -> Bool {
        guard let y = yazili else { return true }
        if y == yeni { return false }
        guard let a = gizliYuvarlaklar(merkez: y, oran: oran),
              let b = gizliYuvarlaklar(merkez: yeni, oran: oran) else { return true }
        return a != b
    }

    /// Ölçülen oran yukarı yuvarlanır (4 anlamlı basamak): ölçek titreşiminde biçimleyici yeniden yazılmaz.
    static func gizle(merkezler: [Double], c: Double, p2: Double) -> Gizle {
        guard c > 0, p2.isFinite, !merkezler.isEmpty else { return .bos }
        let r = abs(p2 - c) / c
        guard r > 0, r.isFinite else { return .bos }
        let k = pow(10, floor(log10(r)) - 3)
        let sirali = merkezler.sorted()
        let yigin = yiginBoyu(sirali, birim: r * c)
        let rr = r * (1 + Double(yigin - 1) / 2)
        return Gizle(merkezler: sirali, oran: (rr / k).rounded(.up) * k)
    }

    /// X537: LWC üst üste binen eksen etiketlerini yerinden iter; n etiketli yığın gerçek çizgilerinden (n−1)/2 etiket payı
    /// daha geniş durur → gizleme yarıçapı (1 + (n−1)/2) × tek etiket. `birim` = bir etiket payının fiyat karşılığı;
    /// ardışık aralığı `birim`den kısa merkezler aynı yığındır. En büyük yığının boyu (≥ 1) döner.
    static func yiginBoyu(_ sirali: [Double], birim: Double) -> Int {
        guard birim > 0, birim.isFinite, !sirali.isEmpty else { return 1 }
        var en = 1, simdi = 1
        for i in 1..<max(sirali.count, 1) where i < sirali.count {
            simdi = sirali[i] - sirali[i - 1] < birim ? simdi + 1 : 1
            en = max(en, simdi)
        }
        return en
    }

    /// Zaman ekseni ve tarih etiketi yereli — uygulama dilinden, cihazdan değil.
    static func yerel(_ dil: SKParaDili) -> String { dil == .tr ? "tr-TR" : "en-US" }

    /// Ölçeğin en küçük adımı: `10^-hane`.
    static func enKucukAdim(hane: Int) -> Double { pow(10, -Double(hane)) }
}
// EKSEN-JS-SAF:SON

extension SKEksenJS {
    static func yerellestirme(hane: Int, dil: SKParaDili, gizle: Gizle = .bos) -> LocalizationOptions {
        LocalizationOptions(locale: yerel(dil), priceFormatter: .javaScript(bicimleyici(hane: hane, dil: dil, gizle: gizle)))
    }

    /// X248 (S1, TF 2017 elle deneme 01 · 04 · 07): zaman ekseninde en soldaki etiket kenarda kesiliyordu («13:00» →
    /// «3:00»). Kök: LWC 4.0 uç etiketi ölçüp içeri kaydırır ama YALNIZ ilk / son VERİ mumunun yakınında (`marks()`:
    /// `uu = fixLeftEdge && tik ≤ ilk_indeks + n || fixRightEdge && tik ≥ son_indeks − n`; `J_()` = 0). X231 görünümü
    /// (`setVisibleLogicalRange(count − 60 …)`) ve her kaydırma ilk mumu ekranın dışına alır → kenardaki etiket ortalanıp
    /// tuval kenarında kırpılır. Paketin bu davranışı kapatan seçeneği yok, biçimleyici zaman damgasıyla önbelleklenir
    /// (konuma göre karar veremez). Çözüm çizim anında: ORTALI metin (LWC'de yalnız zaman ekseni etiketleri; filigran
    /// kullanılmıyor) tuvale 1 pt payla TAM sığmıyorsa hiç çizilmez; LWC'nin içeri kaydırdığı uç etiket sığar, çizilir.
    /// Sayfa başına bir kez kurulur (bayrak), biçimleyici `null` döner = LWC'nin kendi zaman biçimi (yerel aynen).
    /// Çağrı başına ek iş: bir `measureText` (yalnız ortalı metinde); zamanlayıcı yok, köprü çağrısı yok.
    static let tamEtiket = "(function(){var C=CanvasRenderingContext2D.prototype;if(!C.skTamEtiket){var y=C.fillText;"
        + "C.fillText=function(s,x){if(this.textAlign==='center'){var T=this.getTransform(),k=T.a||1,"
        + "w=this.measureText(s).width,l=x-w/2+T.e/k,r=x+w/2+T.e/k;if(l<-1||r>this.canvas.width/k+1)return;}"
        + "return y.apply(this,arguments);};C.skTamEtiket=1;}return function(){return null;};})()"

    /// X255 (3): kaydırma sırasında gizleme bandı ölçümünün en sık aralığı (sn). 50 ms ≈ 6 kare: sürüklerken saniyede en çok
    /// 20 ölçüm (her biri 2 köprü çağrısı), durunca son ölçüm en geç 50 ms sonra.
    static let kaydirmaOlcumAraligi: Double = 0.05

    /// X255 (orkestra kararı): fiyat ölçeği yalnız Pro «Tümü»de (`ALL`) logaritmik; öteki her aralık doğrusal.
    static func logaritmikMi(aralik: String) -> Bool { aralik == "ALL" }

    /// X248 (S2): seri boşken eksen sayısı yok (eski coinin ölçeği ekranda kalmaz).
    static let bosBicimleyici = "(function(){return function(){return '';};})()"

    static func fiyatBicimi(hane: Int) -> PriceFormat {
        .builtIn(BuiltInPriceFormat(type: .price, precision: Double(hane), minMove: enKucukAdim(hane: hane)))
    }
}

// MARK: - Fiyat çizgisi (M1-D)

/// Grafikte yatay fiyat çizgisi. Renk hex'i TEMADAN gelir (`SKTemaHex`), ham
/// hex yazılmaz; stil ⓘ `terminal.chart` metniyle aynı: ENTRY düz · LIQ + TP
/// kesik · SL + TRAIL noktalı (mimari notu §2).
/// P04 sürükle-çiz (Blok 531): grafikteki dikey konum → fiyat. Dönüşüm grafik
/// motorunun ölçeğidir (LWC `coordinateToPrice`); seri henüz yoksa ya da konum
/// fiyat alanının dışındaysa `nil` — çağıran istek atmaz.
final class SKGrafikCevirici {
    fileprivate weak var coordinator: TradingChart.Coordinator?

    #if DEBUG
    /// Brif 545 · K1 ölçümü: köprü çağrısı sayacı (yalnız DEBUG; `SKTrainGrafigi` `-sk_545_kopru_olcum` ile basar).
    @MainActor static var kopruSayaci = 0
    #endif

    @MainActor
    func fiyat(_ y: CGFloat) async -> Double? {
        guard let seri = coordinator?.anaSeri else { return nil }
        #if DEBUG
        Self.kopruSayaci += 1
        #endif
        // JS köprüsünün tamamlayıcısı dışarıdan çağrılır → tek atış (ikinci resume fatal).
        return await withCheckedContinuation { (c: CheckedContinuation<Double?, Never>) in
            let devam = TekAtisDevami(c)
            seri.coordinateToPrice(coordinate: Double(y)) { _ = devam.dondur($0) }
        }
    }

    /// Blok 544 · bant katmanı: fiyat → dikey konum (LWC `priceToCoordinate`,
    /// aynı ölçek). Seri yoksa ya da fiyat ölçekte değilse `nil`.
    @MainActor
    func y(_ fiyat: Double) async -> CGFloat? {
        guard let seri = coordinator?.anaSeri else { return nil }
        #if DEBUG
        Self.kopruSayaci += 1
        #endif
        let k: Double? = await withCheckedContinuation { (c: CheckedContinuation<Double?, Never>) in
            let devam = TekAtisDevami(c)
            seri.priceToCoordinate(price: fiyat) { _ = devam.dondur($0) }
        }
        return k.map { CGFloat($0) }
    }

    /// Blok 544 · bant katmanı: sağ fiyat ekseninin genişliği (dolgu eksene taşmaz).
    @MainActor
    func eksenGenisligi() async -> CGFloat? {
        guard let chart = coordinator?.chartRef else { return nil }
        #if DEBUG
        Self.kopruSayaci += 1
        #endif
        let g: Double? = await withCheckedContinuation { (c: CheckedContinuation<Double?, Never>) in
            let devam = TekAtisDevami(c)
            chart.priceScale(priceScaleId: TradingChart.Coordinator.jsDizesi(TradingChart.Coordinator.sagOlcek))
                .width { _ = devam.dondur($0) }
        }
        return g.map { CGFloat($0) }
    }

    /// Brif 545 · 544 denetimi K1: birden çok fiyatın dikey konumu TOPLU — tik başına bant başına 2 köprü çağrısı
    /// yerine yalnız en düşük ve en yüksek fiyat motordan sorulur (≤ 2 çağrı), aradakiler aynı ölçeğin içinden:
    /// fiyat ekseni DOĞRUSAL (`rightPriceScale.mode: .normal`, yukarıda; X255) → y, fiyatın doğrusal işlevi
    /// (`SKTrainGrafikSunum.dogrusalAra`). Seri yoksa ya da bir uç ölçülemezse hepsi `nil`. Paket JS'i dışarı açmadığı
    /// için (jsName/evaluate iç) tek `evaluateJavaScript` mümkün değil; sayı sabit 2'ye iner.
    @MainActor
    func yler(_ fiyatlar: [Double]) async -> [CGFloat?] {
        let gecerli = fiyatlar.filter { $0.isFinite && $0 > 0 }
        guard let lo = gecerli.min(), let hi = gecerli.max() else { return fiyatlar.map { _ in nil } }
        guard let yLo = await y(lo) else { return fiyatlar.map { _ in nil } }
        let yHi: CGFloat? = hi == lo ? yLo : await y(hi)
        guard let yHi else { return fiyatlar.map { _ in nil } }
        return fiyatlar.map { p in
            // X255: ölçek kipine göre (log yalnız Pro «Tümü»; Train hep doğrusal).
            (coordinator?.olcekLog == true
                ? SKTrainGrafikSunum.logAra(p, lo: lo, yLo: Double(yLo), hi: hi, yHi: Double(yHi))
                : SKTrainGrafikSunum.dogrusalAra(p, lo: lo, yLo: Double(yLo), hi: hi, yHi: Double(yHi))).map { CGFloat($0) }
        }
    }

    /// Brif 545 (P04 değme noktası) · 546 aynı imza: zaman (UTC sn) → yatay konum (LWC `timeToCoordinate`, mum
    /// serisinin zaman ekseni; `tzOffset` mumlarla aynı). Zaman bir mumun açılışı olmalı; ölçekte yoksa `nil`.
    @MainActor
    func x(zamanSn: TimeInterval) async -> CGFloat? {
        guard let chart = coordinator?.chartRef, coordinator?.anaSeri != nil else { return nil }
        let k: Double? = await withCheckedContinuation { (c: CheckedContinuation<Double?, Never>) in
            let devam = TekAtisDevami(c)
            chart.timeScale().timeToCoordinate(time: .utc(timestamp: zamanSn + tzOffset)) { _ = devam.dondur($0) }
        }
        return k.map { CGFloat($0) }
    }
}

struct SKFiyatCizgisi: Equatable {
    enum Stil: Equatable { case duz, kesik, noktali }

    let id: String
    let fiyat: Double
    let renkHex: String
    let stil: Stil
    let baslik: String
    /// Sağ eksen fiyat etiketi. Dar aralıkta üst üste binen çizgiler etiketsiz çizilebilir (P17 bant alt kenarı); varsayılan açık.
    var eksenEtiketi = true
    /// X269: çizgi otomatik ölçeğe (544-b kapsaması) girer mi. Açık POZİSYON çizgileri (ENTRY · LIQ · TP · SL ·
    /// TRAIL — Terminal · Arena Düello / Royale · LSA) `false`: prototip `PriceChart.tsx` `createPriceLine`ı ölçeğe
    /// katmaz (LWC ölçeği yalnız mumların düşük/yüksek'i); 1,0× LIQ ölçeği açıp mumları düz çizgiye ezmesin.
    /// Aralık dışındaki çizgi prototipteki gibi GİZLİ kalır (LWC: y bölme dışı → çizgi kırpılır, etiket yalnız
    /// kenara yarım taşıyorsa yaslanır). Train çizgileri ve emir formu önizlemesi 544-b'deki gibi kapsanır.
    var olcegeGirer = true
    /// X287 (TF 2017 B108 karesi): emir formu önizlemesinin GEÇERLİ tarafı — sunucu `terminal.rules.ts` `tetikSorunu`
    /// (TP long'da fiyatın ÜSTÜ, short'ta ALTI; SL tersi). Yanlış taraftaki önizleme (sunucunun reddedeceği değer, ör.
    /// LONG'da TP «1») ölçeğe GİRMEZ: pozisyon çizgisi gibi çizilir, aralık dışındaysa kırpılır (prototip
    /// `createPriceLine`); 1 dolara uzanan ölçek mumları düz çizgiye ezmez. Karar `SKFiyatGrafigi` içinde, canlı fiyata
    /// göre (`SKFiyatGrafikSunum.olcegeGirer`). `nil` = kural yok (bugünkü davranış: Train · pozisyon · Arena · LSA).
    var gecerliTaraf: SKFiyatGrafikSunum.Taraf? = nil

    var secenekler: PriceLineOptions {
        PriceLineOptions(id: id, price: fiyat, color: ChartColor(rawValue: renkHex), lineWidth: .one,
                         lineStyle: stil == .duz ? .solid : (stil == .kesik ? .dashed : .dotted),
                         lineVisible: true, axisLabelVisible: eksenEtiketi, title: baslik)
    }
}

// MARK: - Ölçek kapsamı (544-b)

// OLCEK-KAPSAM-SAF:BAS
// ⚠ Bu blok (BAS…SON) YALNIZ Swift standart kütüphanesini kullanır:
// `tools/numbers/olcek_kapsam_544b_guard.py` onu kesip `swiftc` ile derler ve
// ürettiği JS'i `jsc`de (WKWebView'in motoru) sahte taban ölçeğine karşı koşar.
/// Fiyat çizgilerini otomatik ölçeğe katan LWC `autoscaleInfoProvider` metni.
enum SKOlcekKapsami {
    /// Çizgilerin aralığı; sonlu ve pozitif fiyat yoksa `nil` (log ölçek 0/eksi taşımaz).
    static func aralik(_ fiyatlar: [Double]) -> (alt: Double, ust: Double)? {
        let gecerli = fiyatlar.filter { $0.isFinite && $0 > 0 }
        guard let alt = gecerli.min(), let ust = gecerli.max() else { return nil }
        return (alt, ust)
    }

    /// X269: eksen gizleme oranının ölçüldüğü fiyat (`eksenGizlemeyiOlc`). Ölçeğe giren merkezlerin (canlı fiyat +
    /// `olcegeGirer` çizgiler) en küçüğü; yalnız ölçek dışı çizgi varsa onların en küçüğü; geçerli fiyat yoksa `nil`.
    /// Ölçek dışı çizgi ekran dışında olabilir (1,0× LIQ): oranı onda ölçmek görünür sayıları toptan gizler.
    static func olcumMerkezi(olcekte: [Double], olcekDisi: [Double]) -> Double? {
        let gecerli: ([Double]) -> [Double] = { $0.filter { $0.isFinite && $0 > 0 } }
        return gecerli(olcekte).min() ?? gecerli(olcekDisi).min()
    }

    /// Tabanı değiştirmeyen işlev (çizgiler kalkınca).
    static let ozdes = "function(b){return b();}"

    /// Taban ölçeği (seri verisi) çizgilerin aralığıyla genişler; kenar payı korunur;
    /// taban `null` (görünür veri yok) ise `null` kalır.
    // i18n:[K-BLOK] — OYUNCU METNİ DEĞİL: döndürülen dize WKWebView'de koşan JS
    // işlevidir (`rgba` mührüyle aynı gerekçe). strings_doctor C13 enterpolasyonlu
    // satırı nesir sayıyordu (ölçüldü 10-31, +2); çevrilirse ölçek BOZULUR.
    static func betik(_ aralik: (alt: Double, ust: Double)?) -> String {
        guard let aralik else { return ozdes }
        return "function(b){var r=b();if(r===null||!r.priceRange)return r;"
            + "r.priceRange.minValue=Math.min(r.priceRange.minValue,\(aralik.alt));"
            + "r.priceRange.maxValue=Math.max(r.priceRange.maxValue,\(aralik.ust));return r;}"
    }
}
// OLCEK-KAPSAM-SAF:SON

// MARK: - X255 görünür aralık temsilcisi

extension TradingChart.Coordinator: TimeScaleDelegate {
    func didVisibleLogicalRangeChange(onTimeScale timeScale: TimeScaleApi, parameters: LogicalRange?) { gorunurAralikDegisti(parameters) }
    func didVisibleTimeRangeChange(onTimeScale timeScale: TimeScaleApi, parameters: TimeRange?) {}
    func didReceiveTimeScaleSizeChangeWithParameters(onTimeScale timeScale: TimeScaleApi, parameters: SKLWCDikdortgen?) {}
}
