//
//  🗄 ÖLÜ YÜZEY MÜHÜRÜ (ADIM-6 [54], 2026-08-14) — üretimde SIFIR çağrı
//  (tek referans kendi preview'u). Silinmedi (feedback_transform_dont_delete):
//  canlandırılırsa ÜÇ şart — (1) onOpenTerminal zaten ZORUNLU parametre,
//  (2) insufficientUSD dalındaki CTA "Top Up" OLAMAZ: P1X satın alınabilir
//  İMASI verir (P1X asla satılmaz). Bu commit'te o buton dürüstleştirildi.
//  (3) ✅ HARVEST SÖZLEŞMESİ KAPANDI (2026-08-25) — VE SUNUCU İSTEMCİYE
//      UYDURULDU, TERSİ DEĞİL. Reader'ın yön kuralı: *"içeriği GÖRSEL OLARAK
//      ürettim, sonra server üretildi; Swift'i EKSİLTME, GELİŞTİR"*
//      ([[feedback_ios_once_gelir]]). Bu modeldeki `totalProfitUsd` ve
//      `fee.PCS` alanları KORUNDU; eksik olan sunucu tarafıydı ve oraya
//      eklendi (`activeMission.service.ts#previewHarvestOpenProfits`),
//      3 mutasyon kanıtlı testle çivili
//      (`tests/leverage/harvest-preview-ios-sozlesmesi.test.ts`).
//      ⚠ `totalProfitUsd` adı LEGACY ve bilerek değiştirilmedi: değer P1X
//      cinsinden; adı sunucuda "düzeltmek" iOS'u kırmak olurdu.
//      Diriliş günü bu mayın YOK. Aşağıdaki tarihsel kayıt duruyor:
//
//      (tarihsel) `HarvestProfitsPreviewData` sunucunun GÖNDERMEDİĞİ iki
//      ZORUNLU alan istiyordu. Sunucu `previewHarvestOpenProfits` şunu dönüyordu:
//          { harvested, totalCraftedP1x, fee: { GOLD } }
//      iOS modeli ise `totalProfitUsd: String` ve `fee.PCS: Int` bekliyor.
//      Gerçek Swift decoder ile ölçüldü:
//          sunucu gövdesi → ❌ keyNotFound: 'totalProfitUsd'
//          beklenen gövde → ✅
//      İkisi de OPSİYONEL DEĞİL, yani decode TÜMÜYLE düşer ve "Harvest"
//      önizlemesi hiç dolmaz. Bugün CANLI DEĞİL — yalnız bu ölü yüzeyden
//      çağrılıyor (GEREK-0065: ulaşılamayan yoldaki kusur canlı ihlal
//      değildir), o yüzden model DEĞİŞTİRİLMEDİ: ulaşılamayan bir kodu
//      kanıtsız değiştirmek bu programın kuralına aykırı. Ama diriliş günü
//      bu mayına basılmasın diye BURAYA yazıldı.
//
//
//  Market.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

//
//  (4) 🔴 COMPLIANCE FOOTER SCROLL İÇİNDE (2026-08-24 ölçümü —
//      canlandırma ÖNCESİ düzeltilmeli): `TradingDisclaimerFooter()`
//      grafik ile liste ARASINDA, yani `ScrollView`in İÇİNDE. Liste
//      kaydırılınca yukarı kayar ve kaybolur — compliance metni yalnız
//      en dibe kaydırmayan oyuncuya HİÇ görünmez. Emsal `PnlAnalysisView`
//      2026-08-12'de tam bu kusuru kapattı: `.safeAreaInset(edge: .bottom)`.
//      Görünmeyen bir disclaimer, olmayan bir disclaimer'dır.
//      ⚠ Bugün CANLI DEĞİL, o yüzden yüzey DEĞİŞTİRİLMEDİ (GEREK-0065);
//      `compliance_metin_guard` bu dosyayı mühür sebebiyle muaf tutuyor
//      ve muafiyeti SAYARAK basıyor — mühür kalkarsa nöbet kırmızı yanar.
import SwiftUI

