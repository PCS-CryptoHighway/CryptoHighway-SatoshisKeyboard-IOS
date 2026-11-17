//
//  MarketViewModel.swift — Dumb Client
//  CryptoHighway
//
//  Tüm fiyat verisi backend proxy üzerinden gelir.
//  iOS hiçbir dış API'ye direkt bağlanmaz.
//

import Combine
import Foundation

@MainActor
final class MarketViewModel: ObservableObject {
    @Published var candles: [Candle] = []
    @Published var isLoading = false
    @Published var lastError: String?

    @Published var allTickers: [Ticker24h] = []
    @Published var isLoadingTickers = false

    @Published var lastPrice: Double = 0
    @Published var dayChange: Double = 0
    @Published var dayChangePct: Double = 0
    /// 24s değişim yüzdesi sunucudan GELDİ mi (K6 · I-K6-9). `dayChangePct`in
    /// `0`ı hem "değişmedi" hem "bilinmiyor" demekti; Pro BTC satırı ticker
    /// gelmeden `+0.00%` basıyordu (uydurma sıfır). Bilinmiyorsa `—`.
    @Published var dayChangeBilinen = false
    /// X346: sunucu kaydı yüzdeyi verdi mi (`loadTickerStats`). `dayChangeBilinen` = bu ya da referans + canlıdan türeme
    /// (`SK24SaatDegisim.bilinen`) — depodaki Binance açılışıyla türeyen yüzde de gerçektir (arama satırıyla tek sayı).
    private var tickerYuzdeGeldi = false
    /// X353: sunucu kaydı TUTARI verdi mi. Yüzdeyle aynı kural, ayrı alan: `dayChange`in 0'ı da «bilinmiyor» olabilir
    /// (yüzde depodan alınmışken tutar yoktur) — `CoinValue` tutarı `dayChangeTutarBilinen` kapısından okur.
    private var tickerTutarGeldi = false
    /// X350 (b): başlığın kendi yüzdesi yokken (isteği sürüyor / düştü) ve Binance açılışı da yokken depodan alınan yüzde =
    /// arama satırının bastığı sayı (`PriceStore.tickers[…].changePercent`). Kendi yanıtı ya da açılış gelince `nil`.
    private var depodanYuzde: Double?
    /// X346 (KARAR 163 c+d): okuyucuların tek kapısı — bilinmiyorsa `nil` (başlık / istatistik kartı «—», renksiz).
    var dayChangePctBilinen: Double? { dayChangeBilinen ? dayChangePct : nil }
    /// X353: tutarın kapısı — referans + canlıdan türüyorsa ya da sunucu tutarı verdiyse sayı, değilse `nil` («—» soluk).
    var dayChangeTutarBilinen: Double? {
        SK24SaatDegisim.bilinen(referans: gun24Referans, canli: lastPrice, gelenYuzdeVar: tickerTutarGeldi) ? dayChange : nil
    }
    /// X306: 24 saat önceki fiyat (aynı `/market/tickers` kaydından: `currentPrice − priceChange24h`). Varken
    /// `dayChange`/`dayChangePct` her canlı tikte ondan türer (`SK24SaatDegisim`); yokken ticker sayıları aynen.
    private var gun24Referans: Double?
    /// X350: başlığın kendi son ticker kaydından CoinGecko referansı (`currentPrice − priceChange24h`); Binance açılışı yokken
    /// `loadTickerStats` referansı bundan kurar (K163 d). Sembol değişince `nil`. X358: depo açılışı bırakınca KULLANILMAZ
    /// (son `start`tan beri yaşlanır; satır depodaki yüzdeyi basar → `bayatAcilisiBirak`).
    private var cgReferans: Double?
    /// K163 (c): referans Binance açılışından mı (`open24h`) — CoinDetail istatistik kartının 24 sa'si de o zaman aynı sayıyı basar.
    @Published private(set) var gun24Binance = false
    @Published var day24High: Double = 0
    @Published var day24Low: Double = 0
    @Published var day24Vol: Double = 0
    /// X227: Pro sembolünün depodaki fiyatı coin eşiği içinde mi (rozet LIVE'ın tek kapısı) ve depoda taze sembol
    /// var mı (Server akışı yaşıyor). Yalnız DEĞİŞİNCE yayınlanır (1 sn denetim + depo yazımı) — kare başına yayın yok.
    @Published private(set) var fiyatTaze = false
    @Published private(set) var akisCanli = false
    /// X272 (KARAR 97, X267 emsali): grafiğe bu yüklemede (son `candles` yazımı) canlı tik uygulandı mı. Yanıtın son noktası
    /// sunucu geçmişidir (yaşı bilinmez); başlık canlı fiyatı söylerken grafiğin son değer etiketi o eski kapanışı parlak
    /// yazıyordu (1G 64.312,21 ↔ 64.376,41). `false` iken `TradingChart` son değeri SOLUK yazar; ilk tik uygulanınca veri
    /// renginde. Yalnız değişince yayınlanır (yükleme + ilk tik); yeni zamanlayıcı / yoklama yok.
    @Published private(set) var canliTikUygulandi = false

