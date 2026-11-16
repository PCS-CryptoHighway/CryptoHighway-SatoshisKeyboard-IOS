//
//  CryptoView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI

struct CryptoView: View {
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var positionsVM: PositionsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter
    /// SK kökü bayrağı (A8) — Classic'te hep `false`.
    @Environment(\.skKabukIcinde) private var skKabukIcinde
    /// SK: üst çubuk + ray bu ekranın İLK ÇOCUĞU (gezinme #9 kalıcı çözüm):
    /// yapışkan sekme şeridi çubuk gidince saatin altına yapışır.
    @Environment(\.skCubukIcerikte) private var skCubukIcerikte
    /// SK "tepeye" kanalı (A4) — Classic'te hep 0, `onChange` koşmaz.
    @Environment(\.skTepeye) private var skTepeye
    /// ScrollView'un İLK çocuğu — gerçek tepe (A2).
    static let sayfaTepesi = "pro.sayfaTepesi"
    /// X60-C #3 — tepe işareti (1 pt) + ScrollView örtük yığın aralığı (8 pt). Ölçüldü, tahmin değil.
    static let tepeIsaretiPayi: CGFloat = 9
    @EnvironmentObject var realTimeVM: RealTimeViewModel
    @EnvironmentObject var authVM: AuthViewModel
    /// Bağlamsal tutorial — ilk Pro girişinde coachmark turu (sim-notice'tan sonra).
    @EnvironmentObject var coachmark: TutorialCoordinator
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel
    @StateObject private var orderVM = OrderViewModel()
    #if DEBUG || SK_K4_ABLATION
    // Blok 371 · Ö7-e ÖLÇÜM (`-sk_k4 kimlik`): kimlik başına doğum/ölüm. Yayını yok;
    // anahtar yoksa kayıt yok. Release'te derlenmez.
    @StateObject private var k4Ornek = SKK4Ornek("cryptoview")
    #endif
    // 2026-05-02 — Eski 3sn `priceTimer` kaldırıldı. Saliesine fiyat akışı
    // artık `PriceTickService` (500ms /market/prices polling, MainTabView
    // tarafından activeTab + PositionsViewModel openPositions driver'larıyla
    // kontrol edilir). Chart son-candle PriceStore.$tickers observer'ı
    // üzerinden MarketViewModel.listenToPriceStore'da senkronize.
    @State private var selectedCoin: String = "BTC"
    @State private var selectedInterval: String = "1D"
    @State private var selectedOption: String = "Positions"
    @State private var orderPlacedSheet: Bool = false
    @State private var showTradeSheet: Bool = false
    @State private var tradeIsShort: Bool = true
    @State private var showBarbellWarning: Bool = false
    @State private var showRealizeSheet: Bool = false
    @State private var showCoinSelectSheet: Bool = false
    // Apple 3.1.5(a) — Pro tab ilk açılışta tek seferlik simülasyon uyarısı.
    @AppStorage("proSimNoticeShown") private var proSimNoticeShown: Bool = false
    @State private var showSimNotice: Bool = false
    /// ═══ İLK DOKUNUŞ · Blok 263 (Ö1 emsali: `SKFiyatGrafigi`, sk-acilis-perf) ═══
    /// Pro dünyasına ilk dokunuş 533–595 ms takılıyordu (Blok 219 izi) ve ana
    /// thread o pencerenin yalnız %53–55'inde koşuyordu: `TradingChart.makeUIView`
    /// → `LightweightCharts.init` → `WKWebView.init` SENKRON ve ilk kuruluş
    /// turunun içindeydi. Grafik o turda kurulmaz: ilk kare 260 pt boş zemin
    /// (WKWebView zaten saydam doğar, HTML yüklenene dek hiçbir şey çizmez →
    /// piksel farkı yok), görünür olduğu turdan SONRAKİ turda takılır.
    /// Bayrak bir kez `true` olur ve geri dönmez: "KAPLAMA, DAL DEĞİL" notu
    /// korunur (interval/coin dokunuşunda web görünümü sökülmez).
    /// 🔒 Nöbet: tools/perf/ilk_dokunus_guard.py (Y6).
    @State private var proGrafikHazir = false
    /// X256 (TF 2017 öncesi) — Pro'nun süreçteki İLK açılışı tek turda kuruluyordu: 3/3 koşuda 371–386 ms
    /// Microhang (`TF-2017-kanit/akicilik-0ffbf1a5/OLCUM.md`). Ağaç KADEMELİ kurulur (263 Ö1 `proGrafikHazir`
    /// emsali, aynı bayrak deseni) ve kademeler arasında ana thread GERÇEKTEN boşa düşer (`SKBosta`):
    ///   0 kabuk (düz taban) + üst çubuk + ray (SK `SKCamCubuk` · Classic `HeaderView`) · 1 başlık + coin kartı +
    ///   fiyat kartı · 2 aksiyonlar + şeritler · 3 yaşayan ortam (`zeminHazir`) · 4 defter sekmesi + beyan (`altHazir`).
    /// X344 — chrome (üst çubuk + ray) kademelenmez: çubuk 1. kademedeyken Pro'nun süreçteki ilk açılışında çubuk +
    /// ray 3–6 kare (108–165 ms) YOK çiziliyordu (`TF-2017-kanit/x344-kare/OLCUM.md`; X333 `LFAGame` · `StreakHubView`
    /// emsali). Kademelenen yalnız İÇERİK.
    /// ÖLÇÜLDÜ (`X256-kare/deney3…7`): `DispatchQueue.main.async` atlamalı üç tur ARDIŞIK koşuyordu — kesintisiz
    /// meşgul aralık 375–445 ms (Instruments'ın saydığı takılma). İçerik ilk turdayken o tur 255–335 ms;
    /// yalnız kabukken 103–127 ms. Ürün ölçümü (`X256-kare/sonra3`): en uzun kesintisiz aralık 151–165 ms,
    /// Instruments Hangs tablosunda Pro açılışında satır yok (2/2 koşu). Görünüm aynı; yalnız ilk ≈ 0,15 sn
    /// düz taban. Sayaç ve bayraklar bir kez ilerler, geri dönmez (kaplama, dal değil).
    @State private var kademe = 0
    @State private var kademeBasladi = false
    @State private var zeminHazir = false
    @State private var altHazir = false
    private static let sonKademe = 4
    /// Bir kademe aç, kare ekrana gidip ana thread boşa düşünce sıradakini aç.
    private func kademeIlerlet() {
        guard kademe < Self.sonKademe else { return }
        SKBosta.calistir {
            kademe += 1
            if kademe == 3 { zeminHazir = true }
            if kademe == Self.sonKademe { altHazir = true }
            kademeIlerlet()
        }
    }
    // X60-C (548 çapraz #5) — İLK GÖRÜNÜŞ ÖLÇÜLERİ. SE'de sekme şeridi açılışta yüzen alt barın
    // altında kalıyordu. Grafik boyu artık sabit değil: "sayfa tepedeyken sekme şeridi alt barın
    // üstünde biter" kuralından türer. Ölçüler YALNIZ sayfa tepedeyken (dinlenmede) güncellenir:
    // kaydırırken grafik boyu oynamaz. Hepsi global (pt).
    // X124-i: kural SK kabuğunda da geçerli; orada hedef ACTION şeridinin alt kenarı ve sınır SK kapsülü.
    @State private var x60Dinlenmede = true
    @State private var x60GrafikUst: CGFloat = 0
    @State private var x60GrafikAlt: CGFloat = 0
    @State private var x60SeritAlt: CGFloat = 0
    /// X321 · P2 ölçümü (K'nın G19 yan bulgusu, `TF-2017-kanit/x321-kare/p2/sonra-tr-serit-03.png`): sekme şeridi saat
    /// bandının ALTINA yapışır; bandın alt %20'si saydamlaşan saat şerididir (`SKSaatSeridi.dolu` 0,8) → kayan liste
    /// («Boyut», kart kenarı) şeridin ÜSTÜNDEN o şeritte görünüyordu. K'nın kalıbı (x311 + 934ddf5e, LFA yapışkan kartı):
    /// yapışıkken şeridin zemini alt kenarından ekranın tepesine uzar. Ölçüler kutuda (yazımı gövdeyi kurmaz); `@State`e
    /// yalnız yapışık DURUMU değişince yazılır (kaydırmada her karede değil).
    @State private var seritOlcu = ProSeritOlcu()
    @State private var seritYapisik = false
    @State private var x60AksiyonAlt: CGFloat = 0
    @State private var x60EkranAlt: CGFloat = 0

    @State private var attackTriggerID: UUID? = nil
    @State private var attackType: AttackType = .bull
    @State private var attackLeverage: Int = 1

    /// SK piyasası (M1-E · E-2, plan §0.3 "piyasa pili"): coin'in pilinden
    /// seçilen piyasa (BTC · ETH/PAXG · SOL/KEY). Kaynağı `SKKabukDurumu`,
    /// buraya `SKProPiyasaKoprusu` yaprağıyla iner (kök gözlem eklemez).
    /// Classic bu değeri hiç okumaz: `piyasa` orada `selectedCoin`dir.
    @State private var skPiyasa: String = "BTC"
    private var piyasa: String { skKabukIcinde ? skPiyasa : selectedCoin }
    /// KEY (h.42): Faz 3'e kadar gerçek piyasası yok — akış istenmez,
    /// bölme OFFLINE rozeti + tek satırla durur, Long/Short çizilmez.
    private var keyPiyasasi: Bool { skKabukIcinde && piyasa == "KEY" }
    private var symbol: String { piyasa + "USDT" }