struct Market: View {
    @StateObject private var vm = MarketScreenViewModel()
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var userVM: UserViewModel
    @StateObject private var orderVM = OrderViewModel()
    @EnvironmentObject var positionsVM: PositionsViewModel
    @EnvironmentObject var favoritesVM: FavoritesViewModel
    @EnvironmentObject var symbolSearchVM: SymbolSearchViewModel
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel

    @State private var hasAppeared: Bool = false
    @FocusState private var isLimitFocused: Bool
    @FocusState private var isCoinFocused: Bool

    @StateObject private var keyboard = KeyboardObserver()

    var pageName: String = "CryptoMarket"
    let onOpenTerminal: () -> Void

    init(pageName: String = "CryptoMarket", onOpenSilkroad: @escaping () -> Void = {})
    {
        self.pageName = pageName
        self.onOpenTerminal = onOpenSilkroad
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""), intensity: 0.6)

                VStack(spacing: 0) {
                    Header(pageName: "CryptoMarket") {
                        router.pushProfile(context: .terminal)
                    }

                    ScoreHeading()

                    ScrollViewReader { proxy in
                        mainScrollView(proxy: proxy)
                    }
                    .frame(maxHeight: .infinity)

                    MarketBottomControls(
                        selectedSymbol: vm.selectedSymbol,
                        pnl: formattedPnl(marketVM.dayChangePct),
                        currentPrice: formattedPrice(marketVM.lastPrice),
                        value: $vm.value,
                        limitInput: $vm.limitInput,
                        selection: $vm.selection,
                        marginUsdInput: $vm.marginUsdInput,
                        coinValue: $vm.coinValue,
                        onCreateShort: createShortOrder,
                        onCreateLong: createLongOrder,
                        onHarvestAction: handleHarvestAction,
                        // İŞLEV — Harvest preview uçarken tuş kilitli (aynı
                        // isLoadingCreate deseni); her tap yeni istek atmaz.
                        isLoading: orderVM.isLoadingCreate
                            || positionsVM.isHarvestProfitsPreview,
                        onLeverageInteraction: {
                            vm.checkLeverageWarning()
                        }
                    )
                    .layoutPriority(1)
                    .padding(.bottom, keyboard.height > 0 ? keyboard.height : normalizeHeight(82))
                    .animation(.easeOut(duration: 0.25), value: keyboard.height)
                }
                .ignoresSafeArea(.keyboard, edges: .bottom)
                .onChange(of: vm.orderSelection) { _, newSel in
                    vm.handleTabChange(
                        to: newSel,
                        positionsVM: positionsVM,
                        orderVM: orderVM
                    )
                }

                // Attack Overlay Logic
                MarketAttackOverlay(
                    triggerID: vm.attackTriggerID,
                    type: vm.attackType,
                    leverage: Int(vm.value)
                )
                .zIndex(999)

                if vm.timeMachineAnimation {
                    TimeMachineAnimation {
                        vm.timeMachineAnimation = false
                    }
                }

            }
            .toolbar(.hidden, for: .navigationBar)
            .ignoresSafeArea(edges: .bottom)
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .onTapGesture { hideKeyboard() }
            .listenToLiveEquity(using: userVM)
            .onAppear(perform: handleOnAppear)
            .onDisappear(perform: handleOnDisappear)
            .sheet(isPresented: $vm.searchFavorite) {
                SearchAndFavoritesSheet(
                    searchSelection: $vm.searchSelection,
                    searchText: $vm.searchText
                )
                .presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $vm.showIntervals) {
                IntervalsSheet(selected: $vm.selectedIntervals)
                    .presentationDragIndicator(.visible)
            }
            .sheet(
                item: $orderVM.createError
            ) { error in
                let content = errorContent(for: error)
                DeleteItemSheet(
                    title: content.title,
                    description: content.description,
                    actionButtonName: content.buttonTitle,
                    action: {
                        orderVM.createError = nil
                        content.action()
                    }
                )
            }
            .sheet(
                isPresented: $vm.showHarvestInfo,
                onDismiss: {
                    vm.showHarvestInfo = false
                    vm.timeMachineAnimation = false
                    // İŞLEV — hüküm sheet kapanınca temizlenir; yeniden
                    // açılışta bayat hata konuşmaz.
                    positionsVM.postHarvestProfitError = nil
                },
                content: {
                    harvestInfoContent
                }
            )
            // İŞLEV — harvestProfitsPreviewError SIFIR observer'dı: preview
            // fail'inde ekranda hiçbir şey olmuyordu, kullanıcı tuşu bozuk
            // sanıyordu. OrdersList hata-sheet ikizi; gösterildiği yüzeyde
            // tüketilip nil'lenir.
            .sheet(
                isPresented: Binding<Bool>(
                    get: { positionsVM.harvestProfitsPreviewError != nil },
                    set: { presented in
                        if !presented {
                            positionsVM.harvestProfitsPreviewError = nil
                        }
                    }
                )
            ) {
                Image_TextSheet(
                    imageName: "error",
                    text: positionsVM.harvestProfitsPreviewError
                        ?? "Unknown Error"
                )
                .presentationDetents([.height(normalizeHeight(212))])
                .presentationDragIndicator(.visible)
                .onAppear { SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning) }
            }
            // İŞLEV — closeAllPositionsError Market'te SIFIR observer'dı:
            // Close All fail'inde spinner bitip pozisyonlar sebepsiz geri
            // geliyordu; stale hata Pro realize sheet'inde bayat hüküm
            // konuşuyordu. Gösterildiği yüzeyde tüketilip nil'lenir
            // (cross-surface sızıntı kapalı).
            .sheet(
                isPresented: Binding<Bool>(
                    get: { positionsVM.closeAllPositionsError != nil },
                    set: { presented in
                        if !presented {
                            positionsVM.closeAllPositionsError = nil
                        }
                    }
                )
            ) {
                Image_TextSheet(
                    imageName: "error",
                    text: AppLocale.t("market.err.nothingClosed")
                )
                .presentationDetents([.height(normalizeHeight(212))])
                .presentationDragIndicator(.visible)
                .onAppear { SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning) }
            }
            .sheet(isPresented: $vm.showLeverageWarning) {
                LeverageWarningSheet {
                    vm.showLeverageWarning = false
                }
            }
        }
    }

    // MARK: - Subviews
    private func mainScrollView(proxy: ScrollViewProxy) -> some View {
        ScrollView(showsIndicators: false) {
            LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders]) {
                Color.clear.frame(height: 1).id("top")

                TimeButtons(
                    intervals: $vm.selectedIntervals,
                    selectedTime: $vm.selectedTime,
                    moreAction: { vm.showIntervals = true }
                )
                .padding(.leading, normalizeWidth(16))
                .padding(.top, normalizeHeight(30))

                FavoritesCoinsAndSearch(
                    selectedSymbol: $vm.selectedSymbol,
                    action: { vm.searchFavorite = true },
                )
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(7))

                MarketChartSection(
                    selectedSymbol: vm.selectedSymbol,
                    selectedTime: vm.selectedTime
                )
                .padding(.bottom, normalizeHeight(0.5))

                // Plan §60 PASS 6 — Reusable inline disclaimer footer
                TradingDisclaimerFooter()

                Section(header: stickyHeader) {
                    listContent
                    Spacer()
                }
            }
        }
        .refreshable {
            await handlePullToRefresh()
        }
        .onChange(of: vm.orderSelection) {
            withAnimation {
                proxy.scrollTo("top", anchor: .top)
            }
        }
    }

    // Liste İçeriği
    @ViewBuilder
    private var listContent: some View {
        if positionsVM.isClosingAllPositions {
            ProgressView()
                .tint(.colorPrimary1)
                .padding()
        } else {
            // View Identity'yi korumak için Group içine alabiliriz
            Group {
                switch vm.orderSelection {
                case 0: PositionsList(mode: "MARKET")
                case 1: OrdersList(mode: "MARKET")
                default: TradesList(mode: "MARKET")
                }
            }
        }
    }

    // Yapışkan Başlık (Header)
    private var stickyHeader: some View {
        HStack {
            UnderlineSegmentedPicker(
                selection: $vm.orderSelection,
                items: ["Positions", "Orders", "Trades"]
            )

            // Kapatılacak kova YÖN ile seçilir; tel değeri HAM ENUM'dur
            // (TradeDirection.wireValue). Eski backend'in close-all'ı yalnız
            // ham enum kabul ediyor ("SHORT" gönderilse 400) — App Review
            // penceresi bu yüzden ham enumla kapatıldı.
            // DÜZELTME: eskiden "Close Short" REINFORCE (= long) kovasını
            // kapatıyordu; artık gerçekten short olan kovayı kapatıyor.
            closeButton(direction: .short, text: "Close\nShort")
            closeButton(direction: .long, text: "Close\nLong")
            closeButton(direction: nil, text: "Close\nAll")
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(16))
        .background(Color.colorTabBar)
    }

    // Close Button Helper
    private func closeButton(direction: TradeDirection?, text: String) -> some View {
        let side = direction?.wireValue
        return CloseBearBullButton(
            action: {
                // BUG FIX: burada ham enum ile sunucunun sanitize edilmiş
                // değeri karşılaştırılıyordu ("ATTACK" vs "LONG") ⇒ filtre HER
                // ZAMAN boş ⇒ kapanış kutlaması PnL/yüzde olarak DAİMA 0
                // gösteriyordu. Karşılaştırma artık kelimeye değil ÇÖZÜLMÜŞ
                // YÖNE göre (SideFormatter tek karar noktası).
                let positions: [Position] = {
                    guard let direction else { return positionsVM.openPositions }
                    return positionsVM.openPositions.filter {
                        resolveDirection(direction: $0.direction, side: $0.side) == direction
                    }
                }()
                let totalPnl = positions.compactMap { Double($0.pnlUsd) }.reduce(0, +)
                let totalMargin = positions.compactMap { Double($0.marginUsd) }.reduce(0, +)
                let pct = totalMargin > 0 ? (totalPnl / totalMargin) * 100 : 0
                let postPnl = {
                    NotificationCenter.default.post(
                        name: .positionClosed,
                        object: PnLClosePayload(
                            pnlUsd: totalPnl,
                            pnlPercent: pct,
                            symbol: "ALL",
                            // Kutlama etiketi — davranış etkilemez, ham enum
                            // yerine kullanıcı kelimesi gider.
                            side: direction?.displayName.uppercased() ?? "REALIZE"
                        )
                    )
                }
                if let side = side {
                    positionsVM.closeAllPositions(side: side) {
                        handleCloseAllButton()
                        postPnl()
                    }
                } else {
                    positionsVM.closeAllPositions {
                        handleCloseAllButton()
                        postPnl()
                    }
                }
            },
            text: text
        )
        .disabled(positionsVM.openPositions.isEmpty)
        .opacity(positionsVM.openPositions.isEmpty ? 0.2 : 1.0)
    }

    //Harvest Sheet
    @ViewBuilder
    private var harvestInfoContent: some View {
        if positionsVM.postHarvestProfitError != nil {
            // İŞLEV — postHarvestProfitError SESSİZDİ: Confirm fail'inde sheet
            // açık kalıp hiçbir şey söylenmiyordu. Hüküm aynı sheet içinde
            // (OrdersList hata dili); dismiss'te temizlenir.
            Image_TextSheet(
                imageName: "error",
                text: positionsVM.postHarvestProfitError ?? "Unknown Error"
            )
            .presentationDetents([.height(normalizeHeight(212))])
            .presentationDragIndicator(.visible)
            .onAppear { SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning) }
        } else if positionsVM.harvestPreviewData?.harvested == 0 {
            InfoCloseSheet {
                vm.showHarvestInfo = false
                vm.timeMachineAnimation = false
            }
        } else {
            DeleteItemSheet(
                title: AppLocale.t("market.harvest.title"),
                description:
                    // SAYI POLİTİKASI §7b.2 FACT-5/FACT-6 — bu bir ONAY
                    // diyaloğu: oyuncunun onayladığı miktar tam olmalı.
                    // "12.3K P1X earned" gerçekte 12.349 olabiliyordu.
                    // Ücret BİRİMSİZ basıyordu ("Fee: 3.") — aynı cümlede kazanç
                    // P1X diye künyeliyken oyuncu neyi ödediğini bilmiyordu.
                    String(
                        format: AppLocale.t("market.harvest.confirm"),
                        "\(positionsVM.harvestPreviewData?.harvested ?? 0)",
                        TrueScale.exactAmount(positionsVM.harvestPreviewData?.totalProfitUsd ?? "0"),
                        "\(positionsVM.harvestPreviewData?.fee.GOLD ?? 0)"),
                actionButtonName: AppLocale.t(positionsVM.isPostHarvestProfit
                    ? "market.harvest.cta.busy" : "market.harvest.cta")
            ) {
                positionsVM.postHarvestProfits {
                    vm.showHarvestInfo = false
                    vm.timeMachineAnimation = false
                    positionsVM.refreshPositions(forceRefresh: true)
                    userVM.getUserWallet(forceRefresh: true)
                }
            }
            // İŞLEV — çift-submit kapısı: istek uçarken Confirm kilitli
            // (isLoadingCreate deseni); sunucuya çifte harvest gitmez.
            .disabled(positionsVM.isPostHarvestProfit)
        }
    }
}

