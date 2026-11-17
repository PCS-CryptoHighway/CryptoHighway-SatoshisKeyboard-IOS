import SwiftUI

struct CoinDetailView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var marketVM = MarketViewModel()
    @StateObject private var statsVM = CoinStatsViewModel()
    @StateObject private var liveFeedVM = LiveFeedViewModel()
    @StateObject private var coinInfoVM = CoinInfoViewModel()
    @StateObject private var itemsVM = ItemsViewModel()

    let symbol: String
    var pairId: String? = nil
    var itemId: String? = nil

    @State private var selectedInterval: String = "1D"
    @State private var selectedOption: String = "Terminal"
    @State private var isDescriptionExpanded: Bool = false

    private var isItemContext: Bool { pairId != nil }

    private var wsSymbol: String { symbol + "USDT" }

    // MARK: - Item snapshot values
    private var itemPrice:    Double { Double(marketplaceVM.pairSnapshot?.lastPrice     ?? "") ?? 0 }
    /// X375 (denetim tur 16 şart 1): snapshot `priceChange24h` YÜZDEDİR (Server `trade.pair.service.ts` `update24hStats`,
    /// `market.deployment.service.ts` snapshot) — eskiden `CoinValue`nin DOLAR tutarı yuvasına gidiyordu (%2,5 → «+$2.50»,
    /// işlemsiz çift yeşil «$0.00»). Yüzde yuvasına, X371 kapısından (`SKCiftDegisim`: 24 saatte işlem yoksa bilinmiyor → «—»).
    private var itemChangePct: Double? {
        marketplaceVM.pairSnapshot.flatMap { SKCiftDegisim.bilinen(hacim: $0.volume24h ?? "", degisim: $0.priceChange24h ?? "") }
    }
    private var itemHigh24:   Double { Double(marketplaceVM.pairSnapshot?.high24h        ?? "") ?? 0 }
    private var itemLow24:    Double { Double(marketplaceVM.pairSnapshot?.low24h         ?? "") ?? 0 }
    private var itemVol24:    Double { Double(marketplaceVM.pairSnapshot?.volume24h      ?? "") ?? 0 }


    /// «Trade» CTA'nın TEK kurucusu (X127-1): ekran ve DEBUG vitrini (`SKTusVitrini`, gerçek veride çift fiyatı yokken
    /// CoinDetail açılamaz) aynı satırı çizer. Zemin `rdlVurgu`, yazı `rdlVurguUstuMetin` (önceden `.colorBlack`).
    static func tradeDugmesi(_ eylem: @escaping () -> Void) -> CustomButton {
        CustomButton(title: AppLocale.t("page.trade.cta"), bgColor: Color.rdlVurgu, textColor: Color.rdlVurguUstuMetin,
                     cornerRadius: 12, action: eylem)
    }

    var body: some View {
        ZStack(alignment: .top) {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {

                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        // 🔴 ÜST ŞERİT ARTIK KAYIYOR — READER TALİMATI (2026-09-15):
                        //    *"top navigatörünü de ... VIP sayfasındaki gibi kayınca kaysın."*
                        //    VIP ölçüldü: onun SABİT üst şeridi YOK, gövdesinin tamamı
                        //    `ScrollView`in içinde. Yani bu bir mekanizma EKLEMEK değil,
                        //    sabit `VStack` çivisini KALDIRMAKTIR — alt navigatörde de aynı
                        //    ders çıkmıştı: *"bir tek biz eklemeyi unutmuşuz gibi."*
                        //    Şerit içeriğin İLK ÇOCUĞU: aynı görünür, artık kımıldıyor.
                        HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")
                        LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {

                            Color.clear.frame(height: 1).id("top")

                            CoinValue(
                                price:     isItemContext ? itemPrice  : marketVM.lastPrice,
                                change:    isItemContext ? nil         : marketVM.dayChangeTutarBilinen,   // X375: eşyanın dolar farkı kaynağı yok
                                changePct: isItemContext ? itemChangePct : marketVM.dayChangePctBilinen,
                                high24:    isItemContext ? itemHigh24  : marketVM.day24High,
                                low24:     isItemContext ? itemLow24   : marketVM.day24Low,
                                vol24:     isItemContext ? itemVol24   : marketVM.day24Vol,
                                yuzdeBekleniyor: !isItemContext,   // Onay 291: coin bağlamı geçici; eşya bağlamı kaynaksız
                                yuzdeKalici: isItemContext   // Onay 292 Kalem 2: eşya bağlamının «—»su kalıcı → «24 saatlik değişim BİLİNMİYOR»
                            )
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.top, normalizeHeight(20))
                            .padding(.bottom, normalizeHeight(16))

                            if !isItemContext {
                                // K163 (b): üstte `CoinValue`nin 16 pt alt boşluğu, altta grafiğin 12 pt üst boşluğu.
                                TimeSelect(
                                    selectedTime: $selectedInterval,
                                    komsuPayi: AralikKomsuPayi(ust: normalizeHeight(16), alt: normalizeHeight(12))
                                )
                                .padding(.horizontal, normalizeWidth(16))

                                // X272 (KARAR 97): açılışta canlı tik uygulanana dek son değer etiketi soluk.
                                TradingChart(
                                    candles: marketVM.candles,
                                    symbol: wsSymbol,
                                    interval: selectedInterval,
                                    dil: AppLocale.paraDili,
                                    sonDegerSolukHex: marketVM.canliTikUygulandi ? nil : SKGrafikCanlilikKatmani.solukRenk
                                )
                                .frame(height: normalizeHeight(260))
                                // Apple 3.1.5(a) — bu yüzey Yüzey-14 ile
                                // erişilebilir oldu (fiyata dokun → grafik);
                                // filigransız canlı veri maruziyeti buradaydı.
                                .simulatedChartWatermark()
                                .padding(.top, normalizeHeight(12))
                            }

                            Section {
                                Group {
                                    switch selectedOption {
                                    case "Overview":
                                        overviewSection
                                    case "Terminal":
                                        VStack {
                                            CoinStatsCard(
                                                change5m: statsVM.change5m,
                                                change1h: statsVM.change1h,
                                                change6h: statsVM.change6h,
                                                // K163 (c): Binance açılışı varken başlıkla aynı sayı; yoksa CoinGecko (d).
                                                // X358 tur 13 § 7: eşya bağlamında `marketVM` BAŞKA coinin (Pro / Piyasa
                                                // sembolü) modelidir ve `statsVM` hiç yüklenmez → değer yok, «—».
                                                change24h: isItemContext ? nil : (marketVM.gun24Binance ? marketVM.dayChangePctBilinen : statsVM.change24h),
                                                vol5m: statsVM.vol5m,
                                                netVol: statsVM.netVol,
                                                buyRatio: statsVM.buyRatio,
                                                travers24h: statsVM.travers24h,
                                                degisim24Bekleniyor: !isItemContext   // Onay 291: kalıcı «—» etiket almaz
                                            )

                                            Rectangle()
                                                .frame(height: 1)
                                                .foregroundStyle(
                                                    Color.rdlMetin.opacity(0.1)
                                                )
                                                .padding(
                                                    .vertical,
                                                    normalizeHeight(20)
                                                )

                                            Text(AppLocale.t("coin.tokenInfo"))
                                                .font(
                                                    .inter(
                                                        normalize(16),
                                                        weight: .semibold
                                                    )
                                                )
                                                .foregroundStyle(Color.rdlMetin)
                                                .frame(
                                                    maxWidth: .infinity,
                                                    alignment: .leading
                                                )

                                            HStack {
                                                tokenInfoBox(
                                                    label: router.selectedTerminalTab == .item ? "For Sale" : "Circulating Supply",
                                                    value: router.selectedTerminalTab == .item
                                                        ? (marketplaceVM.pairSnapshot.map { "\($0.availableForSale)" } ?? "-")
                                                        : "-"
                                                )
                                                tokenInfoBox(
                                                    label: router.selectedTerminalTab == .item ? "For Buy" : "Market Cap",
                                                    value: router.selectedTerminalTab == .item
                                                        ? (marketplaceVM.pairSnapshot.map { "\($0.availableForBuy)" } ?? "-")
                                                        : "-"
                                                )
                                            }
                                        }
                                        .padding(
                                            .horizontal,
                                            normalizeWidth(16)
                                        )
                                    case "Live Feed":
                                        LiveFeedView(
                                            trades: liveFeedVM.trades,
                                            symbol: symbol
                                        )
                                    default:
                                        EmptyView()
                                    }
                                }
                                .animation(.none, value: selectedOption)
                            } header: {
                                coinDetailOptions
                                    .padding(.horizontal, normalizeWidth(16))
                                    .padding(.bottom, normalizeWidth(8))
                                    .background(Color.rdlDerinlik)   // yapışkan şerit zemini (DoctrineBarTint eşi)
                            }
                        }

                    // 🔴 BEYAN SAYFANIN SONUNDA — READER KARARI (2026-09-15):
                    //    *"kaldıramam dediğin şeyi SAYFANIN SONUNA yaz."* +
                    //    *"beyan ve beyanın yazıldığı kutu KÜTÜK GİBİ duruyor."*
                    //    Metin silinmedi/zayıflamadı; yalnız YERİ değişti.
                    TradingDisclaimerFooter()
                        .padding(.top, normalizeHeight(8))
                        .padding(.bottom, normalizeHeight(16))
                    }
                    .onChange(of: selectedOption) { _, _ in
                        withAnimation {
                            proxy.scrollTo("top", anchor: .top)
                        }
                    }
                }
                .padding(.top, normalizeHeight(20))
            }
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 0) {

                Self.tradeDugmesi {
                    router.popToRoot()
                    if isItemContext {
                        router.navigateToTerminal(.item)
                    } else {
                        router.selectedBottomTab = .pro
                        router.activeTab = .pro
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))
                .padding(.bottom, normalizeHeight(16))
            }
            .background(Color.rdlDerinlik)
        }
        .onChange(of: selectedInterval) { _, _ in
            guard !isItemContext else { return }
            marketVM.start(
                symbol: wsSymbol,
                interval: selectedInterval,
                forceRefresh: true,
                sahip: "coinDetay"   // X354
            )
        }
        .onAppear {
            if !isItemContext {
                marketVM.start(
                    symbol: wsSymbol,
                    interval: selectedInterval,
                    sahip: "coinDetay"   // X354
                )
                statsVM.load(symbol: wsSymbol)
                coinInfoVM.load(symbol: symbol)
            }
            liveFeedVM.start(symbol: wsSymbol)
            if let pairId {
                marketplaceVM.getPairSnapshot(pairId: pairId)
            }
            if let itemId {
                itemsVM.getItemsById(id: itemId)
            }
        }
        .onDisappear {
            if !isItemContext { marketVM.stop(sahip: "coinDetay") }
            liveFeedVM.stop()
        }
        // Plan §60 — Pro tab post-launch açıldığında otomatik çalışır
        .pageTitle(
            isItemContext
                ? AppLocale.t("page.item.detail")
                : String(format: AppLocale.t("page.symbol.detail"), symbol)
        )
    }

    // MARK: - Overview

    @ViewBuilder
    private var overviewSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("About \(symbol)")
                .font(.inter(normalize(16), weight: .semibold))
                .foregroundStyle(Color.rdlMetin)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(24))

            let isLoadingDesc = isItemContext ? itemsVM.getItemsByIdLoading : coinInfoVM.isLoading
            let descText: String? = isItemContext ? itemsVM.item?.description : coinInfoVM.description

            if isLoadingDesc {
                ProgressView()
                    .padding(.top, normalizeHeight(16))
                    .frame(maxWidth: .infinity)
            } else if let desc = descText {
                ZStack(alignment: .bottom) {
                    Text(desc)
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(Color.rdlMetin)
                        .multilineTextAlignment(.leading)
                        .lineLimit(isDescriptionExpanded ? nil : 5)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(8))

                    if !isDescriptionExpanded {
                        LinearGradient(
                            colors: [Color.rdlDerinlik.opacity(0), Color.rdlDerinlik],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: normalizeHeight(48))
                    }
                }

                Button {
                    hapticFeedback()   // 12.0
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 0.25))) {
                        isDescriptionExpanded.toggle()
                    }
                } label: {
                    HStack(spacing: normalizeWidth(4)) {
                        Text(AppLocale.t(isDescriptionExpanded ? "coin.desc.less" : "coin.desc.more"))
                            .font(.inter(normalize(10), weight: .regular))
                            .foregroundStyle(Color.rdlVurgu)

                        Image("CaretDown")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(Color.rdlVurgu)
                            .frame(
                                width: normalizeWidth(12),
                                height: normalizeWidth(12)
                            )
                            .rotationEffect(
                                .degrees(isDescriptionExpanded ? 180 : 0)
                            )
                    }
                    .padding(.top, normalizeHeight(4))
                    .padding(.horizontal, normalizeWidth(16))
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Token Info Box

    private func tokenInfoBox(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Text(label)
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(Color.rdlSoluk)
            Text(value)
                .font(.inter(normalize(14), weight: .semibold))
                .foregroundStyle(Color.rdlMetin)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(Color.rdlMetin.opacity(0.05))
        )
    }

    // MARK: - Options Header

    private var coinDetailOptions: some View {
        HStack(spacing: 0) {
            DoctrineSegmentedControl(
                items: [
                    .init("Overview", icon: "chart.line.uptrend.xyaxis"),
                    .init("Terminal", icon: "chart.bar.fill"),
                    .init("Live Feed", icon: "dot.radiowaves.left.and.right"),
                ],
                selection: $selectedOption
            )
        }
    }
}

#Preview {
    CoinDetailView(symbol: "SOL")
        .environmentObject(MainFlowRouter())
        .environmentObject(MarketPlaceViewModel())
}