    /// Fiyat akışının dürüst hâli (SK rozeti): adres yok / KEY → OFFLINE;
    /// fiyat geldi → LIVE; yükleniyor → CONNECTING; yoksa OFFLINE (PAXG
    /// akışı Server'da doğana dek burada durur — sahte fiyat yok).
    /// X227 (X163): soket bağlı olmak tek başına LIVE değildir — eskiden `lastPrice > 0 && soket bağlı` LIVE diyordu,
    /// Server akışı durunca CoinGecko yedeği / grafiğin son noktası LIVE görünüyordu. Kural `YedekFiyat.rozet`te
    /// (swiftc'de sınanır): LIVE yalnız depodaki fiyat coin eşiği içinde; sembol sessiz + akış canlı → LAST TRADE.
    private var beslemeDurumu: SKBeslemeDurumu {
        switch YedekFiyat.rozet(adresVar: APIConfig.adres != nil, keyPiyasasi: keyPiyasasi,
                                lastPrice: marketVM.lastPrice, fiyatTaze: marketVM.fiyatTaze,
                                yukleniyor: marketVM.isLoading, akisCanli: marketVM.akisCanli) {
        case .canli: return .canli
        case .baglaniyor: return .baglaniyor
        case .sonIslem: return .sonIslem
        case .cevrimdisi: return .cevrimdisi
        }
    }

    /// The Heater — Pro dünyası açık kitabınla SURGE eder. COARSE bucket (per-tick
    /// re-render YOK): pozisyon yok → dormant (.idle); pozisyon var kâr yok →
    /// engaged (.active); kâra geçti → surging (.ultimate). Yeşile dönüşte
    /// (active→ultimate = phase UP) FocusChamberEnvironment'ın flash'ı otomatik
    /// patlar (light-burst). Sayıyı okumadan RUN'ı hissedersin.
    private var heaterPhase: ChamberPhase {
        guard !positionsVM.openPositions.isEmpty else { return .idle }
        return realTimeVM.unrealizedPnl > 0 ? .ultimate : .active
    }

    /// 2026-05-03 — Chart tint, Pro tab tint mapping'iyle birebir aynı:
    /// MainTabView.swift:124-128 ile senkron tutulmalı.
    private var chartTintHex: String {
        switch selectedCoin {
        case "BTC": return Color.coinBTCHex   // Bitcoin orange
        case "ETH": return Color.coinETHHex   // Ethereum blue
        case "SOL": return Color.coinSOLHex   // Solana purple
        default:    return "#33FFEB"   // brand teal fallback
        }
    }

    /// Authenticity D1 (yasa 5) — Pro grafiğinin BEKLEME / HATA hâli.
    ///
    /// KAPATILAN KUSUR: coin ya da interval değişince `marketVM.start` mumları
    /// ANINDA temizliyor (yukarıdaki stale-response koruması) ve 260pt'lik alan
    /// ÇIPLAK GRID olarak duruyordu; fetch başarısız olduğunda ise hiçbir şey
    /// söylenmiyor, hata sessizce yutuluyordu. `marketVM.isLoading` ve
    /// `marketVM.lastError` VARDI — Pro ikisini de HİÇ OKUMUYORDU; grafik
    /// hatası yalnız `MarketChartSection` (mühürlü Market ekranı) üzerinden
    /// konuşuyordu.
    ///
    /// ⚠ KAPLAMA, DAL DEĞİL: `TradingChart` bir `UIViewRepresentable`
    /// (LightweightCharts/WKWebView). Durum bir if/else DALI olsaydı her
    /// interval dokunuşunda web görünümü sökülüp yeniden doğar, chart baştan
    /// yüklenirdi. Bu yüzden hâl grafiğin ÜSTÜNE biner, yerine geçmez.
    ///
    /// ⚠ Koşul `candles.isEmpty` ile mühürlü: Combine'da `receiveValue`
    /// (mumlar) `receiveCompletion`dan (`isLoading = false`) ÖNCE gelir —
    /// yalnız `isLoading`e bakan bir kaplama DOLU grafiğin üstünde bir kare
    /// parlardı.
    ///
    /// İskelet `SelectPairSheet` emsalidir (shimmering + hit-test kapalı); ham
    /// `ProgressView` DEĞİL — merkezî yükleme dili nöbeti yeni ad-hoc çarkı
    /// reddeder. Işıltı `isLoading`e bağlıdır: istek sürerken hareket eder,
    /// istek bitmiş ama mum gelmemişse DURUR. Duran bir istek "yükleniyor"
    /// diye yalan söylemez.

    /// Aksiyon paneli — ayrı gövde: tip çözümleyici üç kapanışlı çağrıyı
    /// LazyVStack içinde çözemedi (M1-E · E-2, `canliAkis`/`keyPiyasasi` eklenince).
    private var aksiyonPaneli: some View {
        ProActionPanel(
            canliAkis: beslemeDurumu == .canli,
            keyPiyasasi: keyPiyasasi,
            onAttack: {
                SFXManager.shared.playEnhanced(ActionSound.attack)
                HapticManager.fire(.heavy)
                if userVM.wallet?.isBarbellActive == true {
                    tradeIsShort = true
                    showTradeSheet = true
                } else {
                    showBarbellWarning = true
                }
            },
            onAction: {
                SFXManager.shared.playEnhanced(ActionSound.harvest)
                HapticManager.fire(.rigid)
                showRealizeSheet = true
            },
            onReinforce: {
                SFXManager.shared.playEnhanced(ActionSound.attack)
                HapticManager.fire(.heavy)
                if userVM.wallet?.isBarbellActive == true {
                    tradeIsShort = false
                    showTradeSheet = true
                } else {
                    showBarbellWarning = true
                }
            }
        )
    }

    /// Blok 263 (Ö1): ilk turda 260 pt boş zemin, sonraki turda grafik
    /// (`proGrafikHazir` notu). Çağrı argümanları aynen.
    @ViewBuilder private var proGrafik: some View {
        if proGrafikHazir {
            // X272 (KARAR 97): açılışta grafiğe canlı tik uygulanana dek son değer etiketi soluk (sunucu geçmişinin kapanışı).
            TradingChart(
                candles: marketVM.candles,
                symbol: symbol,
                interval: selectedInterval,
                dil: AppLocale.paraDili,
                tintHex: chartTintHex,
                sonDegerSolukHex: marketVM.canliTikUygulandi ? nil : SKGrafikCanlilikKatmani.solukRenk
            )
        } else {
            Color.clear
        }
    }