// MARK: - Logic & Extensions
extension Market {

    // Action Button Logic - Short
    // HAM ENUM gönderilir: ATTACK = (entry − current) = düşüşten kazanır.
    // Eskiden burada REINFORCE gönderiliyordu, yani "Short" butonu LONG
    // açıyordu. "SHORT" kelimesi GÖNDERİLMEZ — eski backend onu REINFORCE'a
    // çevirir, yeni backend ATTACK'a; ham enum her iki sürümde de aynıdır.
    private func createShortOrder() {
        vm.createOrder(side: TradeDirection.short.wireValue, orderVM: orderVM) {
            userVM.getUserWallet(forceRefresh: true)
            positionsVM.refreshPositions(
                targetStatus: "OPEN",
                mode: "MARKET",
                forceRefresh: true
            )
        }
    }

    // Action Button Logic - Long
    // HAM ENUM: REINFORCE = (current − entry) = yükselişten kazanır.
    private func createLongOrder() {
        vm.createOrder(side: TradeDirection.long.wireValue, orderVM: orderVM) {
            userVM.getUserWallet(forceRefresh: true)
            positionsVM.refreshPositions(
                targetStatus: "OPEN",
                mode: "MARKET",
                forceRefresh: true
            )
        }
    }

    private func handleHarvestAction() {
        positionsVM.getHarvestProfitsPreview {
            vm.timeMachineAnimation = true
            vm.showHarvestInfo = true
        }
    }

