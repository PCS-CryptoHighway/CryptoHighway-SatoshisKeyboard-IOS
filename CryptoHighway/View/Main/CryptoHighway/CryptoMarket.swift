//
//  🗄 ÖLÜ YÜZEY MÜHÜRÜ (PK-surec-15, 2026-08-22) — `CryptoMarket` üretimde
//  SIFIR kez doğuyor. Silinmedi ([[feedback_transform_dont_delete]]); neden
//  karanlıkta olduğu ve neyin ÖNCE ölçülmesi gerektiği buraya yazıldı, çünkü
//  kayıtsız ölü kod "bilerek bırakıldı" ile "unutuldu"yu aynı şekle sokar.
//
//  ⚠ Kardeş dosya `Market.swift`in mührü BURAYA KOPYALANMADI. O mühür kendi
//  üç şartını taşır (onOpenTerminal · "Top Up" P1X iması · Harvest decode
//  sözleşmesi) ve bu dosyada ÜÇÜ DE YOK — bu yüzeyin şartları ayrıca ölçüldü.
//  Kopyalanmış bir mühür yalan söyler.
//
//  ── NEDEN KARANLIK (ölçüldü, 2026-08-22) ─────────────────────────────────
//  1. ROTA YOK. `MainFlowRouter.Screen` 47 case bildiriyor; `market` ya da
//     `cryptoMarket` diye bir case YOK. `CryptoMarket(` diye geçtiği TEK yer
//     bu dosyanın kendi `#Preview` bloğu. Hiçbir yoldan açılamaz.
//  2. HALEFİ CANLI. Bugünün market yüzeyi `CryptoView`: `MainTabView` PRO
//     sekmesinde `CryptoView()` çiziliyor ve oradaki yorum o sekmeyi zaten
//     "CryptoMarket sandbox sim" diye adlandırıyor. Bunu diriltmek İKİ market
//     ekranı demek — iki yüzey kaçınılmaz olarak iki farklı gerçeğe ayrışır.
//  3. GÖVDE ZATEN SÖKÜLMÜŞ. `body` bugün `VStack { Text("MARKET") }`; gerçek
//     ekranın 285 satırı altta YORUMDA duruyor.
//
//  ── DİRİLİŞ ÖNCESİ ÖLÇÜLECEK ŞARTLAR ─────────────────────────────────────
//  Yorumdaki gövde OLDUĞU GİBİ geri açılırsa DERLENMEZ. İki kırık ölçüldü:
//  (a) `router.pushProfile(from: .crypto)` — `MainFlowRouter` yalnız
//      `func pushProfile(context: PageContext)` bildiriyor; `from:` etiketi
//      hiç var olmadı. Çağrı, rota sözleşmesinin ESKİ hâline yazılmış.
//  (b) `pricesVM` üç kez çağrılıyor (`pricesVM.startTracking(…)`) ama bu
//      struct'ta HİÇ bildirilmiyor — ne `@EnvironmentObject` ne `@StateObject`.
//  Bugün CANLI DEĞİL, o yüzden ikisi de DÜZELTİLMEDİ: ulaşılamayan bir yoldaki
//  kusur canlı ihlal değildir ve kanıtsız değiştirmek bu programın kuralına
//  aykırı. Ama diriliş günü bu iki mayına basılmasın diye BURAYA yazıldı.
//
//  Nöbet: `tools/numbers/olu_yuzey_muhur_guard.py` — bu damga silinirse
//  `CryptoMarket` "mühürsüz ölü yüzey" olarak KIRMIZI yanar.
//
//  CryptoMarket.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct CryptoMarket: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var userVM: UserViewModel
    @StateObject private var orderVM = OrderViewModel()
    @EnvironmentObject var positionsVM: PositionsViewModel
    @EnvironmentObject var favoritesVM: FavoritesViewModel
    @EnvironmentObject var symbolSearchVM: SymbolSearchViewModel
    @State private var selectedSymbol: String = "BTC"
    @State private var selectedTime: String = "1s"
    @State private var value: Double = 1
    @State private var coinValue: Double = 1
    @State private var selection: Int = 1
    @State private var orderSelection: Int = 0
    @State private var searchFavorite: Bool = false
    @State private var searchText: String = ""
    @State private var searchSelection: Int = 0
    @State private var showIntervals: Bool = false
    // 🔴 İKİZ EKRAN KURALI (2026-09-15). `MarketScreenViewModel`deki aynı
    //    kusurun birebir ikizi burada da duruyordu: `3m` · `5m` · `30m`
    //    sunucuda KARŞILIKSIZ. Bugün ZARARSIZ — iki kullanım yeri de yorum
    //    satırında ve `CryptoMarket` gezinme grafiğinde yok — ama ekran bir
    //    gün diriltilirse (Market bu turda tam öyle dirildi) yalan geri gelir.
    //    Tek yerde kapatılan kusur ikizinde yaşar; bu yüzden ŞİMDİ kapandı.
    @State private var selectedIntervals: Set<String> = MarketIntervals.varsayilan
    @State private var orderPlacedSheet: Bool = false
    @State private var limitInput: String = ""
    @State private var marginUsdInput: String = ""
    @State private var selectionDebounceTask: Task<Void, Never>?

    @FocusState private var isLimitFocused: Bool
    @FocusState private var isCoinFocused: Bool

    private func toBackend(_ s: String) -> String {
        let up = s.buyukHarf(.kod)
        return up.hasSuffix("USDT") ? up : up + "USDT"
    }

    var body: some View {
        VStack{
            Text("MARKET")
        }
//        GeometryReader { geo in
//            ZStack {
//                Color.colorBackgroundDark
//                    .ignoresSafeArea()
//
//                ScrollViewReader { proxy in
//                    VStack(spacing: 0) {
//                        Header(pageName: "CryptoMarket") {
//                            router.pushProfile(from: .crypto)
//                        }
//
//                        ScoreHeading()
//                            .onTapGesture {
//                                withAnimation {
//                                    proxy.scrollTo("top", anchor: .top)
//                                }
//                            }
//
//                        TimeButtons(
//                            intervals: $selectedIntervals,
//                            selectedTime: $selectedTime,
//                            moreAction: {
//                                showIntervals = true
//                            },
//                            onAnyTap: {
//                                withAnimation {
//                                    proxy.scrollTo("top", anchor: .top)
//                                }
//                            }
//                        )
//                        .padding(.leading, normalizeWidth(16))
//                        .padding(.trailing, normalizeWidth(64))
//                        .padding(.top, normalizeHeight(32))
//
//                        FavoritesCoinsAndSearch(
//                            selectedSymbol: $selectedSymbol,
//                            action: {
//                                searchFavorite = true
//                            },
//                            onAnyTap: {
//                                withAnimation {
//                                    proxy.scrollTo("top", anchor: .top)
//                                }
//                            }
//                        )
//                        .padding(.horizontal, normalizeWidth(16))
//                        .padding(.top, normalizeHeight(6))
//
//                        ScrollView(showsIndicators: false) {
//                            LazyVStack(
//                                spacing: 0,
//                                pinnedViews: [.sectionHeaders]
//                            ) {
//                                Color.clear
//                                    .frame(height: 1)
//                                    .id("top")
//
//                                PriceLineChart(
//                                    symbol: "\(selectedSymbol)USDT",
//                                    interval: selectedTime,
//                                    backfillLimit: 100
//                                )
//                                .padding(.horizontal, normalizeWidth(16))
//                                .padding(.top, normalizeHeight(6))
//
//                                CoinAction(
//                                    text: selectedSymbol,
//                                    pnl: formattedPnl(
//                                        marketVM.dayChangePct
//                                    ),
//                                    current: formattedPrice(marketVM.lastPrice)
//                                )
//                                .padding(.top, normalizeHeight(16))
//                                .padding(.horizontal, normalizeWidth(16))
//
//                                LeverageLimitMarket(
//                                    value: $value,
//                                    limitInput: $limitInput,
//                                    selection: $selection,
//                                    marginUsdInput: $marginUsdInput,
//                                    coinValue: $coinValue
//                                )
//
//                                ActionButton(
//                                    shortAction: {
//                                        //Short Action
//                                        orderVM.createOrder(
//                                            symbol: "\(selectedSymbol)USDT",
//                                            side: "SHORT",
//                                            type: selection == 0
//                                                ? "LIMIT" : "MARKET",
//                                            mode: "CRYPTO_MARKET",
//                                            marginUsd: "\(Int(coinValue))",
//                                            price: selection == 0
//                                                ? payloadString(
//                                                    from: limitInput
//                                                ) : nil,
//                                            leverage: Int(value)
//                                        ) {
//                                            handleOrderSuccess()
//                                        }
//                                    },
//                                    longAction: {
//                                        //Long Action
//                                        orderVM.createOrder(
//                                            symbol: "\(selectedSymbol)USDT",
//                                            side: "LONG",
//                                            type: selection == 0
//                                                ? "LIMIT" : "MARKET",
//                                            mode: "CRYPTO_MARKET",
//                                            marginUsd: "\(Int(coinValue))",
//                                            price: selection == 0
//                                                ? payloadString(
//                                                    from: limitInput
//                                                ) : nil,
//                                            leverage: Int(value)
//                                        ) {
//                                            handleOrderSuccess()
//                                        }
//                                    }
//                                )
//                                .disabled(orderVM.isLoadingCreate)
//                                .padding(.top, normalizeWidth(12))
//
//                                Section {
//
//                                    if orderSelection == 0 {
//                                        //MARK: Positions List
//                                        PositionsList()
//                                    } else if orderSelection == 1 {
//                                        //MARK: Orders List
//                                        OrdersList()
//                                    } else {
//                                        TradesList()
//                                    }
//
//                                    Spacer()
//                                } header: {
//                                    HStack {
//                                        UnderlineSegmentedPicker(
//                                            selection: $orderSelection,
//                                            items: [
//                                                "Positions", "Orders", "Trades",
//                                            ]
//                                        )
//
//                                        CloseBearBullButton(
//                                            action: {
//                                                //MARK: Close Bear
//                                            },
//                                            text: "Close\n Bear"
//                                        )
//
//                                        CloseBearBullButton(
//                                            action: {
//                                                //MARK: Close Bull
//                                            },
//                                            text: "Close\n Bull"
//                                        )
//
//                                        CloseBearBullButton(
//                                            action: {
//                                                //MARK: Close All
//                                            },
//                                            text: "Close\n All"
//                                        )
//
//                                    }
//                                    .padding(.horizontal, normalizeWidth(16))
//                                    .padding(.top, normalizeWidth(16))
//                                    .background(Color.colorBackgroundDark)
//                                }
//                            }
//                        }
//                        .id(orderSelection)
//
//                        Spacer()
//                    }
//                }
//            }
//            .onTapGesture {
//                hideKeyboard()
//            }
//            .onAppear {
//                DispatchQueue.main.async{
//                    positionsVM.refreshPositions(targetStatus: "OPEN")
//                    favoritesVM.refreshFavorites()
//
//                    Task {
//                        try? await Task.sleep(nanoseconds: 500_000_000)
//                        positionsVM.refreshPositions(targetStatus: "CLOSED")
//
//                        if orderVM.orders.isEmpty {
//                            orderVM.refreshOrders(targetStatus: "PENDING")
//                        }
//                    }
//
//                    let favoritesSymbols = favoritesVM.favorites.map {
//                        toBackend($0.coin)
//                    }
//                    var allSymbols = Set(favoritesSymbols)
//                    allSymbols.insert("\(selectedSymbol)USDT")
//                    pricesVM.startTracking(symbols: allSymbols)
//
//                }
//            }
//            .onDisappear {
//                isLimitFocused = false
//                isCoinFocused = false
//                orderPlacedSheet = false
//                showIntervals = false
//                searchFavorite = false
//
//                Task.detached {
//                    RealTimeCenter.shared.service.updatePnlPositions([])
//                }
//            }
//            .onChange(of: orderSelection) { _, sel in
//                // Önceki task'ı iptal et (hızlı geçişlerde)
//                selectionDebounceTask?.cancel()
//
//                // 200ms debounce ekle
//                selectionDebounceTask = Task {
//                    try? await Task.sleep(nanoseconds: 200_000_000)  // 200ms
//
//                    guard !Task.isCancelled else { return }
//
//                    await MainActor.run {
//                        handleTabSelection(sel)
//                    }
//                }
//            }
//            .onChange(of: favoritesVM.favorites.map(\.coin)) { _, coins in
//                let set = Set(coins.map(toBackend))
//                if !set.isEmpty {
//                    pricesVM.startTracking(symbols: set)
//                }
//            }
//            .onChange(of: selectedSymbol) { _, sym in
//                pricesVM.startTracking(symbols: ["\(sym)USDT"])
//            }
//            .sheet(isPresented: $searchFavorite) {
//                SearchAndFavoritesSheet(
//                    searchSelection: $searchSelection,
//                    searchText: $searchText
//                )
//                .presentationDragIndicator(.visible)
//            }
//            .sheet(isPresented: $showIntervals) {
//                IntervalsSheet(selected: $selectedIntervals)
//                    .presentationDragIndicator(.visible)
//            }
//            .sheet(
//                isPresented: $orderPlacedSheet,
//                onDismiss: {
//                    orderPlacedSheet = false
//                }
//            ) {
//                Image_TextSheet(
//                    imageName: "success-2",
//                    text: "Order Placed!\n You can view it in Open Orders."
//                )
//                .presentationDetents([.height(normalizeHeight(212))])
//                .presentationDragIndicator(.visible)
//            }
//            .sheet(
//                isPresented: Binding<Bool>(
//                    get: { orderVM.createError != nil },
//                    set: { presented in
//                        if !presented { orderVM.createError = nil }
//                    }
//                ),
//                onDismiss: {
//                    clearAll()
//                }
//            ) {
//                Image_TextSheet(
//                    imageName: "error",
//                    text: (orderVM.createError ?? "Unknown Error")
//                )
//                .presentationDetents([.height(normalizeHeight(212))])
//                .presentationDragIndicator(.visible)
//            }
//        }
    }

}