    @ViewBuilder
    private var proChartState: some View {
        if let hata = marketVM.lastError, marketVM.candles.isEmpty {
            ChartErrorView(
                message: hata,
                onRetry: {
                    hapticFeedback()
                    marketVM.start(
                        symbol: symbol,
                        interval: selectedInterval,
                        forceRefresh: true,
                        sahip: "pro"   // X354
                    )
                }
            )
        } else if marketVM.candles.isEmpty {
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.rdlKart)   // K6 (M1-E · E-2): boş mum yer tutucusu kart rolü
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .fill(Color.rdlCukur(0.2))
                        .padding(normalizeWidth(8))
                        .shimmering(active: marketVM.isLoading)
                )
                .allowsHitTesting(false)
        }
    }


    /// X60-C (548 çapraz #5) — Pro grafiğinin boyu. Taban `normalizeHeight(260)` (büyük ekranda
    /// bugünkü boy). Sayfa tepedeyken sekme şeridinin alt kenarı alt barın üst kenarını (ekran dibi −
    /// `RDLOlcu.altBarPayi`) aşıyorsa grafik aşan kadar kısalır; alt sınır `normalizeHeight(140)` (SE ~110 pt).
    /// Hesap döngüsüz: grafiğin üst kenarı ve grafikten şeride kalan pay grafik boyuna bağlı değil.
    /// X124-i · SK kabuğu: eskiden burada hesap KAPALIYDI ("kendi çubuğu var"). Ray satırı 37 pt
    /// olunca (X114-Ö1) SE'de ACTION şeridinin «REALIZE ALL» satırı ilk görünüşte kapsülün ardına
    /// düştü. SK'de hedef `aksiyonPaneli`nin alt kenarı (sekme şeridi daha aşağıda, kartların
    /// altında); sınır SK kapsülünün örttüğü pay: `SKAltNavigator.ortuPayi` (LFA araç rayının
    /// emsali, X97 #1) — Classic'in `altBarPayi`'si SK kapsülünü ölçmez.
    private var proGrafikYuksekligi: CGFloat {
        let taban = normalizeHeight(260)
        let hedefAlt = skKabukIcinde ? x60AksiyonAlt : x60SeritAlt
        let barUstu = skKabukIcinde
            ? x60EkranAlt - SKAltNavigator.altGuvenliAlan - SKAltNavigator.ortuPayi
            : x60EkranAlt - RDLOlcu.altBarPayi
        guard x60EkranAlt > 0, x60GrafikAlt > x60GrafikUst, hedefAlt > x60GrafikAlt else { return taban }
        let altPay = hedefAlt - x60GrafikAlt
        let sigan = barUstu - x60GrafikUst - altPay
        return min(taban, max(normalizeHeight(140), sigan.rounded(.down)))
    }

    /// X321 · P2 — sekme şeridi yapışık mı: liste şeridin altına girmişse (dinlenmede liste şeridin hemen altından başlar).
    static func seritYapisikMi(seritAlt: CGFloat, icerikUst: CGFloat) -> Bool { icerikUst < seritAlt - 1 }

    private func seritDurumuTazele() {
        let y = Self.seritYapisikMi(seritAlt: seritOlcu.seritAlt, icerikUst: seritOlcu.icerikUst)
        if y != seritYapisik { seritYapisik = y }
    }

    var body: some View {
        ZStack(alignment: .top) {
            // The Heater — Pro zemini artık YAŞAYAN bir trading dünyası: açık
            // kitabın kâra geçtikçe motif/glow surge eder, drawdown'da soğur;
            // kâra dönüşte flash patlar. Kanıtlı FocusChamberEnvironment motoru
            // (coarse phase, per-tick re-render yok). Worn yoksa nötr colorTabBar.
            #if SK_K4_FC_DUZ
            // Blok 365 · K4 (i) ÖLÇÜM: FocusChamber yerine düz zemin (kapanış + alınmayan
            // dal payı). Release'te derlenmez.
            Color.rdlDerinlik
                .ignoresSafeArea()
            #else
            // X256 — ortam 3. kademede (`zeminHazir`, `kademeIlerlet`); o ana dek nötr odanın kendi taban rengi.
            if zeminHazir {
                FocusChamberEnvironment(phase: heaterPhase)
                    .ignoresSafeArea()
            } else {
                Color.rdlDerinlik
                    .ignoresSafeArea()
            }
            #endif
            // X60-C #5 — ekranın ALT KENARI (global): görünümün alt kenarı + alt güvenli alan.
            // `ignoresSafeArea` bu ZStack'te ölçü kabını büyütmedi (402 pt'de ölçüldü: 62 + 34 pt eksik);
            // kenar + pay her iki durumda da ekranın dibidir. Alt barın üst kenarı = dip − `altBarPayi`.
            Color.clear
                .allowsHitTesting(false)
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY + $0.safeAreaInsets.bottom } action: { x60EkranAlt = $0 }

        VStack(spacing: 0) {

            ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    // 🔴 ÇOK KATLI ÇERÇEVE ÇÖZÜLDÜ — READER TALİMATI (2026-09-15):
                    //    *"top navigatörünü de ... VIP sayfasındaki gibi kayınca kaysın."*
                    //    Bu sayfada şerit TEK BAŞINA donmuş değildi: üstünde birkaç kat
                    //    daha vardı ve hepsi birlikte *"kocaman kalın bir çerçeve"*
                    //    yapıyordu. Katların TAMAMI içeriğin başına indi — sıra, geometri
                    //    ve davranış aynı; yalnız artık kımıldıyorlar (VIP'te olduğu gibi).
                    // GERÇEK TEPE (sk-gezinme 2026-09-26, A2): `"top"` işareti
                    // aşağıda, LazyVStack'in başında — yani HeaderView ve coin
                    // kartının ALTINDA. Sekme tekrar basışı oraya kayınca başlık
                    // ve coin kartı ekran dışında kalıyor, tepedeyken basış
                    // sayfayı ~137 pt AŞAĞI kaydırıyordu (iki kabukta da).
                    // Bu işaret ScrollView'un İLK ÇOCUĞU: sekme basışı ve SK'nin
                    // dünya girişi (`skTepeye`) buraya kayar. `"top"` yerinde
                    // kalır: sekme şeridi (`selectedOption`) onu kullanır.
                    // ⚠ 1 pt, 0 değil — ÖLÇÜLDÜ (2026-09-26, iOS 27 sim): 0 pt'lik
                    //   işarete `scrollTo` sayfayı OYNATMADI (4 kare, 4 sn).
                    //   `"top"` işareti de bu yüzden 1 pt.
                    Color.clear.frame(height: 1).id(Self.sayfaTepesi)

                    // X344 — CHROME 0. KADEMEDE (X256'nın kademe bloklarının DIŞINDA): SK'de üst çubuk + ray bu
                    // kökte içeriğin başıdır (kabuk inset koymaz), Classic'te üst şerit `HeaderView`. İkisi de
                    // 1. kademedeyken Pro'nun süreçteki ilk açılışında çubuk + ray 3–6 kare (108–165 ms) YOK
                    // çiziliyordu (kare kare kayıt: `TF-2017-kanit/x344-kare/OLCUM.md`). Kademelenen yalnız içerik.
                    // Çubuk + ray içeriğin başı (#9): `SKKabuk` bu kökte inset
                    // koymaz; şerit çubukla birlikte kayar, saatin altına yapışır.
                    if skCubukIcerikte {
                        SKCamCubuk(dunya: .pro, etkinCip: "PRO")
                            // X97 #4 (X60-C #3 emsali, aynı ölçü): çubuk öteki dünyalardan 9,1 pt aşağıdaydı,
                            // sekme değişince zıplıyordu. İşaret ilk çocuk kalır, çubuk payı geri alır.
                            .padding(.top, -Self.tepeIsaretiPayi)
                    }

                    // SK kabuğunda kök ekran KENDİ üst çubuğunu çizmez (A8):
                    // `SKUstBar` avatar/☰/GOLD/streak'i taşır; canlılık noktası
                    // ve tur tekrar düğmesi de oraya taşındı. Classic'te bayrak
                    // hiç yazılmaz ⇒ HeaderView aynen çizilir.
                    if !skKabukIcinde {
                        // X60 · ⓘ başlığın kardeşi (bindirme seri dilimini örtüyordu).
                        HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "", replay: .pro)
                            // X60-C (548 çapraz #3): üst şerit Terminal/Streak'ten 9 pt aşağıdaydı, sekme
                            // değişince zıplıyordu. Sebep ölçüldü (402 pt, GOLD y 257 ↔ 230 px = 9 pt):
                            // 1 pt tepe işareti + ScrollView'un örtük yığın aralığı 8 pt. İşaret ilk çocuk
                            // kalır (sekme basışı oraya kayar); başlık bu payı geri alır. Şerit kaydırmayla
                            // kaymaya devam eder (Reader 2026-09-15 «top navigatör kayınca kaysın»).
                            .padding(.top, -Self.tepeIsaretiPayi)
                    }

                    if kademe >= 1 {   // X256 kademe 1 — başlık + coin kartı
                    if skKabukIcinde {
                        // SK ekran başı (plan §0.3 KARAR "MARKET OPS · BLOCKCHAIN";
                        // #17 20 px ekran başı kademesi). Classic başlığı
                        // `HeaderView`in zincirinde kalır.
                        Text(AppLocale.t("sk.pro.baslik", value: "MARKET OPS · BLOCKCHAIN"))
                            .rdlYazi(.ekranDegeri)
                            .skTekSatir()
                            .foregroundStyle(Color.rdlMetin)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.top, normalizeHeight(12))
                    }

                    /// Selected coin card — Terminal sayfasının `TerminalMerchantsCard`
                    /// ile birebir aynı geometri: `.padding(.top, 12)` +
                    /// `.padding(.horizontal, 16)`. Sonraki elemanla 1pt gap.
                    ProCoinCard(
                        symbol: selectedCoin,
                        price: marketVM.lastPrice,
                        dayChangePct: marketVM.dayChangePct,
                        degisimBilinen: marketVM.dayChangeBilinen,
                        action: {
                            hapticFeedback()
                            showCoinSelectSheet = true
                        }
                    )
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(12))
                    .coachmarkAnchor("pro.coin")
                    }   // X256 kademe 1

                    // X256 — fiyat kartı, aksiyonlar ve şeritler TEMBEL YIĞININ DIŞINDA (düz `VStack`).
                    // ÖLÇÜLDÜ (`X256-kare/deney6`, katman sayacı): kart `LazyVStack` satırıyken, ekranda
                    // herhangi bir rakam yuvarlandığı her karede (coin kartındaki dahil) satırın doğrudan
                    // yaprakları yeni sürüm alıyordu — kartın 371×389 pt gradyan kenarı 12 sn'de 482 kez
                    // yazılımla yeniden boyandı (≈ 4,4 ms/boyama, 193 ms/s). Aynı içerik düz yığında: 0 boyama.
                    // Tembel yığın yalnız sabitlenen (pinned) defter başlığı için kalır; sıra ve aralıklar aynı.
                    VStack(spacing: 0) {

                        Color.clear.frame(height: 1).id("top")

                        if kademe >= 1 {   // X256 kademe 1 — fiyat kartı

                        // 2026-05-04 — Terminal value-card pattern parite.
                        // CoinValue + uPnlBar + TimeSelect + TradingChart
                        // tek bir kart içinde (full 12pt corner + semi-
                        // transparent bg + 12pt padding). TerminalValueCard
                        // ve diğer 4-card stack ile aynı görsel dilde.
                        VStack(spacing: normalizeHeight(8)) {
                            if keyPiyasasi {
                                // KEY bölmesi yerinde (h.42): OFFLINE rozeti + tek
                                // satır durum; grafik ve fiyat çizilmez (veri yok).
                                HStack(spacing: normalize(6)) {
                                    SKCanliRozeti(durum: .cevrimdisi)
                                    SKSanalDolarRozeti()
                                    Spacer(minLength: 0)
                                }
                                SKYuzeyDurumu(metin: "Opens with the real market",
                                              dilAnahtari: "sk.pro.key.kapali")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            } else {
                            CoinValue(
                                price: marketVM.lastPrice,
                                change: marketVM.dayChangeTutarBilinen,       // X353: bilinmeyen 0 değil `nil` («—» soluk)
                                changePct: marketVM.dayChangePctBilinen,
                                high24: marketVM.day24High,
                                low24: marketVM.day24Low,
                                vol24: marketVM.day24Vol,
                                yuzdeBekleniyor: true,   // Onay 291 kalem 2: Pro coin başlığı, geçici «—%» (aynı model)
                                besleme: skKabukIcinde ? beslemeDurumu : nil
                            )

                            if !positionsVM.openPositions.isEmpty {
                                uPnlBar
                                    // 12.0 · uPnL çubuğu REALIZE-ALL kapısıdır;
                                    // sessiz açılıyordu. `.medium`: para hareketi.
                                    .onTapGesture {
                                        hapticFeedback(style: .medium)
                                        showRealizeSheet = true
                                    }
                                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                            }

                            // K163 (b): üstte fiyat kartı / uPnL çubuğu, altta grafik (sıfır mesafeli sürükleme) — ikisi de
                            // yığının 8 pt aralığında; boşluk 44 pt hücreye yetmez → satır yükselir, hücre komşuya taşmaz.
                            TimeSelect(
                                selectedTime: $selectedInterval,
                                komsuPayi: AralikKomsuPayi(ust: normalizeHeight(8), alt: normalizeHeight(8))
                            )

                            proGrafik
                            .frame(height: proGrafikYuksekligi)
                            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { r in
                                guard x60Dinlenmede else { return }
                                x60GrafikUst = r.minY; x60GrafikAlt = r.maxY
                            }
                            // Blok 263 — grafik ilk kuruluş turundan SONRAKİ turda
                            // (`proGrafikHazir`, yukarıdaki not; Ö1 emsali).
                            .onAppear {
                                if !proGrafikHazir { DispatchQueue.main.async { proGrafikHazir = true } }
                            }
                            // Apple 3.1.5(a) — simüle ticaret kanıtı: chart
                            // üzerinde kalıcı "SIMULATED" işareti. Reviewer'ın
                            // gördüğü en net "gerçek borsa değil" sinyali.
                            // 2026-08-16: gövde `SimulatedChartWatermark.swift`e
                            // TEK REÇETE olarak taşındı — CoinDetail ve ProView
                            // aynı canlı veriyi filigransız çiziyordu. Değerler
                            // buradan birebir alındı; piksel farkı SIFIR.
                            .simulatedChartWatermark()
                            // Authenticity D1 (yasa 5) — bekleme/hata hâli
                            // filigranın ÜSTÜNE biner: çizilecek mum yokken
                            // ortada işaretlenecek bir grafik de yoktur.
                            .overlay { proChartState }
                            // 2026-07-07 minimalizm: top-left kapsül kaldırıldı —
                            // aynı grafikte watermark ("SIMULATED / FROM LIVE MARKET
                            // DATA") + alttaki TradingDisclaimerFooter zaten aynı
                            // mesajı taşıyor; üçüncü katman bilgi gürültüsüydü.
                            // Compliance mesajı korunuyor (watermark + footer).
                            }   // !keyPiyasasi
                        }
                        // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · kap_zemini numune ②)
                        //    Dolgu ZATEN `Color.kartZemini` idi — `.colorBlack.opacity(0.2)`
                        //    diye ELLE yazılmış hâli. Pro kökünde bu dört kez tekrarlanıyordu
                        //    ve kanonik kabuk çağrısı SIFIRDI: yani kanona eklenen dövülmüş
                        //    bizote bu sayfaya HİÇ ulaşmıyordu (ekipman sayfasıyla aynı kusur,
                        //    hüküm 21.222). Kopyalamak benimsemek değildir.
                        .padding(normalizeWidth(12))
                        .cardStyle()   // X60 · kart köşesi tek kaynak (RDLOlcu.kartKosesi)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(4))
                        .id("proChart")
                        .coachmarkAnchor("pro.chart")
                        }   // X256 kademe 1

                        if kademe >= 2 {   // X256 kademe 2 — aksiyonlar + şeritler

                        // 2026-05-03 — 3-zone ProActionPanel:
                        //  Sol  A    → Short (attack, red)
                        //  Mid  Action → Harvest (realize PnL, cyan)
                        //  Sağ  R    → Long (reinforce, green)
                        // YÖN SÖZLÜĞÜ — bu eşleme artık
                        // DOĞRULANMIŞTIR: A → isShort=true → payload "SHORT"
                        // → DB ATTACK = (entry−current) = düşüşten kazanır.
                        // R → isShort=false → "LONG" → REINFORCE. Kod değişmedi;
                        // düzelen şey sheet'in gönderdiği kelimeydi.
                        // Terminal BUY (NewActionButton) ile aynı ebat:
                        // 14pt vertical padding, 12pt corner radius, 16pt
                        // semibold font. Padding mirror: top 8 / bottom 10 /
                        // horizontal 16.
                        aksiyonPaneli
                        // X124-i — ACTION şeridinin alt kenarı (dinlenmede); SK'de grafik boyunun hedefi.
                        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { y in
                            guard x60Dinlenmede else { return }
                            x60AksiyonAlt = y
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(8))
                        .padding(.bottom, normalizeHeight(8))
                        .id("proAction")

                        // REFORGE TRIAL — sahiplik-yolu SESSİZ köprüsü
                        // ("OWNED · TRADE AT TERMINAL" emsali): buton yok,
                        // baskı yok; yalnız bilgi. Leaf kendi observe eder.
                        ReforgeTrialBridgeLine()

                        // L1 TÜREV — kapsamanın bayrak gemisi: buradaki gücün
                        // ÜÇ imzası (Market kaldıracı · dōjō drop'u · Terminal'in
                        // ödediği basamak). Aynı sessiz lehçe; leaf kendi
                        // observe eder, CryptoView gövdesine observation
                        // EKLENMEZ. Salt okunur — hiçbir erişimi koşullamaz.
                        // THE WAY IN — terminal kapısı, 403 duvarına
                        // ÇARPMADAN önce. Bugüne kadar oyuncu pozisyon
                        // açmayı deneyip sunucudan KEYBOARD_REQUIRED yiyordu;
                        // koşul hiçbir yerde önceden yazılı değildi. Emek
                        // harcandıktan sonra söylemek, hiç söylememenin
                        // pahalı biçimidir.
                        KeyNetworkSerit(kimlik: .terminal)
                            // X60 · sayfanın her kartı gibi 16 pt kenar payı (kenardan kenara taşıyordu;
                            // Activity'deki aynı şerit zaten 16 pt içeride).
                            .padding(.horizontal, normalizeWidth(16))

                        MarketProvenanceLine()
                        }   // X256 kademe 2

                        // X256 — tembel yığın: yalnız sabitlenen defter başlığı (yukarıdaki not).
                        LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                        Color.clear.frame(height: 0).id("listAnchor")

                        // X256 — defter sekmesi (pozisyon / emir / geçmiş listeleri) son kademede (`altHazir`).
                        if altHazir {
                        ///Sticky section
                        Section {
                            // X321 · P2: listenin üst işareti (0 pt, yer kaplamaz) — yapışık ölçüsü kutuya yazar.
                            Color.clear.frame(height: 0)
                                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { seritOlcu.icerikUst = $0; seritDurumuTazele() }
                            #if SK_K4_SEKME_STRUCT
                            // Blok 365 · K4 (iii) ÖLÇÜM: sekme `Group/switch` ayrı struct (gövde tipi
                            // 9 dalı taşımaz). Release'te derlenmez; kopya dosya sonunda (nöbet Y6).
                            K4ProListeSekmesi(selectedOption: selectedOption, orderVM: orderVM,
                                              showTradeSheet: $showTradeSheet,
                                              yenile: { handleRefresh(isForced: $0) })
                            #else
                            Group {
                                switch selectedOption {
                                case "Positions":
                                    // İŞLEV — yalancı boş-durum: fetch hatasında
                                    // "No positions found" demek en tehlikeli yalan.
                                    // Hata-öncelikli dal: dürüst "ulaşılamıyor" + RE-READ.
                                    if positionsVM.getPositionsError != nil
                                        && positionsVM.openPositions.isEmpty
                                    {
                                        EmptyListView(
                                            title: AppLocale.t("error.ledger.title"),
                                            subtitle: AppLocale.t("error.ledger.positions"),
                                            isError: true,
                                            retry: { handleRefresh(isForced: true) }
                                        )
                                    } else if positionsVM.openPositions.isEmpty
                                        && !positionsVM.isLoadingOpen
                                    {
                                        // Adım 6 — boş durum altın standarda:
                                        // sebep (A/R diliyle) + yönlendiren buton.
                                        EmptyListView(
                                            title: AppLocale.t("empty.positions.title"),
                                            subtitle: AppLocale.t("empty.positions.body"),
                                            actionTitle: AppLocale.t("empty.positions.cta"),
                                            action: { showTradeSheet = true }
                                        )
                                    } else {
                                        PositionsList()
                                    }
                                case "Open Orders":
                                    if orderVM.getOrderError != nil
                                        && orderVM.orders.isEmpty
                                    {
                                        EmptyListView(
                                            title: AppLocale.t("error.ledger.title"),
                                            subtitle: AppLocale.t("error.ledger.orders"),
                                            isError: true,
                                            retry: { handleRefresh(isForced: true) }
                                        )
                                    } else if orderVM.orders.isEmpty
                                        && !orderVM.isRefreshing
                                    {
                                        EmptyListView(
                                            title: AppLocale.t("empty.orders.title"),
                                            subtitle: AppLocale.t("empty.orders.body"),
                                            actionTitle: AppLocale.t("empty.positions.cta"),
                                            action: { showTradeSheet = true }
                                        )
                                    } else {
                                        OrdersList()
                                    }
                                default:
                                    if positionsVM.getPositionsError != nil
                                        && positionsVM.closedPositions.isEmpty
                                    {
                                        EmptyListView(
                                            title: AppLocale.t("error.ledger.title"),
                                            subtitle: AppLocale.t("error.ledger.history"),
                                            isError: true,
                                            retry: { handleRefresh(isForced: true) }
                                        )
                                    } else if positionsVM.closedPositions.isEmpty
                                        && !positionsVM.isLoadingClosed
                                    {
                                        EmptyListView(
                                            title: AppLocale.t("empty.history.title"),
                                            subtitle: AppLocale.t("empty.positions.body"),
                                            actionTitle: AppLocale.t("empty.positions.cta"),
                                            action: { showTradeSheet = true }
                                        )
                                    } else {
                                        TradesList()
                                    }
                                }
                            }
                            .animation(.none, value: selectedOption)
                            #endif
                        } header: {
                            CryptoOptions(selectedOption: $selectedOption)
                                // X60-C #5 — şeridin alt kenarı (dinlenmede; yapışık hâli ölçülmez).
                                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { y in
                                    guard x60Dinlenmede else { return }
                                    x60SeritAlt = y
                                }
                                .padding(.horizontal, normalizeWidth(16))
                                .padding(.top, normalizeHeight(8))
                                .padding(.bottom, normalizeWidth(8))
                                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { seritOlcu.seritAlt = $0; seritDurumuTazele() }
                                // Sticky sekme şeridi — sayfa atmosferinin koyu tonuyla
                                // KAYNAŞAN düz doktrin rengi (DoctrineBarTint). Material
                                // koyu temada açık-gri "ucuz" bant yapıyordu; tam-atmosfer
                                // ise ince şeritte glow-leke. Bu düz koyu ton görünmez
                                // olur → sadece pill + seçili chip premium eleman kalır.
                                .background { DoctrineBarTint() }
                                // X321 · P2: yapışıkken zemin şeridin alt kenarından ekranın tepesine uzar (saat bandının
                                // saydam alt şeridinin arkası dolu); dinlenmede yalnız şeridin kendi çerçevesi (yukarıdaki).
                                .background(alignment: .bottom) {
                                    if seritYapisik {
                                        DoctrineBarTint()
                                            .frame(height: max(0, seritOlcu.seritAlt))
                                    }
                                }
                                .coachmarkAnchor("pro.tabs")
                        }
                        }   // X256 `altHazir`
                        }   // LazyVStack (defter)

                        // Görsel tur 2 (HIGH) — buradaki 44 pt boşluk, o gün
                        // ALTTA SABİT duran disclaimer bandının payıydı. Bant
                        // 2026-09-15'te sayfanın SONUNA taşındı (aşağıda,
                        // `TradingDisclaimerFooter`); pay sahipsiz kaldı ve
                        // sekme içeriğiyle beyan arasında 44 pt boş bant
                        // çiziyordu. Karede doğrulandı ve kaldırıldı
                        // (sk-gezinme 2026-09-26, B6; iki kabukta da).
                    }

                    // 🔴 BEYAN SAYFANIN SONUNDA — READER KARARI (2026-09-15):
                    //    *"kaldıramam dediğin şeyi SAYFANIN SONUNA yaz."* +
                    //    *"beyan ve beyanın yazıldığı kutu KÜTÜK GİBİ duruyor."*
                    //    Metin silinmedi/zayıflamadı; yalnız YERİ değişti.
                    // X256 — beyan defterle birlikte (son kademe): önce gelirse defter açılınca aşağı sıçrar.
                    if altHazir {
                    TradingDisclaimerFooter()
                        .padding(.top, normalizeHeight(8))
                        .padding(.bottom, normalizeHeight(16))
                    }
                }
                // 2026-05-02 — Eski safeAreaInset(.bottom) LONG/SHORT bloğu
                // kaldırıldı. Buton'lar ScrollView içinde TradingChart
                // sonrası inline'a taşındı (Terminal BUY pattern mirror).
                .refreshable {
                    handleRefresh(isForced: true)
                }
                // X111 (548 X109): yüzen sekme kapsülünün altına giren içerik keskin kalıyordu — ilk
                // görünüşte boş pozisyon yazısının yarısı kapsülün camının ardında, ikinci satırı kapsülün
                // ALTINDA okunuyordu. Sistem alt kenar efekti (iOS 26) kapsül altını yumuşatır.
                .modifier(AltKenarSolmasi())
                // X60-C #5 — tepede mi? (içerik ofseti + üst pay ≈ 0). Kayarken ölçüler donar.
                .modifier(X60TepeOkuyucu(tepede: $x60Dinlenmede))
                .onChange(of: selectedOption) { _, _ in
                    withAnimation {
                        proxy.scrollTo("top", anchor: .top)
                    }
                    handleRefresh(isForced: false)
                }
                .onChange(of: symbol) { _, _ in
                    // KEY'in gerçek piyasası yok (h.42): akış istenmez, durur.
                    guard !keyPiyasasi else { marketVM.stop(sahip: "pro"); return }
                    marketVM.start(
                        symbol: symbol,
                        interval: selectedInterval,
                        forceRefresh: true,
                        sahip: "pro"   // X354
                    )
                }
                // SK piyasa köprüsü (M1-E · E-2): `SKKabukDurumu.proPiyasa` →
                // `skPiyasa`; `selectedCoin` → `proCoin` (tek kaynak). Yaprak
                // gözler, kök gözlemez (kök gözlem ilkesi).
                .modifier(SKProPiyasaKoprusu(sk: skKabukIcinde, coin: $selectedCoin, piyasa: $skPiyasa))
                .onChange(of: selectedInterval) { _, _ in
                    marketVM.start(
                        symbol: symbol,
                        interval: selectedInterval,
                        forceRefresh: true,
                        sahip: "pro"   // X354
                    )
                }
                // Blok 263 — ağ çağrıları (mum akışı, yenileme, deneme ısıtması)
                // ilk kuruluş turundan sonraki tura (`.task`); sıra ve argümanlar aynen.
                .task {
                    #if DEBUG || SK_K4_ABLATION
                    await SKK4Ablation.taskGecik("cryptoview")   // Blok 365 K4 (v) + Blok 371 `kimlik` etiketi; varsayılan kapalı
                    #endif
                    // Aynı turda kaybolan görünüm (sekme anında geri dönerse):
                    // `onDisappear` `stop` dedikten sonra akış yeniden açılmasın.
                    guard !Task.isCancelled else { return }
                    marketVM.start(
                        symbol: symbol,
                        interval: selectedInterval,
                        sahip: "pro"   // X354
                    )
                    handleRefresh(isForced: false)
                    // REFORGE TRIAL — durum ısıtma (60s throttle; imperatif
                    // singleton çağrı — CryptoView gövdesi observe ETMEZ).
                    ReforgeTrialViewModel.shared.fetchIfStale()
                }
                .onAppear {
                    // 2026-05-03 — Initial sync: Main-Navigator Pro tab tint'i
                    // başlangıçtaki coin'e (BTC default) göre renk alabilsin.
                    router.proSelectedCoin = selectedCoin
                    // X256 — kademeli kuruluş bir kez başlar (sekmeye her dönüşte değil).
                    if !kademeBasladi { kademeBasladi = true; kademeIlerlet() }

                    // 2026-05-05 — DailyChallenge tap'i bizden ÖNCE armed
                    // edilmişse (router.proPendingMarketOffer set edildi sonra
                    // tab switch oldu — bu sırada onChange hâlâ subscribe
                    // değildi), defansif olarak burada consume edelim.
                    if let offer = router.proPendingMarketOffer {
                        DispatchQueue.main.async {
                            consumeMarketOffer(offer)
                        }
                    }
                }
                .onDisappear {
                    marketVM.stop(sahip: "pro")
                }
                .onChange(of: selectedCoin) { _, new in
                    // 2026-05-03 — selectedCoin değişimi router'a yazılır;
                    // MainTabView .tint() observer Pro tab rengini coin'e
                    // göre günceller (BTC=orange, ETH=blue, SOL=purple).
                    router.proSelectedCoin = new
                }
                .onChange(of: router.proCoinCycleCounter) { _, _ in
                    // Plan §66 — Pro tab re-tap → coin cycle (BTC → ETH → SOL).
                    // Spring animation + selectionChanged haptic.
                    SFXManager.shared.playEnhanced(ActionSound.tab)
                    HapticManager.fire(.selectionChanged)
                    let coins = ["BTC", "ETH", "SOL"]
                    let idx = coins.firstIndex(of: selectedCoin) ?? 0
                    let next = coins[(idx + 1) % coins.count]
                    withAnimation(RDLMotion.honest(.spring(response: 0.32, dampingFraction: 0.78))) {
                        selectedCoin = next
                    }
                }
                .onChange(of: router.proScrollToTopCounter) { _, _ in
                    // 2026-05-04 — Pro tab tap'inde sayfa yukarıda değilse
                    // tepeye scroll. Zaten en üstteyse SwiftUI no-op.
                    // 2026-09-26 (A2) — hedef GERÇEK tepe (`sayfaTepesi`),
                    // "top" değil: başlık ve coin kartı da görünür. Ortak
                    // dosya ⇒ Classic Pro da düzeldi (karne `classic-*`).
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 0.28))) {
                        proxy.scrollTo(Self.sayfaTepesi, anchor: .top)
                    }
                }
                .onChange(of: skTepeye) { _, _ in
                    // SK dünya girişi / çift dokunuş (A4 · A5): gerçek tepeye,
                    // ANİMASYONSUZ, yenilemesiz. Classic bu değeri yazmaz.
                    var t = Transaction()
                    t.disablesAnimations = true
                    withTransaction(t) {
                        proxy.scrollTo(Self.sayfaTepesi, anchor: .top)
                    }
                }
                // Coachmark turu — her adımda hedef bölüme programatik kaydır.
                .onChange(of: coachmark.scrollToken) { _, _ in
                    guard coachmark.activeScreen == .pro,
                          let sid = coachmark.currentStep?.scrollID else { return }
                    withAnimation(RDLMotion.honest(.easeInOut(duration: RDLMotion.settleSuresi))) {
                        proxy.scrollTo(sid, anchor: .center)
                    }
                }
                .onChange(of: router.proPendingMarketOffer) { _, offer in
                    // 2026-05-05 — DailyChallenge "Take Today's Position"
                    // tuşundan armed offer geldiyse: coin'i seç, side'ı set'le
                    // (ATTACK→short, REINFORCE→long), barbell aktifse mevcut
                    // LongShortSheet'i otomatik aç. Kullanıcı orada size /
                    // leverage / side hepsini özgürce edit eder. Barbell
                    // aktif değilse mevcut showBarbellWarning fallback.
                    guard let offer else { return }
                    consumeMarketOffer(offer)
                }
                .sheet(
                    isPresented: $orderPlacedSheet,
                    onDismiss: {
                        orderPlacedSheet = false
                    }
                ) {
                    Image_TextSheet(
                        imageName: "success-2",
                        text: AppLocale.t("terminal.order.placed")
                    )
                    .presentationDetents([.height(normalizeHeight(212))])
                    .presentationDragIndicator(.visible)
                }
                .sheet(
                    isPresented: $showTradeSheet,
                    onDismiss: {
                        handleRefresh(isForced: true)
                        userVM.getUserWallet(forceRefresh: true)
                    }
                ) { [yon = tradeIsShort] in
                    // X321 · Y7 (TF 2017 son doğrulama, `tr/07a`) — açılıştan sonraki İLK REINFORCE «Short» açıyordu:
                    // `tradeIsShort` gövdede okunmuyordu (yalnız bu kapanışta), gövde onu izlemiyordu ve sayfa
                    // önceki gövdenin kapanışıyla — ilk değer `true` = Short — sunuluyordu. Yakalama listesi (`yon`) değeri
                    // gövde turunda okur: gövde yönü izler, sayfa basılan tuşun yönüyle doğar (ATTACK → Short aynen).
                    LongShortSheet(coinName: piyasa, isShort: yon)
                        .x60GenislikProbu()
                        .id(yon)
                        .presentationDetents([.large])
                        .presentationDragIndicator(.visible)
                }
                .sheet(isPresented: $showBarbellWarning) {
                    VStack(spacing: normalizeHeight(20)) {
                        // Z-06 — bu bir İHLAL uyarısı değil, kapalı bir AYAR:
                        // kalkan ikonu + amber "yanlış bir şey yaptın" diyordu;
                        // switch ikonu + cyan "bir anahtarı aç" der.
                        Image(systemName: "switch.2")
                            .font(.system(size: normalize(40)))
                            .foregroundStyle(Color.brandCyan)

                        Text(AppLocale.t("trade.barbell.offTitle"))
                            .font(.inter(normalize(16), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)

                        Text(AppLocale.t("trade.barbell.offBody"))
                            .font(.inter(normalize(14), weight: .regular))
                            .foregroundStyle(Color.rdlSoluk)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, normalizeWidth(24))
                        // Barbell'in anlatısı ⓘ'de (Server `ch.pro.barbell`, iki katman §4).
                        SKBilgiDugmesi(kimlik: "ch.pro.barbell")
                        // KAYNAK İZİ — "%10 eylem havuzu, %90 korunur" kuralı.
                        SKIzKodu("MJKS4MHN")

                        CustomButton(
                            title: AppLocale.t("trade.barbell.goWallet"),
                            bgColor: Color.rdlKazancCH,
                            textColor: .white,
                            cornerRadius: 12
                        ) {
                            showBarbellWarning = false
                            router.pushWallet()
                        }
                        .padding(.horizontal, normalizeWidth(32))
                    }
                    .padding(.vertical, normalizeHeight(32))
                    .presentationDetents([.height(normalizeHeight(300))])
                    .presentationDragIndicator(.visible)
                    .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
                    .skIzAltSahnesi("barbell")
                }
                .sheet(
                    isPresented: $showRealizeSheet,
                    onDismiss: {
                        // İŞLEV — hüküm bandı state'i sheet kapanınca temizlenir;
                        // yeniden açılışta bayat hata konuşmaz.
                        positionsVM.closeAllPositionsError = nil
                    }
                ) {
                    realizeSheet
                        .presentationDetents([.medium])
                        .presentationDragIndicator(.visible)
                        .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
                }
                .sheet(isPresented: $showCoinSelectSheet) {
                    CryptoCoinSelectSheet(selectedCoin: $selectedCoin)
                        .presentationDetents([.medium])
                        .presentationDragIndicator(.visible)
                        .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
                }
            }  // ScrollViewReader
            .frame(maxHeight: .infinity)


        }  // VStack
        .x60GenislikProbu()   // X60 · DEBUG `-x60_375` 375 pt ölçümü; argümansız dokunmaz
        }  // ZStack
        .overlay {
            MarketAttackOverlay(
                triggerID: attackTriggerID,
                type: attackType,
                leverage: attackLeverage
            )
        }
        .onReceive(NotificationCenter.default.publisher(for: .tradeExecuted)) { note in
            guard let payload = note.object as? TradeExecutedPayload else { return }
            attackType = payload.isShort ? .bear : .bull
            attackLeverage = payload.leverage
            attackTriggerID = UUID()
            // ORDER FILL = DARBE (MLBB Dalga 3, heavy-attack impact) — leverage'a
            // ölçekli tek-atış dünya-sarsıntısı: ağır pozisyon = ağır darbe. Fill'i
            // contained overlay'den tüm-ekran beden-olayına yükseltir. TraumaShake
            // reuse (screenShakeOn+reduceMotion gate'li); win/likidasyondan hafif kalır.
            // Denetim fix (build 206) — eski formül tipik 5-50x'te algı eşiğinin
            // altındaydı (~1.5px). Yeni: 5x→~5.6px, 50x→~8.3px, 100x+→~11px
            // (24px master taban ile); likidasyon/coronation'dan hafif kalır.
            NotificationCenter.default.post(
                name: .screenShake,
                object: TraumaScale.orderOpen(leverage: payload.leverage)
            )
        }
        // Plan §60 — Pro tab post-launch açıldığında otomatik çalışır
        .pageTitle(AppLocale.t("page.pro")) // tek ekrana üç ad vardı (Crypto/Pro/Crypto Market) — tab adı kanonik
        .sheet(isPresented: $showSimNotice) {
            SimulationNoticeSheet()
                .presentationDetents([.medium])
                .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        }
        .onAppear {
            // İlk Pro tab girişinde simülasyon interstitial'ı (tek sefer).
            if !proSimNoticeShown {
                proSimNoticeShown = true
                showSimNotice = true
                // Tutorial sim-notice KAPANINCA başlar (showSimNotice onChange).
            } else if !disclaimerVM.showFirstLaunchModal {
                // İ-09 — Barbell KAPALIYKEN Pro turu başlamaz: tur, oyuncunun
                // henüz kullanamadığı bir yüzeyi anlatıyordu (Barbell OFF =
                // Crypto Market devre dışı). Kapı açılınca tur doğal gelir.
                if userVM.wallet?.isBarbellActive == true { coachmark.startIfNeeded(.pro) }
            }
        }
        // Sim-notice kapanınca tutorial turunu başlat (ilk-ziyaret sıralaması).
        .onChange(of: showSimNotice) { _, showing in
            if !showing && !disclaimerVM.showFirstLaunchModal {
                // İ-09 — Barbell KAPALIYKEN Pro turu başlamaz: tur, oyuncunun
                // henüz kullanamadığı bir yüzeyi anlatıyordu (Barbell OFF =
                // Crypto Market devre dışı). Kapı açılınca tur doğal gelir.
                if userVM.wallet?.isBarbellActive == true { coachmark.startIfNeeded(.pro) }
            }
        }
        // First-launch disclaimer Pro üstündeyken kapanırsa turu yeniden dene.
        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, modalShowing in
            if !modalShowing && !showSimNotice {
                // İ-09 — Barbell KAPALIYKEN Pro turu başlamaz: tur, oyuncunun
                // henüz kullanamadığı bir yüzeyi anlatıyordu (Barbell OFF =
                // Crypto Market devre dışı). Kapı açılınca tur doğal gelir.
                if userVM.wallet?.isBarbellActive == true { coachmark.startIfNeeded(.pro) }
            }
        }
    }

    // MARK: - uPNL Bar

    private var uPnlBar: some View {
        let pnl = realTimeVM.unrealizedPnl
        // X358 tur 13 § 5: renk GÖSTERİLEN (cent'e yuvarlanmış) tutarın yönünden — küçük zarar «$0.00» olunca nötr
        // (eskiden ham `pnl >= 0` / `pnl == 0`: «$0.00» zarar kırmızısında). Metinle aynı kapı (`SKSanalDolar.yon`).
        let yon = SKSanalDolar.yon(NSDecimalNumber(decimal: pnl).doubleValue / P1XSymbol.p1xDolar)
        // Kâr = kuşanılan doktrinin accent'i (statik renk kaynağı); zarar/nötr kanonik.
        // Kuşansız (worn=nil) → .colorPrimary1 ile birebir eski nötr hal (sıfır regresyon).
        let wornAccent = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent
        // X352: Server toplamı henüz gelmediyse «—» soluk (eskiden bilinmeyen 0 «$0,00» basılıyordu).
        let bilinen = realTimeVM.unrealizedPnlBilinen
        let pnlColor: Color = !bilinen || yon == 0 ? Color.rdlSoluk : (yon > 0 ? (wornAccent ?? Color.rdlKazancCH) : Color.rdlZararCH)
        // dalga-8 (h.34 + KARAR 52): uPNL P1X'tir → sanal $ (÷100).
        // Kâr "+$12.34", zarar "-$12.34" (eskiden eksi düşüyor, yalnız renk söylüyordu).
        let pnlString = !bilinen ? "—"
            : (pnl > 0 ? P1XSymbol.isaretliDolar(NSDecimalNumber(decimal: pnl).doubleValue, dil: AppLocale.paraDili)
                       : P1XSymbol.dolar(pnl, dil: AppLocale.paraDili))

        return HStack(spacing: normalizeWidth(8)) {
            Text(AppLocale.t("pro.hud.upnlSim"))
                .font(.inter(normalize(12), weight: .semibold))
                .foregroundStyle(Color.rdlSoluk)

            Text(pnlString)
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(pnlColor)
                .contentTransition(.numericText(countsDown: pnl < 0))
                .animation(.easeInOut(duration: 0.3), value: pnl)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                // X165 K3: uPnL fiyat anından > 5 sn eskiyse soluk + «son görülen · N sn»; an yoksa aynen.
                .skPnlYasi(an: realTimeVM.unrealizedPnlAn)

            Spacer()

            Text(AppLocale.t("positions.openCount", positionsVM.openPositions.count))
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)

            Image(systemName: "chevron.right")
                .font(.system(size: normalize(10), weight: .semibold))
                .foregroundStyle(Color.rdlSolukIkincil)
        }
        // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · kap_zemini numune ②)
        //    Dolgu ZATEN `Color.kartZemini` idi — `.colorBlack.opacity(0.2)`
        //    diye ELLE yazılmış hâli. Pro kökünde bu dört kez tekrarlanıyordu
        //    ve kanonik kabuk çağrısı SIFIRDI: yani kanona eklenen dövülmüş
        //    bizote bu sayfaya HİÇ ulaşmıyordu (ekipman sayfasıyla aynı kusur,
        //    hüküm 21.222). Kopyalamak benimsemek değildir.
        .padding(.vertical, normalizeHeight(8))
        .padding(.horizontal, normalizeWidth(12))
        // 🔴 KENAR DURUMU SÖYLÜYOR — VIP'İN DİLİ (2026-09-15 · hüküm 21.230)
        //    VIP'in kaplarının 2/5'i kenarıyla DURUM taşıyor
        //    (`active ? 0.55 : 0.25`). Bu şerit zaten bir durum rengi
        //    HESAPLIYOR (`pnlColor`: kârda kuşanılan doktrinin aksanı,
        //    zararda kayıp rengi, sıfırda nötr) ama kabı onu TAŞIMIYORDU:
        //    sayı bir şey söylüyor, çerçevesi başka bir şey.
        //    ⚠ Yeni renk İCAT EDİLMEDİ — ekranda zaten olan renk kaba da
        //      verildi; kap artık içindekiyle aynı şeyi söylüyor.
        .cardStyle(cornerRadius: normalize(8), accent: pnlColor)
    }

    // MARK: - Realize Sheet

    private var realizeSheet: some View {
        let pnl = realTimeVM.unrealizedPnl
        // X358 tur 13 § 5: renk GÖSTERİLEN (cent'e yuvarlanmış) tutarın yönünden — küçük zarar «$0.00» olunca nötr
        // (eskiden ham `pnl >= 0` / `pnl == 0`: «$0.00» zarar kırmızısında). Metinle aynı kapı (`SKSanalDolar.yon`).
        let yon = SKSanalDolar.yon(NSDecimalNumber(decimal: pnl).doubleValue / P1XSymbol.p1xDolar)
        // X352: Server toplamı henüz gelmediyse «—» soluk (uPnL çubuğuyla aynı kapı).
        let bilinen = realTimeVM.unrealizedPnlBilinen
        let pnlColor: Color = !bilinen || yon == 0 ? Color.rdlSoluk : (yon > 0 ? Color.rdlKazancCH : Color.rdlZararCH)
        // dalga-8 (h.34 + KARAR 52): realize edilecek PnL P1X'tir → sanal $ (÷100).
        // Kâr "+$12.34", zarar "-$12.34" (eskiden eksi düşüyor, yalnız renk söylüyordu).
        let pnlString = !bilinen ? "—"
            : (pnl > 0 ? P1XSymbol.isaretliDolar(NSDecimalNumber(decimal: pnl).doubleValue, dil: AppLocale.paraDili)
                       : P1XSymbol.dolar(pnl, dil: AppLocale.paraDili))
        let count = positionsVM.openPositions.count

        return VStack(spacing: normalizeHeight(20)) {
            Image(systemName: "arrow.triangle.2.circlepath.circle.fill")
                .font(.system(size: normalize(60)))
                .foregroundStyle(pnlColor)
                .padding(.top, normalizeHeight(8))

            Text(AppLocale.t("terminal.realizeAll"))
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            VStack(spacing: normalizeHeight(12)) {
                HStack {
                    Text(AppLocale.t("terminal.openPositions"))
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                    Spacer()
                    Text("\(count)")
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                }

                Divider().background(Color.rdlMetin.opacity(0.1))

                HStack {
                    Text("uPNL")
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                    Spacer()
                    Text(pnlString)
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(pnlColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        // X165 K3: uPnL fiyat anından > 5 sn eskiyse soluk + «son görülen · N sn»; an yoksa aynen.
                        .skPnlYasi(an: realTimeVM.unrealizedPnlAn, hiza: .trailing)
                }
            }
            // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · kap_zemini numune ②)
            //    Dolgu ZATEN `Color.kartZemini` idi — `.colorBlack.opacity(0.2)`
            //    diye ELLE yazılmış hâli. Pro kökünde bu dört kez tekrarlanıyordu
            //    ve kanonik kabuk çağrısı SIFIRDI: yani kanona eklenen dövülmüş
            //    bizote bu sayfaya HİÇ ulaşmıyordu (ekipman sayfasıyla aynı kusur,
            //    hüküm 21.222). Kopyalamak benimsemek değildir.
            .padding(normalizeWidth(16))
            .cardStyle()   // X60 · kart köşesi tek kaynak (RDLOlcu.kartKosesi)
            .padding(.horizontal, normalizeWidth(24))

            Text(AppLocale.plural("positions.closeAll.body", count))
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(32))

            // İŞLEV — closeAllPositionsError SIFIR observer'dı: fail'de sheet
            // açık kalıp buton sessizce geri aktifleşiyordu. Dürüst hüküm bandı;
            // "Nothing was closed" = server-authoritative gerçek. Tek atış haptic.
            if positionsVM.closeAllPositionsError != nil {
                VStack(spacing: normalizeHeight(4)) {
                    Text(AppLocale.t("pro.closeAll.heldTitle"))
                        .rdlYazi(.satir)
                        .foregroundStyle(Color.rdlZararCH.opacity(0.85))
                    Text(AppLocale.t("pro.closeAll.heldBody"))
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(Color.rdlZararCH.opacity(0.85))
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, normalizeHeight(8))
                .padding(.horizontal, normalizeWidth(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(Color.rdlZararCH.opacity(0.08))
                        .stroke(Color.rdlZararCH.opacity(0.25), lineWidth: 0.5)
                )
                .padding(.horizontal, normalizeWidth(32))
                .onAppear { HapticManager.fire(.warning) }
            }

            CustomButton(
                title: positionsVM.isClosingAllPositions ? AppLocale.t("etiket.realizing") : AppLocale.t("etiket.realizeAllConfirm"),
                bgColor: pnlColor,
                textColor: .white,
                cornerRadius: 12
            ) {
                let totalPnl = NSDecimalNumber(decimal: realTimeVM.unrealizedPnl).doubleValue
                let totalMargin = positionsVM.openPositions
                    .compactMap { Double($0.marginUsd) }
                    .reduce(0, +)
                let pct = totalMargin > 0 ? (totalPnl / totalMargin) * 100 : 0
                positionsVM.closeAllPositions {
                    showRealizeSheet = false
                    handleRefresh(isForced: true)
                    userVM.getUserWallet(forceRefresh: true)
                    NotificationCenter.default.post(
                        name: .positionClosed,
                        object: PnLClosePayload(
                            pnlUsd: totalPnl,
                            pnlPercent: pct,
                            symbol: "ALL",
                            side: "REALIZE"
                        )
                    )
                }
            }
            .disabled(positionsVM.isClosingAllPositions)
            .padding(.horizontal, normalizeWidth(32))

            Spacer()
        }
        .padding(.top, normalizeHeight(24))
    }

    private func handleRefresh(isForced: Bool = false) {
        positionsVM.refreshPositions(
            targetStatus: "OPEN",
            mode: "MARKET",
            forceRefresh: isForced
        )
        positionsVM.refreshPositions(
            targetStatus: "CLOSED",
            mode: "MARKET",
            forceRefresh: isForced
        )
        orderVM.refreshOrders(
            targetStatus: "PENDING",
            mode: "MARKET",
            forceRefresh: isForced
        )
    }

    /// 2026-05-05 — DailyChallenge'dan gelen armed market offer'ı consume eder.
    /// Coin'i seç, side'ı pre-fill, LongShortSheet'i otomatik aç (barbell
    /// aktifse). Daha sonra router.proPendingMarketOffer'ı nil'e döndür ki
    /// aynı offer iki kez açmasın. User mevcut LongShortSheet UI'da
    /// size/leverage/side hepsini özgürce edit edebilir.
    private func consumeMarketOffer(_ offer: MarketOffer) {
        // Coin seç (chart ve marketVM ona göre re-fetch).
        if selectedCoin != offer.coin {
            selectedCoin = offer.coin
        }
        // Teklifin çözülmüş yönü doğrudan taşınır (additive `direction` varsa
        // o, yoksa ham `side`). Eskiden ATTACK → tradeIsShort=true → sheet
        // "REINFORCE" gönderiyordu, yani sunucunun teklif ettiği yönün TERSİ
        // emir açılıyordu (çift terslik).
        tradeIsShort = offer.isShort

        // Barbell strategy gate (existing Pro flow ile aynı kontrol).
        if userVM.wallet?.isBarbellActive == true {
            showTradeSheet = true
        } else {
            showBarbellWarning = true
        }
        // Consume — aynı offer tekrar fire etmesin.
        router.proPendingMarketOffer = nil
    }
}