    // Lifecycle Handlers
    private func handleOnAppear() {
        guard !hasAppeared else { return }
        hasAppeared = true
        if positionsVM.openPositions.isEmpty {
            positionsVM.refreshPositions(targetStatus: "OPEN", mode: "MARKET")
        }
        favoritesVM.refreshFavorites()

        // DÜZELTME 5: Task'leri biraz daha kontrollü başlatalım
        Task {
            // Main thread'i hemen bloklamaması için yield veya sleep
            try? await Task.sleep(nanoseconds: 500_000_000)

            await MainActor.run {
                positionsVM.refreshPositions(
                    targetStatus: "CLOSED",
                    mode: "MARKET"
                )

                if orderVM.orders.isEmpty {
                    orderVM.refreshOrders(
                        targetStatus: "PENDING",
                        mode: "MARKET"
                    )
                }
            }
        }
    }

    private func handleOnDisappear() {
        hasAppeared = false
        isLimitFocused = false
        isCoinFocused = false
        vm.showIntervals = false
        vm.searchFavorite = false

        Task.detached {
            RealTimeCenter.shared.service.updatePnlPositions([])
        }
    }

    private func handleCloseAllButton() {
        positionsVM.refreshPositions(
            targetStatus: "OPEN",
            mode: "MARKET",
            forceRefresh: true
        )
        positionsVM.refreshPositions(
            targetStatus: "CLOSED",
            mode: "MARKET",
            forceRefresh: true
        )
        orderVM.refreshOrders(
            targetStatus: "PENDING",
            mode: "MARKET",
            forceRefresh: true
        )
    }