    private var symbol: String = "BTC"
    /// X358 tur 13 delta D1 — modelin şu anki sembolü (salt okunur; Piyasa dönüşte kendi sembolüyle karşılaştırır).
    var sembol: String { symbol }
    private var interval: String = "1D"
    private var isStarted = false
    /// X321 · Y1 (TF 2017 son doğrulama, `tr/04b`) — grafik isteğinin sırası. Yalnız SON `start`ın yanıtı uygulanır:
    /// eski koruma yalnız sembole bakıyordu; 1GÜN'den hemen Tümü'ye geçince geç gelen 1D yanıtı (sunucu 267 ms,
    /// ALL önbellekten 1 ms — 11-16 00:44:19 günlüğü) Tümü'nün mumlarını eziyordu, çip «Tümü», grafik 1 gün.
    private var grafikIstekNo = 0
    /// X354 (TF 2017 doğrulama 0be0d890 · Y1) — SON grafik isteğinin sahibi (`start(sahip:)`; `nil` = sahipsiz, ör.
    /// `MarketChartSection`). Mumlar ortaktır: Fun › Piyasa açıkken Pro'ya gidip dönünce Piyasa'nın bölümü yeniden
    /// `start` diyor, ardından Pro'nun `onDisappear` → `stop`u o YENİ isteği kesiyordu (istek hiç gitmedi, çark kaldı).
    /// `stop(sahip:)` yalnız son istek kendisininse keser.
    private var grafikSahibi: String?
    /// X372 — uçmakta olan SON grafik isteği (numara · sembol|aralık|sahip · an); bitince / kesilince `nil`.
    private var grafikUcusu: SKGrafikUcusu?
    /// X358 tur 13 § 1 — açılış yaşı yoklamasının görünürlük bayrağı (grafik isteğinden ayrı; `ekranGorunur`).
    private var yoklamaGorunurlugu = SKYoklamaGorunurlugu()
    /// 2026-05-07 — KRİTİK BUG FIX: önceden tek `cancellables` seti vardı;
    /// `stop()` `removeAll()` ile listener'ları (WS + PriceStore) da
    /// siliyordu. Singleton MarketViewModel ikinci kez init olmadığı için
    /// view geri açıldığında fiyat tazelenmiyordu. İki set ayrımı:
    ///   • `listenerCancellables` — init'te kurulan WS + PriceStore subscription'ları, ÖMÜR BOYU.
    ///   • `cancellables` — start()'taki HTTP fetch ve transient request'ler; stop() temizler.
    private var cancellables = Set<AnyCancellable>()
    private var listenerCancellables = Set<AnyCancellable>()

    init() {
        listenToLivePrices()
        listenToPriceStore()
        denetleTazelik()
    }

    /// X227: tazelik zamanla düşer (yeni yazım gelmese de). `SKTerminalTazelik.denetimMs` (1 sn) kadansında denetlenir;
    /// bayrak yalnız değişince yazılır.
    private func denetleTazelik() {
        PriceStore.shared.tazelikTiki
            .sink { [weak self] _ in
                self?.tazelikYaz()
                self?.acilisYasiniYokla()
            }
            .store(in: &listenerCancellables)
    }