#Preview {
    CryptoView()
}

// MARK: - Coin Select Sheet
// 3 coin tab (SOL/ETH/BTC) yerine pair-select kart pattern'i (Terminal sayfası
// gibi). Aynı 3 coin'i sheet'te listeler. İleride daha fazla coin desteği
// eklenirse marketVM.allTickers'a genişletilebilir.

private struct CryptoCoinSelectSheet: View {
    @Binding var selectedCoin: String
    @Environment(\.dismiss) private var dismiss

    private let coins: [(symbol: String, name: String)] = [
        ("BTC", "Bitcoin"),
        ("ETH", "Ethereum"),
        ("SOL", "Solana"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(AppLocale.t("pro.coinSelect.title"))
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                Spacer()
                // KAYNAK İZİ — listelenen çiftler Binance spot'ta işlem görür.
                SKIzKodu("FKFSJ7D8")
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(16))
            .padding(.bottom, normalizeHeight(6))

            // 2026-05-03 — Navigation hint: kullanıcılar shortcut'ı keşfetsin.
            // Sheet açmaya gerek kalmadan Pro tab'a tekrar tıklayarak coin
            // cycle yapılabilir (proCoinCycleCounter pattern). Tek satır,
            // muted accent, hand.tap icon — minimalist + faydalı.
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: "hand.tap.fill")
                    .font(.system(size: normalize(11), weight: .semibold))
                    .foregroundStyle(Color.brandCyan.opacity(0.8))
                Text(AppLocale.t("pro.coinSelect.tip"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                Spacer()
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.bottom, normalizeHeight(12))

            VStack(spacing: normalizeHeight(8)) {
                ForEach(coins, id: \.symbol) { coin in
                    Button {
                        hapticFeedback()
                        selectedCoin = coin.symbol
                        dismiss()
                    } label: {
                        HStack {
                            Text(coin.symbol)
                                .font(.inter(normalize(14), weight: .bold))
                                .foregroundStyle(Color.rdlMetin)

                            Text(coin.name)
                                .font(.inter(normalize(12), weight: .medium))
                                .foregroundStyle(Color.rdlSoluk)

                            Spacer()

                            if selectedCoin == coin.symbol {
                                Image(systemName: "checkmark")
                                    .font(.system(size: normalize(14), weight: .semibold))
                                    .foregroundStyle(Color.brandCyan)
                            }
                        }
                        .padding(normalizeWidth(12))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .fill(Color.rdlCukur(selectedCoin == coin.symbol ? 0.4 : 0.2))
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, normalizeWidth(16))

            Spacer()
        }
        .skIzAltSahnesi("coinSec")
    }
}

// MARK: - Simulation Notice (Pro-tab first-entry interstitial)
//
// Apple 3.1.5(a)/3.2.1 — Pro tab (simüle ticaret) ilk açılışta reviewer'ın ve
// kullanıcının "gerçek borsa/gerçek para değil" anladığından emin olmak için
// tek seferlik açık uyarı. @AppStorage("proSimNoticeShown") ile idempotent.
private struct SimulationNoticeSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: normalizeHeight(16)) {
            Image(systemName: "exclamationmark.shield.fill")
                .font(.system(size: normalize(40)))
                .foregroundStyle(Color.brandCyan)
                .padding(.top, normalizeHeight(24))

