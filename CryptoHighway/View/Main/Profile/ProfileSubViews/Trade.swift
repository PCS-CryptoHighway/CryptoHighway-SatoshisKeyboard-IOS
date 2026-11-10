import SwiftUI

struct Trade: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @State private var selection: Int = 0
    @State private var selectedTrade: UserStoreItem?
    // Orta pil kendi anahtarını okur (KARAR 57 · 104 b): paylaşımlı "Requests" Friends'in arkadaşlık
    // isteğidir (TR «İstekler»); bu pil eşyaya gelen tekliflerdir (TR «Teklifler»). EN aynı: "Requests".
    let items = ["Trades", "trade.pill.requests", "Your Requests"]

    @State private var acceptSelectedBid: BidStoreItem?
    @State private var rejectSelectedBid: BidStoreItem?
    /// GİDEN teklifin geri çekilmesi — rezerve P1X'i serbest bırakır.
    /// ⚠ Tip `UserStoreBids` (giden), `BidStoreItem` (gelen) DEĞİL — iki
    /// liste iki farklı model taşıyor; karıştırmak derleme hatası verir.
    @State private var cancelSelectedBid: UserStoreBids?

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            // 2026-05-02 — LFALaser scaffolding.
            VStack(spacing: 0) {
                Spacer().frame(height: normalizeHeight(RDLOlcu.altBarPayi))
                StarfieldBackdrop(
                    starCount: 36,
                    height: normalizeHeight(220),
                    accent: Color.brandCyan
                )
                .allowsHitTesting(false)
                Spacer()
            }
            .ignoresSafeArea(edges: .horizontal)

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.system(size: normalize(13), weight: .bold))
                        .foregroundStyle(Color.brandCyan)
                    Text(AppLocale.t("etiket.trade"))
                        .foregroundStyle(Color.brandCyan)
                        .rdlYazi(.bolum)
                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))

                UnderlineSegmentedPicker(
                    selection: $selection,
                    items: items,
                )
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))

                if selection == 0 {
                    contentUserStoreItems
                } else if selection == 1 {
                    contentUserStoreItemsBids
                } else {
                    contentUserStoreBids
                }

                Spacer(minLength: 0)
            }
        }
        .listenToLiveEquity(using: userVM)
        .sheet(
            item: $acceptSelectedBid,
            onDismiss: {
                acceptSelectedBid = nil
            },
            content: { item in
                AcceptOrRejectSheet(
                    text: AppLocale.t("trade.bid.accept.confirm")
                ) {
                    acceptSelectedBid = nil
                } mainAction: {
                    storeItemsVM.acceptBid(id: item.id) {
                        acceptSelectedBid = nil
                        storeItemsVM.refreshUserStoreItemsBids()
                    } onFailure: { message in
                        // rejectBid fix'inin ikizi — SATIŞ kabulü para anıdır,
                        // sessiz asılma yasak.
                        acceptSelectedBid = nil
                        SFXManager.shared.playEnhanced(ActionSound.error)
                        HapticManager.fire(.error)
                        NotificationCenter.default.post(
                            name: .showInAppToast,
                            object: nil,
                            userInfo: [
                                "title": AppLocale.t("trade.fault.acceptBid", value: "Sale didn't settle"),
                                "message": message,
                                "icon": "exclamationmark.triangle.fill",
                                "color": Color.hataMercanHex,
                            ]
                        )
                    }
                }

            }
        )
        .sheet(
            item: $cancelSelectedBid,
            onDismiss: {
                cancelSelectedBid = nil
            },
            content: { item in
                AcceptOrRejectSheet(
                    text: AppLocale.t("trade.bid.cancel.confirm")
                ) {
                    cancelSelectedBid = nil
                } mainAction: {
                    storeItemsVM.cancelBid(id: item.id) {
                        cancelSelectedBid = nil
                        // Geri çekilen teklif GİDEN listede yaşar.
                        storeItemsVM.refreshUserStoreBids()
                    } onFailure: { message in
                        // Sessiz asılma yasak: sheet kapanır, hata söylenir.
                        cancelSelectedBid = nil
                        SFXManager.shared.playEnhanced(ActionSound.error)
                        HapticManager.fire(.error)
                        NotificationCenter.default.post(
                            name: .showInAppToast,
                            object: nil,
                            userInfo: [
                                "title": AppLocale.t("trade.fault.cancelBid"),
                                "message": message,
                                "icon": "exclamationmark.triangle.fill",
                                "color": Color.hataMercanHex,
                            ]
                        )
                    }
                }
            }
        )
        .sheet(
            item: $rejectSelectedBid,
            onDismiss: {
                rejectSelectedBid = nil
            },
            content: { item in
                AcceptOrRejectSheet(
                    text: AppLocale.t("trade.bid.reject.confirm")
                ) {
                    rejectSelectedBid = nil
                } mainAction: {
                    storeItemsVM.rejectBid(id: item.id) {
                        rejectSelectedBid = nil
                        // Reddedilen teklif userStoreItemsBids listesinde yaşar —
                        // yanlış liste (refreshUserStoreBids) tazeleniyordu.
                        storeItemsVM.refreshUserStoreItemsBids()
                    } onFailure: { message in
                        // Sessiz asılma yasak: sheet kapanır, hata söylenir
                        // (notifyLedgerRefusal üç-duyu grameri).
                        rejectSelectedBid = nil
                        SFXManager.shared.playEnhanced(ActionSound.error)
                        HapticManager.fire(.error)
                        NotificationCenter.default.post(
                            name: .showInAppToast,
                            object: nil,
                            userInfo: [
                                "title": AppLocale.t("trade.fault.rejectBid", value: "Rejection didn't settle"),
                                "message": message,
                                "icon": "exclamationmark.triangle.fill",
                                "color": Color.hataMercanHex,
                            ]
                        )
                    }
                }

            }
        )
        .sheet(
            item: $selectedTrade,
            onDismiss: {
                selectedTrade = nil
            },
            content: { item in
                DeleteItemSheet(
                    title: AppLocale.t("market.delete.title"),
                    description: AppLocale.t("market.delete.body"),
                    // Ret eskiden SESSİZDİ (`deleteStoreItemError` burada
                    // okunmuyordu); artık Delete tuşunun altında.
                    hata: storeItemsVM.deleteStoreItemError,
                    action: {
                        storeItemsVM.deleteStoreItem(id: item.id) {
                            selectedTrade = nil
                            storeItemsVM.loadFirstPage(forceRefresh: true)
                            userVM.getUserItems(forceRefresh: true)
                        }
                    }
                )
            }
        )
        .onAppear {
            DispatchQueue.main.async {
                storeItemsVM.loadUserStoreItemsFirstPage(forceRefresh: true)
                storeItemsVM.loadUserStoreItemsBidsFirstPage(forceRefresh: true)
                storeItemsVM.loadUserStoreBidsFirstPage(forceRefresh: true)
            }
        }
        .refreshable {
            storeItemsVM.refreshUserStoreItems()
            storeItemsVM.refreshUserBids()
            storeItemsVM.refreshUserStoreItemsBids()
        }
        // Plan §60 — Pro tab post-launch açıldığında otomatik çalışır
        .pageTitle(AppLocale.t("page.trade"))
    }

    // MARK: - User Bids Content
    @ViewBuilder
    private var contentUserStoreItems: some View {
        if storeItemsVM.isLoadingUserItemsFirstPage
            && storeItemsVM.userStoreItems.isEmpty
        {
            ProgressView().tint(Color.rdlAmberCH)
                .padding(.top, normalizeHeight(24))

        } else if let err = storeItemsVM.userItemsError,
            storeItemsVM.userStoreItems.isEmpty
        {
            VStack(spacing: normalizeHeight(12)) {
                Text(err)
                    .font(.inter(normalize(14), weight: .regular))
                    .foregroundStyle(Color.rdlZararCH)
                    .multilineTextAlignment(.center)
                Button(AppLocale.t("common.retry")) {
                    storeItemsVM.loadUserStoreItemsFirstPage(forceRefresh: true)
                }
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(Color.rdlKazancCH)
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(.top, normalizeHeight(24))

        } else if storeItemsVM.userStoreItems.isEmpty {
            tradeEmptyState(
                title: AppLocale.t("trade.empty.listings.title"),
                message: AppLocale.t("trade.empty.listings.body"),
                cta: AppLocale.t("trade.cta.openMarketplace")
            )

        } else {
            ScrollView {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(storeItemsVM.userStoreItems) { item in
                        TradeItem(
                            tradeText:
                                "\(item.name)",
                            quantity: item.quantity,
                            closeTrade: {
                                selectedTrade = item
                            }
                        )
                        .onAppear {
                            DispatchQueue.main.async {
                                // infinite scroll trigger: son 3 elemana yaklaşınca
                                if item.id
                                    == storeItemsVM.userStoreItems.suffix(3)
                                    .first?
                                    .id
                                {
                                    storeItemsVM.loadMoreUserStoreItems()
                                }
                            }
                        }
                    }

                    if storeItemsVM.isLoadingUserItemsMore {
                        HStack {
                            ProgressView().scaleEffect(0.8)
                            Text(AppLocale.t("trade.loadingMore"))
                                .font(.inter(normalize(12), weight: .regular))
                                .foregroundStyle(Color.rdlSolukAcik)
                        }
                        .padding(.vertical, normalizeHeight(16))
                    } else if storeItemsVM.canLoadMoreUserItems {
                        Button(AppLocale.t("common.retryMore")) {
                            storeItemsVM.loadMoreUserStoreItems()
                        }
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlKazancCH)
                        .buttonStyle(ScaleButtonStyle())
                        .padding(.vertical, normalizeHeight(12))
                    }
                }
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(12))
            }
        }
    }

    @ViewBuilder
    private var contentUserStoreItemsBids: some View {
        if storeItemsVM.isLoadingUserItemsBidsFirstPage
            && storeItemsVM.userStoreItemsBids.isEmpty
        {
            ProgressView().tint(Color.rdlAmberCH)
                .padding(.top, normalizeHeight(24))

        } else if let err = storeItemsVM.userItemsBidsError,
            storeItemsVM.userStoreItemsBids.isEmpty
        {
            VStack(spacing: normalizeHeight(12)) {
                Text(err)
                    .font(.inter(normalize(14), weight: .regular))
                    .foregroundStyle(Color.rdlZararCH)
                    .multilineTextAlignment(.center)
                Button(AppLocale.t("common.retry")) {
                    storeItemsVM.loadUserStoreItemsBidsFirstPage(
                        forceRefresh: true
                    )
                }
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(Color.rdlKazancCH)
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(.top, normalizeHeight(24))

        } else if storeItemsVM.userStoreItemsBids.isEmpty {
            tradeEmptyState(
                title: AppLocale.t("trade.empty.bids.title"),
                message: AppLocale.t("trade.empty.bids.body"),
                cta: AppLocale.t("trade.cta.openMarketplace")
            )

        } else {
            ScrollView {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(storeItemsVM.userStoreItemsBids) { item in
                        InteractiveTradeItem(
                            isInteractive: true,
                            imageName: item.storeItemImageUrl,
                            tradeText:
                                item.storeItemName,
                            // PARA İŞARETİ (P1XSymbol.swift) — teklif künyesi
                            // ham backend kodunu ("USD") basıyordu.
                            price:
                                P1XSymbol.tutar(item.storeItemPrice, birim: item.storeItemCurrency, dil: AppLocale.paraDili),
                            requestPrice: P1XSymbol.tutar(item.bid, birim: item.currency, dil: AppLocale.paraDili),
                            acceptAction: {
                                acceptSelectedBid = item
                            },
                            rejectAction: {
                                rejectSelectedBid = item
                            }
                        )
                        .onAppear {
                            DispatchQueue.main.async {
                                // infinite scroll trigger: son 3 elemana yaklaşınca
                                if item.id
                                    == storeItemsVM.userStoreItemsBids.suffix(3)
                                    .first?.id
                                {
                                    storeItemsVM.loadMoreUserStoreItemsBids()
                                }
                            }
                        }
                    }

                    if storeItemsVM.isLoadingUserItemsBidsMore {
                        HStack {
                            ProgressView().scaleEffect(0.8)
                            Text(AppLocale.t("trade.loadingMore"))
                                .font(.inter(normalize(12), weight: .regular))
                                .foregroundStyle(Color.rdlSolukAcik)
                        }
                        .padding(.vertical, normalizeHeight(16))
                    } else if storeItemsVM.canLoadMoreUserItemsBids {
                        Button(AppLocale.t("common.retryMore")) {
                            storeItemsVM.loadMoreUserStoreItemsBids()
                        }
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlKazancCH)
                        .buttonStyle(ScaleButtonStyle())
                        .padding(.vertical, normalizeHeight(12))
                    }
                }
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(12))
            }
        }
    }

    @ViewBuilder
    private var contentUserStoreBids: some View {
        if storeItemsVM.isLoadingUserStoreBidsFirstPage
            && storeItemsVM.userStoreBids.isEmpty
        {
            ProgressView().tint(Color.rdlAmberCH)
                .padding(.top, normalizeHeight(24))

        } else if let err = storeItemsVM.userStoreBidsError,
            storeItemsVM.userStoreBids.isEmpty
        {
            VStack(spacing: normalizeHeight(12)) {
                Text(err)
                    .font(.inter(normalize(14), weight: .regular))
                    .foregroundStyle(Color.rdlZararCH)
                    .multilineTextAlignment(.center)
                Button(AppLocale.t("common.retry")) {
                    storeItemsVM.loadUserStoreBidsFirstPage(forceRefresh: true)
                }
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(Color.rdlKazancCH)
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(.top, normalizeHeight(24))

        } else if storeItemsVM.userStoreBids.isEmpty {
            tradeEmptyState(
                title: AppLocale.t("trade.empty.outgoing.title"),
                message: AppLocale.t("trade.empty.outgoing.body"),
                cta: AppLocale.t("trade.cta.openMarketplace")
            )

        } else {
            ScrollView {
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(storeItemsVM.userStoreBids) { item in
                        InteractiveTradeItem(
                            imageName: item.storeItemImageUrl,
                            tradeText:
                                item.storeItemName,
                            price:
                                P1XSymbol.tutar(item.storeItemPrice, birim: item.storeItemCurrency, dil: AppLocale.paraDili),
                            requestPrice: P1XSymbol.tutar(item.bid, birim: item.currency, dil: AppLocale.paraDili),
                            // Yalnız AÇIK teklif geri çekilebilir; kapanmış
                            // teklifin rezervi zaten iade edilmiştir.
                            cancelAction: item.status == "PLACED"
                                ? { cancelSelectedBid = item }
                                : nil
                        )
                        .onAppear {
                            DispatchQueue.main.async {
                                // infinite scroll trigger: son 3 elemana yaklaşınca
                                if item.id
                                    == storeItemsVM.userStoreBids.suffix(3)
                                    .first?
                                    .id
                                {
                                    storeItemsVM.loadMoreUserStoreBids()
                                }
                            }
                        }
                    }

                    if storeItemsVM.isLoadingUserStoreBidsMore {
                        HStack {
                            ProgressView().scaleEffect(0.8)
                            Text(AppLocale.t("trade.loadingMore"))
                                .font(.inter(normalize(12), weight: .regular))
                                .foregroundStyle(Color.rdlSolukAcik)
                        }
                        .padding(.vertical, normalizeHeight(16))
                    } else if storeItemsVM.canLoadMoreUserStoreBids {
                        Button(AppLocale.t("common.retryMore")) {
                            storeItemsVM.loadMoreUserStoreBids()
                        }
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlKazancCH)
                        .buttonStyle(ScaleButtonStyle())
                        .padding(.vertical, normalizeHeight(12))
                    }
                }
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(12))
            }
        }
    }

    // Plan §29 launch polish — shared empty state for all 3 Trade
    // segments. Replaces silent "No X Yet!" plain text with branded
    // card + actionable CTA → marketplace tab.
    @ViewBuilder
    private func tradeEmptyState(title: String, message: String, cta: String) -> some View {
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: "tray")
                .font(.system(size: normalize(32), weight: .light))
                .foregroundStyle(Color.rdlSolukIkincil)

            Text(title)
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(Color.rdlMetin.opacity(0.75))

            Text(message)
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(24))

            Button {
                hapticFeedback()
                router.selectedBottomTab = .main
                router.activeTab = .main
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: normalize(11), weight: .semibold))
                    Text(cta)
                        .font(.inter(normalize(11), weight: .black))
                        .skHarfAraligi(1)
                        .skTekSatir()
                }
                .foregroundStyle(Color.rdlVurguUstu)
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(8))
                .background(
                    Capsule().fill(Color.brandCyan)
                )
            }
            .buttonStyle(LFAPressStyle())
            .padding(.top, normalizeHeight(2))
        }
        .padding(.top, normalizeHeight(40))
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    Trade()
        .environmentObject(UserViewModel())
        .environmentObject(StoreItemsViewModel())
}