    /// X350 — açılışın yaşı (1 sn kadansı; fiyat tikinde DEĞİL, yalnız ekran açıkken). Depo sınırı aşan kaydı bırakır ve
    /// gerekirse okutur (`PriceTickService.acilislariYokla`); bıraktıysa başlık da aynı anda bırakır.
    private func acilisYasiniYokla() {
        guard isStarted || yoklamaGorunurlugu.acik else { return }
        PriceTickService.shared.acilislariYokla()
        bayatAcilisiBirak()
    }

    /// X358 tur 13 § 1 — ekran görünürlüğü (Piyasa `onAppear` / `onDisappear`). Yoklama grafik isteğinden AYRI açılır:
    /// tembel listedeki grafik bölümü görünmeden dönülse de ekran görünürken açılışın yaşı yoklanır. Yalnız 1 sn saatinde
    /// okunur (fiyat tikinde değil); yayın yok. Açılınca bir kez hemen yoklar (dönüşte ilk saniyeyi beklemez).
    func ekranGorunur(_ ekran: String, _ gorunur: Bool) {
        if yoklamaGorunurlugu.yaz(ekran, gorunur: gorunur), gorunur { acilisYasiniYokla() }
    }

    /// X350 — depo, yaşı sınırı aşan Binance açılışını bıraktıysa başlık da bırakır: iki yüzey BİRLİKTE CoinGecko'ya
    /// (KARAR 163 d). X358 (denetim tur 10 delta 1): bırakınca başlık satırın okuduğu KAYDI okur — depodaki yüzde (son gelen
    /// CoinGecko yüzdesi, `PriceStore.yaslananlariBirak`), yoksa «—». Eskiden başlığın kendi CoinGecko referansı ÷ canlıya
    /// düşüyordu: o referans son `start`tan beri yaşlanır, satır ise son okumanın yüzdesini basar → 120 sn'de iki sayı.
    /// Yeni hâl saf işlevden (`SK24SaatDegisim.acilisBirakilinca`; nöbet swiftc altında koşar). Tutar bilinmez → «—».
    private func bayatAcilisiBirak() {
        guard gun24Binance, PriceStore.shared.gun24Acilis[symbol] == nil else { return }
        let b = SK24SaatDegisim.acilisBirakilinca(canli: lastPrice, depoYuzdesi: PriceStore.shared.tickers[symbol]?.changePercent)
        gun24Binance = false
        gun24Referans = b.referans
        tickerYuzdeGeldi = false
        tickerTutarGeldi = false
        depodanYuzde = b.depodanYuzde
        if dayChange != 0 { dayChange = 0 }
        if dayChangePct != (b.depodanYuzde ?? 0) { dayChangePct = b.depodanYuzde ?? 0 }
        degisimiCanliyaBagla()
    }

    private func tazelikYaz() {
        let simdi = Date().timeIntervalSince1970
        let t = PriceStore.shared.taze(symbol, simdi: simdi)
        let a = PriceStore.shared.akisCanli(simdi: simdi)
        if t != fiyatTaze { fiyatTaze = t }
        if a != akisCanli { akisCanli = a }
    }

    /// 2026-05-02 — PriceStore.$tickers observer. PriceTickService 500ms
    /// polling ile PriceStore güncellenir; bu observer son candle'ı PriceStore
    /// fiyatından besler. WS reliable çalışmadığında bile chart canlı kalır.
    /// Çift kayıt önleme: aynı `lastPrice`'a ikinci kez yazma yapılmaz.
    private func listenToPriceStore() {
        PriceStore.shared.$tickers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] tickers in
                guard let self, !self.symbol.isEmpty else { return }
                guard let data = tickers[self.symbol] else { return }
                // K163 (c): Binance açılışı her `/market/tickers` okumasında depoda tazelenir (`PriceTickService`) →
                // referans pencereyle kayar. X350: depo yaşlanan açılışı bıraktıysa başlık da bırakır (tek okuma, iki dal).
                if let acilis = PriceStore.shared.gun24Acilis[self.symbol] {
                    if acilis != self.gun24Referans {
                        self.gun24Referans = acilis
                        if !self.gun24Binance { self.gun24Binance = true }
                        self.degisimiCanliyaBagla()
                    }
                } else if self.gun24Binance {
                    self.bayatAcilisiBirak()
                }
                // X350 (b): başlığın kendi yüzdesi ve Binance açılışı yokken depodaki yüzde (arama satırının sayısı) aynen.
                if self.depodanYuzdeAl(data.changePercent) { self.degisimiCanliyaBagla() }
                let price = data.price
                guard price > 0, price != self.lastPrice else { return }