            Text(AppLocale.t("pro.simSheet.title"))
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            Text(AppLocale.t("pro.simSheet.body1"))
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(24))
            // KAYNAK İZİ — fiyatın kaynağı (Binance kamu verisi); paragrafın izi.
            SKIzKodu("FKEZ4MKK")

            Text(AppLocale.t("pro.simSheet.body2"))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(24))
                .padding(.top, normalizeHeight(6))
            // KAYNAK İZİ — "gerçek borsayla aynı mekanik" iddiasının izi.
            SKIzKodu("DGP72582")

            Spacer()

            Button {
                hapticFeedback()
                dismiss()
            } label: {
                Text(AppLocale.t("pro.simSheet.confirm"))
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(Color.rdlDerinlik)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Color.brandCyan)
                    )
            }
            .buttonStyle(LFAPressStyle())
            .padding(.horizontal, normalizeWidth(20))
            .padding(.bottom, normalizeHeight(24))
        }
        .skIzAltSahnesi("proSim")
    }
}


// MARK: - SK piyasa köprüsü (M1-E · E-2)

/// `SKKabukDurumu.proPiyasa`yı `CryptoView`e indirir ve `selectedCoin`i
/// `proCoin`e aynalar. Yaprak: kabuk durumu değişince yalnız bu gövde koşar,
/// `content` opaktır (`SKUstBarKoprusu` emsali). Classic'te (`sk == false`)
/// yazmaz, okumaz.
private struct SKProPiyasaKoprusu: ViewModifier {
    let sk: Bool
    @Binding var coin: String
    @Binding var piyasa: String
    @ObservedObject private var durum = SKKabukDurumu.ortak