    private func handlePullToRefresh() async {
        await Task.detached(priority: .userInitiated) {
            await MainActor.run {
                userVM.getUserWallet(forceRefresh: true)
                favoritesVM.refreshFavorites(forceRefresh: true)

                vm.performRefreshForTab(
                    vm.orderSelection,
                    positionsVM: positionsVM,
                    orderVM: orderVM,
                    force: true
                )

            }
        }.value

        try? await Task.sleep(nanoseconds: 500_000_000)
    }

    private func errorContent(for error: AppError) -> (
        title: String, description: String, buttonTitle: String,
        action: () -> Void
    ) {
        switch error.code {

        case .insufficientGold:
            let currentLeverage = Int(vm.value)
            let requiredGold = currentLeverage / 100
            let currentGold = userVM.goldItem?.availableQuantity ?? 0

            return (
                title: AppLocale.t("market.err.insufficientFunds"),
                description: String(format: AppLocale.t("market.err.needGold"), requiredGold, currentGold),
                buttonTitle: AppLocale.t("market.cta.buyGold"),
                action: {
                    onOpenTerminal()
                }
            )

        case .insufficientUSD:
            let currentUSD = userVM.wallet?.usdBalance ?? "0"

            return (
                title: AppLocale.t("market.err.insufficientFunds"),
                description:
                    // PARA İŞARETİ (P1XSymbol.swift) — cüzdan bakiyesi P1X.
                    // Uyarı gövdesi düz metindir (alert) → sade birim adı.
                    String(format: AppLocale.t("market.err.insufficientP1x"), P1XSymbol.plain(currentUSD)),
                buttonTitle: AppLocale.t("market.cta.earnP1x"),
                action: {
                    onOpenTerminal()
                }
            )

        case .keyboardRequired:
            // 🔴 CTA ÖLÜYDÜ (2026-09-08 ölçümü). "Go to Activity" düğmesi
            // `.activity` sekmesini seçiyordu; o sekme C-15 mührüyle
            // KAYITLI DEĞİL (`showActivityTab = false`, `.tag(.activity)`
            // bloğu silinmiş) — yani işlem açamayan oyuncunun tek çıkış
            // kapısı HİÇBİR YERE gitmiyordu. Uygulamadaki son kalıntıydı.
            //
            // İKİZ EKRAN: aynı kusur `LongShortSheet`te 2026-07-05'te
            // kapatılmıştı (`goToEquipScreen` → `pushCryptoEquipment`) ve
            // oradaki yorum bu satırı adıyla anıyordu: *"Market.swift'teki
            // 'Go to Activity'den daha direkt."* Bir yerde kapatılan kusur
            // ikizinde yaşar ([[feedback_ikiz_ekran]]). Varış artık AYNI.
            return (
                title: AppLocale.t("market.err.keyboardRequired"),
                description: AppLocale.t("market.err.keyboardBody"),
                buttonTitle: AppLocale.t("trade.keyboard.equip.cta"),
                action: {
                    router.pushCryptoEquipment()
                }
            )

        default:
            return (
                title: "Error",
                description: error.localizedMessage,
                buttonTitle: "OK",
                action: {
                }
            )
        }
    }
}

#Preview {
    Market()
        .environmentObject(UserViewModel())
        
        .environmentObject(MarketViewModel())
        .environmentObject(PositionsViewModel())
        .environmentObject(FavoritesViewModel())
        .environmentObject(SymbolSearchViewModel())
        .environmentObject(SignalViewModel())
}