                self.lastPrice = price
                self.degisimiCanliyaBagla()
                self.applyTickToCandles(price: price)
                self.tazelikYaz()
            }
            .store(in: &listenerCancellables)
    }

    /// WebSocket'ten gelen canlı fiyat güncellemelerini dinle.
    /// 2026-05-02 — Anlık chart güncellemesi için son candle'ın close/high/low
    /// alanları da WS fiyatıyla yenilenir. TradingChart.updateLast(candle:)
    /// `candles.last != coordinator.lastCandle` farkını yakalayıp incremental
    /// render eder → kullanıcı saniyelik tick'leri grafikte görür.
    /// Backend `marketPriceUpdates` payload'u ~ saniyelik frekansta geliyor.
    private func listenToLivePrices() {
        RealTimeCenter.shared.service.marketPriceUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] prices in
                guard let self, !self.symbol.isEmpty else { return }
                guard let price = prices[self.symbol] else { return }
                guard price > 0, price != self.lastPrice else { return }

                self.lastPrice = price
                self.degisimiCanliyaBagla()
                self.applyTickToCandles(price: price)
            }
            .store(in: &listenerCancellables)
    }

    /// 2026-05-03 — Boundary-aware tick uygula.
    /// • Aynı interval slot içinde → son candle'ın close/high/low'unu güncelle
    /// • Yeni slot'a geçildiyse (örn. dakika başı) → yeni candle append
    /// Server (binance.service / coingecko.proxy.job) bu pattern'i Redis tarafında
    /// uyguluyor; iOS'un da WS tick geldiğinde aynı mantığı çalıştırması gerekir
    /// — yoksa chart son candle'da donar (yeni dakika nokta açılmaz).
    private func applyTickToCandles(price: Double) {
        let now = Date().timeIntervalSince1970
        let slotSize = self.slotSizeSeconds(for: self.interval)

        // CoinGecko interval'ları (1D / 7D / 1M / ALL) için yeni candle
        // mantığı yok — server statik chart döner, sadece son candle update.
        let candleAware = slotSize > 0

        guard let lastIndex = self.candles.indices.last else {
            // Chart hiç fetch edilmediyse no-op (initial load henüz tamam değil).
            return
        }
        let last = self.candles[lastIndex]
        // X272: son mum artık canlı tikten (yeni slot ya da son mumun kapanışı aşağıda yazılır).
        if !canliTikUygulandi { canliTikUygulandi = true }

        if candleAware {
            let currentSlot = floor(now / slotSize)
            let lastSlot = floor(last.openTime / slotSize)

            if currentSlot != lastSlot {
                // Yeni slot → yeni candle append. openTime slot başlangıcına hizalı.
                let newOpenTime = currentSlot * slotSize
                let newCandle = Candle(
                    openTime: newOpenTime,
                    open: price, high: price, low: price, close: price,
                    volume: 0, quoteVolume: 0,
                    closeTime: newOpenTime, takerBuyQuoteVolume: 0
                )
                self.candles.append(newCandle)
                return
            }
        }

        // Aynı slot (veya CoinGecko) → son candle update.
        self.candles[lastIndex] = Candle(
            openTime: last.openTime,
            open: last.open,
            high: max(last.high, price),
            low: last.low > 0 ? min(last.low, price) : price,
            close: price,
            volume: last.volume,
            quoteVolume: last.quoteVolume,
            closeTime: last.closeTime,
            takerBuyQuoteVolume: last.takerBuyQuoteVolume
        )
    }

    /// Interval'a göre slot boyutu (saniye). 0 → boundary mantığı yok.
    private func slotSizeSeconds(for interval: String) -> TimeInterval {
        switch interval {
        case "1s": return 30      // server 30s/500ms cadence — 30s slot anlamlı
        case "1m": return 60
        case "1h": return 3600
        default:   return 0       // 1D / 7D / 1M / ALL — CoinGecko statik
        }
    }

    /// Backend'den chart verisi al
    func start(
        symbol: String = "BTCUSDT",
        interval: String = "1D",
        forceRefresh: Bool = false,
        sahip: String? = nil
    ) {
        // BTCUSDT → BTC (X358 tur 13 delta: tek kural `SKPiyasaSembolu.temiz`, Piyasa'nın dönüş denetimi de onu okur)
        let cleanSymbol = SKPiyasaSembolu.temiz(symbol)
        // X372: aynı istek (sembol · aralık · sahip) uçarken ikinci `start` yeni istek atmaz (Piyasa dönüşü: ekranın
        // `onAppear`ı + grafik bölümünün `.task`ı aynı saniyede). Kural ve sınırları `SKGrafikIstekTekligi`.
        let ucusAnahtari = SKGrafikIstekTekligi.anahtar(sembol: cleanSymbol, aralik: interval, sahip: sahip)
        let simdi = Date().timeIntervalSince1970
        if SKGrafikIstekTekligi.ikinciMi(ucusta: grafikUcusu, sonNo: grafikIstekNo, anahtar: ucusAnahtari, simdi: simdi) { return }

        // X350: ekran açılırken depodaki açılışların yaşı denetlenir (ekran kapalıyken yaşlanan kayıt kullanılmaz).
        PriceTickService.shared.acilislariYokla()
        // X346 + X353: sembol değişince önceki coin'in hiçbir sayısı (24 sa alanları VE fiyat) yeni coin'in altında kalmaz.
        if self.symbol != cleanSymbol { self.semboleGec(cleanSymbol) }
        self.symbol = cleanSymbol
        self.interval = interval
        self.isStarted = true
        grafikIstekNo += 1
        grafikSahibi = sahip   // X354
        let istekNo = grafikIstekNo
        grafikUcusu = SKGrafikUcusu(no: istekNo, anahtar: ucusAnahtari, an: simdi)   // X372
        self.isLoading = true
        self.lastError = nil
        // 2026-05-03 — Symbol değiştiğinde candles'ı ANINDA temizle.
        // Aksi halde önceki coin'in candles'ı yeni response gelene kadar
        // chart'ta kalıyor, WS price tick'i son candle close'unu yeni
        // coin fiyatıyla overwrite ediyor (BTC 78000 → ETH 2324 → chart
        // Y-eksen 50–200000 logarithmic flicker).
        self.candles = []
        // X272: yeni yükleme — gelen geçmişin son noktası canlı değil, ilk tike dek etiket soluk.
        if canliTikUygulandi { canliTikUygulandi = false }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                MarketService.shared.getChart(symbol: cleanSymbol, interval: interval, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                // X321 · Y1 — eski isteğin bitişi yeni isteğin yükleniyor / hata hâlini yazmaz.
                guard let self, self.grafikIstekNo == istekNo else { return }
                self.grafikUcusu = nil   // X372: uçuş bitti (yanıt ya da hata) — aynı istek yeniden atılabilir
                self.isLoading = false
                if case .failure(let error) = completion {
                    self.lastError = error.localizedDescription
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                // X321 · Y1 — yalnız SON seçimin yanıtı uygulanır (aralık ya da sembol değiştiyse eski yanıt düşer).
                guard self.grafikIstekNo == istekNo else { return }
                // 2026-05-03 — Stale-response guard: kullanıcı hızlı coin
                // değiştirirse önceki request'in response'u sonra dönebilir.
                // Yanlış symbol'e ait candles array atanmasın diye self.symbol
                // değişti mi kontrol et.
                guard self.symbol == cleanSymbol else { return }
                // X272: yanıt son mumu ezer (kapanışı sunucu geçmişi) → etiket ilk canlı tike dek soluk.
                if self.canliTikUygulandi { self.canliTikUygulandi = false }
                // [[timestamp, price], ...] → Candle array
                self.candles = response.data.map { point in
                    let ts = point[0] / 1000.0
                    let price = point[1]
                    return Candle(
                        openTime: ts,
                        open: price, high: price, low: price, close: price,
                        volume: 0, quoteVolume: 0,
                        closeTime: ts, takerBuyQuoteVolume: 0
                    )
                }
                // X157: grafiğin son noktası yalnız HİÇ fiyat yokken (ilk boyama) yazar. WS tazeyken canlı fiyatı,
                // WS sessizken yedeğin (yoklama + 24 sa ticker, aynı kaynak) fiyatını ezip 20 sn'de bir iki kaynak
                // arasında sıçratıyordu (X157 simi: $69,077 ↔ $68,989).
                if let lastCandle = self.candles.last, self.lastPrice == 0 {
                    self.lastPrice = lastCandle.close
                    // KARAR 97 (Blok 258): grafiğin son noktası geçmiştir (en çok
                    // 2 saat, sunucu düzeltmesinden önce 31 saate dek) — canlı
                    // fiyat diye `PriceStore`a YAZILMAZ. Canlı fiyat yalnız WS
                    // tikinden ve 24 s ticker'dan gelir (aşağıda `loadTickerStats`).
                }
            }
            .store(in: &cancellables)

        // 24h ticker stats
        loadTickerStats(for: cleanSymbol)
    }

    /// X353 (4. denetim şartı, X346'nın devamı) — sembol değişimi. `lastPrice` eski coinde kalınca yeni coinin ticker yanıtı
    /// (referans) ilk fiyat tikinden önce gelirse yüzde ESKİ fiyat ÷ YENİ referanstan türüyor ve «bilinen» sayılıyordu
    /// (BTC → ETH binlerce yüzde, ETH → BTC ≈ −%96); depoda fiyatı olmayan coinde kalıcıydı (grafiğin son noktası da yalnız
    /// `lastPrice == 0` iken yazar). Artık önceki coinin 24 sa sayıları, ticker bayrakları, 24 sa uçları / hacmi ve FİYATI
    /// birlikte bırakılır. Yeni coinin fiyatı ve Binance açılışı depoda varsa (arama satırının okuduğu kayıt) hemen onlar
    /// alınır — başlık satırla aynı sayıyı ilk karede basar (KARAR 163: tek sayı); yoksa 0 / `nil` → «—».
    /// Yalnız sembol değişiminde koşar; değişmeyen alan yayınlanmaz, yeni `@Published` yok.
    private func semboleGec(_ yeni: String) {
        let depo = PriceStore.shared
        // Yeni hâl SAF işlevden (`SK24SaatDegisim.sembolGecisi`): girdisi yalnız yeni coinin depodaki kaydıdır — eski coinin
        // fiyatı / referansı imzada yok, sızamaz. Nöbet aynı işlevi swiftc altında koşar (`x350_acilis_yasi_guard`).
        let g = SK24SaatDegisim.sembolGecisi(depoFiyati: depo.tickers[yeni]?.price, depoAcilisi: depo.gun24Acilis[yeni],
                                             depoYuzdesi: depo.tickers[yeni]?.changePercent)
        tickerYuzdeGeldi = false
        tickerTutarGeldi = false
        cgReferans = nil
        depodanYuzde = g.depodanYuzde
        if dayChange != 0 { dayChange = 0 }
        if dayChangePct != (g.depodanYuzde ?? 0) { dayChangePct = g.depodanYuzde ?? 0 }
        if day24High != 0 { day24High = 0 }
        if day24Low != 0 { day24Low = 0 }
        if day24Vol != 0 { day24Vol = 0 }
        if lastPrice != g.fiyat { lastPrice = g.fiyat }
        gun24Referans = g.referans
        if gun24Binance != g.binance { gun24Binance = g.binance }
        degisimiCanliyaBagla()
    }

    /// X350 (b) — başlığın kendi yüzdesi yokken depodaki yüzdeyi «gelen yüzde» olarak alır; değiştiyse `true` (çağıran bağlar).
    /// Binance açılışı varken çağrılmaz sayılır (yüzde referanstan türer); başlığın kendi ticker yanıtı gelince o yazar.
    private func depodanYuzdeAl(_ yuzde: Double?) -> Bool {
        guard gun24Referans == nil, !tickerYuzdeGeldi, let yuzde, yuzde.isFinite, yuzde != depodanYuzde else { return false }
        depodanYuzde = yuzde
        if dayChangePct != yuzde { dayChangePct = yuzde }
        return true
    }

    /// X332 — ekran devri. Mumlar ortaktır (Pro ↔ Piyasa aynı `MarketViewModel`): Piyasa açılırken burada önceki
    /// ekranın mumları durur ve Piyasa'nın grafik bölümü ilk işinde (`MarketChartSection.task` → `start`) onları siler.
    /// Bölüm o mumlarla KURULURSA bir grafik (Swift Charts, ilk çizim 67–70 ms — `TF-2017-kanit/x332-hiz/OLCUM.md`)
    /// çizilip aynı turda sökülür. Devralan ekran bölümü kurmadan hemen önce bunu çağırır: hâl `start`ın ilk
    /// satırlarının aynısıdır (yükleniyor · hata yok · mum yok · önceki isteğin yanıtı düşer); isteği yine bölümün
    /// `start`ı atar. Yeni istek atmaz, sembol / aralık yazmaz; yalnız değişen alan yayınlanır.
    func grafigiDevret() {
        grafikIstekNo += 1
        if !isLoading { isLoading = true }
        if lastError != nil { lastError = nil }
        if !candles.isEmpty { candles = [] }
        if canliTikUygulandi { canliTikUygulandi = false }
        grafikSahibi = nil   // X354: devralan ekranın bölümü sahipsiz ister; önceki sahibin `stop`u bu hâli bozmaz
    }

    /// X354 — ekrandan çıkan ekranın kesmesi. Eskiden `nonisolated` + ertelenmiş `Task`: kesme, görünen ekranın o
    /// arada attığı isteği de siliyordu ve `isLoading` / `isLoadingTickers` havada kalıyordu (çark; `fetchAllTickers`
    /// kapısı bir daha açılmıyordu). Artık aynı turda ve yalnız son isteğin sahibiyse; kesilen isteğin bekleme
    /// bayrakları da iner (uçan istek kalmadı).
    func stop(sahip: String? = nil) {
        if let sahip, grafikSahibi != sahip { return }
        isStarted = false
        cancellables.removeAll()
        grafikUcusu = nil   // X372: kesilen isteğin bitişi gelmez — uçuş kaydı da düşer
        if isLoading { isLoading = false }
        if isLoadingTickers { isLoadingTickers = false }
    }

    func fetchAllTickers() {
        guard !isLoadingTickers else { return }
        isLoadingTickers = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                MarketService.shared.getTickers(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoadingTickers = false
            } receiveValue: { [weak self] response in
                self?.allTickers = response.data.map { ticker in
                    Ticker24h(
                        symbol: ticker.symbol + "USDT",
                        priceChange: String(ticker.priceChange24h ?? 0),
                        // X346: bilinmeyen yüzde "0" değil "" (→ `CryptoTickerRow` .nan → «—», renksiz).
                        priceChangePercent: ticker.priceChangePercentage24h.map { String($0) } ?? "",
                        // X232: CoinGecko fiyatı listeye taşınmaz — satır fiyatı depodan (WS / `/market/prices.olcum`), tazeyken.
                        lastPrice: "",
                        highPrice: String(ticker.high24h ?? 0),
                        lowPrice: String(ticker.low24h ?? 0),
                        // X352: bilinmeyen hacim "0" değil "" (→ `CryptoTickerRow` «—»; sıralamada sona düşer).
                        volume: ticker.totalVolume.map { String($0) } ?? "",
                        quoteVolume: ticker.totalVolume.map { String($0) } ?? ""
                    )
                }
            }
            .store(in: &cancellables)
    }

    /// X306: 24 sa değişim canlı fiyatla aynı anda değişir (referans aynı ticker kaydından; yoksa ticker sayıları aynen).
    private func degisimiCanliyaBagla() {
        let g = SK24SaatDegisim.goster(referans: gun24Referans, canli: lastPrice, gelenDegisim: dayChange, gelenYuzde: dayChangePct)
        if g.degisim != dayChange { dayChange = g.degisim }
        if g.yuzde != dayChangePct { dayChangePct = g.yuzde }
        let bilinen = SK24SaatDegisim.bilinen(referans: gun24Referans, canli: lastPrice, gelenYuzdeVar: tickerYuzdeGeldi || depodanYuzde != nil)
        if bilinen != dayChangeBilinen { dayChangeBilinen = bilinen }
    }

    private func loadTickerStats(for symbol: String) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                MarketService.shared.getTickers(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] response in
                guard let self else { return }
                // 2026-05-03 — Stale-response guard (start() ile aynı pattern):
                // hızlı coin değişiminde önceki ticker fetch eski coin'e ait
                // 24h stats'i yeni coin'in alanlarına yazmasın.
                guard self.symbol == symbol else { return }
                if let ticker = response.data.first(where: { $0.symbol == symbol }) {
                    // X227 (X163-S2): 24 sa ticker fiyatı (CoinGecko, sunucuda 30 sn önbellek, zaman damgasız) `lastPrice`'a
                    // ve depoya YAZILMAZ — yedek fiyat Server `/market/prices.olcum`dan (`PriceTickService`). 24 sa alanları
                    // yine yazılır (WS onları taşımaz).
                    self.dayChange = ticker.priceChange24h ?? 0
                    self.dayChangePct = ticker.priceChangePercentage24h ?? 0
                    self.tickerYuzdeGeldi = ticker.priceChangePercentage24h != nil   // X346: `dayChangeBilinen`ı `degisimiCanliyaBagla` yazar
                    self.tickerTutarGeldi = ticker.priceChange24h != nil
                    self.depodanYuzde = nil
                    // X350: bu yanıtta `open24h` yoksa (Server Binance'i en çok 1,5 sn bekler; geç kalan okumada alan YOK —
                    // `acilis24.ts`) depodaki son Binance açılışı geçerlidir: başlık ve arama satırı AYNI referansı okur.
                    // O da yoksa CoinGecko türetmesi (K163 d).
                    // Başlığın okuduğu yüzde + açılış depoya da yazılır (arama satırı aynı kaydı okur; fiyat yazılmaz — X227).
                    // Alansız yanıt, kaydı tazelenmesi gereken (hiç yok ya da bir tazeleme turundan eski) coin için bir kez daha okutur.
                    let tazelenmeli = ticker.binanceAcilis == nil && PriceStore.shared.acilisTazelenmeli(symbol)
                    if let pct = ticker.priceChangePercentage24h {
                        PriceStore.shared.applyYuzdeler([(symbol, pct, ticker.binanceAcilis, ticker.open24hAt),
                                                         (symbol + "USDT", pct, ticker.binanceAcilis, ticker.open24hAt)])
                    }
                    if tazelenmeli { PriceTickService.shared.acilisIcinYenidenOku() }
                    // Başlığın Binance referansı YALNIZ depodan (tek kaynak: taze yazıldı ya da yaş sınırı içinde tutuluyor);
                    // depoda yoksa CoinGecko türetmesi (K163 d). Depo kaydı bırakınca başlık da bırakır (`bayatAcilisiBirak`).
                    let binanceAcilis = PriceStore.shared.gun24Acilis[symbol]
                    let binance = binanceAcilis != nil
                    if self.gun24Binance != binance { self.gun24Binance = binance }
                    self.cgReferans = ticker.cgReferans
                    self.gun24Referans = binanceAcilis ?? self.cgReferans
                    self.degisimiCanliyaBagla()
                    self.day24High = ticker.high24h ?? 0
                    self.day24Low = ticker.low24h ?? 0
                    self.day24Vol = ticker.totalVolume ?? 0
                }
            }
            .store(in: &cancellables)
    }
}