    func body(content: Content) -> some View {
        content
            // Kabuk → ekran (belirişte de): coin ve piyasa TEK kaynaktan iner
            // (`-sk_pil pro:PAXG` kare argümanı, ray pili). Aynı değerse yazmaz.
            .onChange(of: durum.proCoin, initial: true) { _, yeni in
                guard sk, coin != yeni else { return }
                coin = yeni
            }
            .onChange(of: durum.proPiyasa, initial: true) { _, yeni in
                guard sk, piyasa != yeni else { return }
                piyasa = yeni
            }
            // Ekran → kabuk (döngü, kart, seçim sayfası): belirişte DEĞİL —
            // ekranın "BTC" varsayılanı kabuğun seçimini ezmesin.
            .onChange(of: coin) { _, yeni in
                guard sk else { return }
                durum.proCoinSec(yeni)
            }
    }
}

#if SK_K4_SEKME_STRUCT
// MARK: - Blok 365 · K4 (iii) ÖLÇÜM KOPYASI — ÜRÜN KODU DEĞİLDİR
//
// `CryptoView` gövdesindeki sekme `Group { switch selectedOption … }` BİREBİR kopyası
// (12 boşluk sola alınmış); `@State` üstte kalır, `Binding` iner. Yalnız derleme
// bayrağıyla var olur; nöbet `tools/perf/k4_ablation_guard.py` Y6 eşitliği denetler.
private struct K4ProListeSekmesi: View {
    @EnvironmentObject var positionsVM: PositionsViewModel
    let selectedOption: String
    @ObservedObject var orderVM: OrderViewModel
    @Binding var showTradeSheet: Bool
    let yenile: (Bool) -> Void