#Preview {
    CryptoMarket()
        .environmentObject(UserViewModel())
        
        .environmentObject(MarketViewModel())
        .environmentObject(PositionsViewModel())
        .environmentObject(FavoritesViewModel())
        .environmentObject(SymbolSearchViewModel())
}

extension CryptoMarket {

    //MARK: Clear All
    private func clearAll() {
        limitInput = ""
        marginUsdInput = ""
        coinValue = 1
        value = 1
        selection = 1
        isCoinFocused = false
        isLimitFocused = false
    }

    //MARK: Handle Order Success
    private func handleOrderSuccess() {
        userVM.getUserWallet(forceRefresh: true)
        orderVM.refreshOrders(targetStatus: "PENDING", forceRefresh: true)
        positionsVM.refreshPositions(targetStatus: "OPEN", forceRefresh: true)
        clearAll()
        orderPlacedSheet = true
    }

    //MARK: Handle Tab Selection
    private func handleTabSelection(_ selection: Int) {
        switch selection {
        case 0:  // Positions (OPEN)
            // Cache varsa oradan gelir, yoksa network'ten çeker
            positionsVM.refreshPositions(targetStatus: "OPEN")

        case 1:  // Orders (PENDING)
            // Cache varsa oradan gelir, yoksa network'ten çeker
            orderVM.refreshOrders(targetStatus: "PENDING")

        case 2:  // Trades (CLOSED)
            // Cache varsa oradan gelir, yoksa network'ten çeker
            positionsVM.refreshPositions(targetStatus: "CLOSED")

        default:
            break
        }
    }
}