    private func handleRefresh(isForced: Bool = false) { yenile(isForced) }

    var body: some View {
        // K4-KOPYA-SEKME-BAS
                Group {
                    switch selectedOption {
                    case "Positions":
                        // İŞLEV — yalancı boş-durum: fetch hatasında
                        // "No positions found" demek en tehlikeli yalan.
                        // Hata-öncelikli dal: dürüst "ulaşılamıyor" + RE-READ.
                        if positionsVM.getPositionsError != nil
                            && positionsVM.openPositions.isEmpty
                        {
                            EmptyListView(
                                title: AppLocale.t("error.ledger.title"),
                                subtitle: AppLocale.t("error.ledger.positions"),
                                isError: true,
                                retry: { handleRefresh(isForced: true) }
                            )
                        } else if positionsVM.openPositions.isEmpty
                            && !positionsVM.isLoadingOpen
                        {
                            // Adım 6 — boş durum altın standarda:
                            // sebep (A/R diliyle) + yönlendiren buton.
                            EmptyListView(
                                title: AppLocale.t("empty.positions.title"),
                                subtitle: AppLocale.t("empty.positions.body"),
                                actionTitle: AppLocale.t("empty.positions.cta"),
                                action: { showTradeSheet = true }
                            )
                        } else {
                            PositionsList()
                        }
                    case "Open Orders":
                        if orderVM.getOrderError != nil
                            && orderVM.orders.isEmpty
                        {
                            EmptyListView(
                                title: AppLocale.t("error.ledger.title"),
                                subtitle: AppLocale.t("error.ledger.orders"),
                                isError: true,
                                retry: { handleRefresh(isForced: true) }
                            )
                        } else if orderVM.orders.isEmpty
                            && !orderVM.isRefreshing
                        {
                            EmptyListView(
                                title: AppLocale.t("empty.orders.title"),
                                subtitle: AppLocale.t("empty.orders.body"),
                                actionTitle: AppLocale.t("empty.positions.cta"),
                                action: { showTradeSheet = true }
                            )
                        } else {
                            OrdersList()
                        }
                    default:
                        if positionsVM.getPositionsError != nil
                            && positionsVM.closedPositions.isEmpty
                        {
                            EmptyListView(
                                title: AppLocale.t("error.ledger.title"),
                                subtitle: AppLocale.t("error.ledger.history"),
                                isError: true,
                                retry: { handleRefresh(isForced: true) }
                            )
                        } else if positionsVM.closedPositions.isEmpty
                            && !positionsVM.isLoadingClosed
                        {
                            EmptyListView(
                                title: AppLocale.t("empty.history.title"),
                                subtitle: AppLocale.t("empty.positions.body"),
                                actionTitle: AppLocale.t("empty.positions.cta"),
                                action: { showTradeSheet = true }
                            )
                        } else {
                            TradesList()
                        }
                    }
                }
                .animation(.none, value: selectedOption)
        // K4-KOPYA-SEKME-SON
    }
}
#endif

/// X60-C (548 çapraz #5) — sayfa tepede mi? (`contentOffset + üst pay ≈ 0`). `onScrollGeometryChange`
/// iOS 18; 17.6'da okuma yok ⇒ `tepede` hep `true` kalır, ölçüler her düzende güncellenir (SKKabuk emsali).
private struct X60TepeOkuyucu: ViewModifier {
    @Binding var tepede: Bool
    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onScrollGeometryChange(for: Bool.self) { abs($0.contentOffset.y + $0.contentInsets.top) < 0.5 } action: { _, yeni in
                tepede = yeni
            }
        } else {
            content
        }
    }
}

/// X321 · P2 — Pro sekme şeridinin ölçü kutusu: `ObservableObject` DEĞİL; yazımı gövdeyi yeniden kurmaz
/// (ilk değer ∞: ölçülmeden yapışık sayılmaz).
final class ProSeritOlcu {
    var seritAlt: CGFloat = 0
    var icerikUst: CGFloat = .infinity
}
