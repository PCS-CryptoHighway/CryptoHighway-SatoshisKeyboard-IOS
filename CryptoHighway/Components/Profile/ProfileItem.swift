import SwiftUI

struct ProfileItem: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var friendsVM: FriendsViewModel

    enum Section {
        case wallet, tradeAsk, inventory, friends, notifications, none
    }

    var itemImageName: String = "Link"
    var itemTitle: String = ""
    var buttonVisible: Bool = true
    var color: Color = .colorPrimary1
    var onAttach: () -> Void = {}
    var isExpandable: Bool = true
    @Binding var isExpanded: Bool
    var section: Section
    let imageSelection: [String] = ["CaretDownFill", "cryptohighway"]
    var badgeCount: Int = 0
    var onTapAction: () -> Void = {}
    // K4 tekrar kapısı — wallet bölümünde iki para yan yana ilk kez
    // listelenir; kural satırı tık = CurrencyPrimerSheet.
    @State private var showCurrencyPrimer = false

    var body: some View {
        VStack(spacing: 0) {
            headerRow

            if isExpanded {
                sectionView
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: normalize(6))
                .foregroundStyle(.colorSurfaceDark2)
                .animation(.easeInOut(duration: 0.3), value: isExpanded)
                .padding(.horizontal, normalizeWidth(16))
        )
        .clipped()
        .contentShape(Rectangle())
    }

    // MARK: - Header (Nested Button yok!)
    private var headerRow: some View {
        HStack {
            Image(itemImageName)
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                .foregroundStyle(.colorTextMutedDark2)

            Text(LocalizedStringKey(itemTitle))
                .font(.dmSans(normalize(16), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Spacer()

            if buttonVisible {
                Button {
                    hapticFeedback()
                    onAttach()
                } label: {
                    Text("Attach")
                        .font(.dmSans(normalize(12), weight: .bold))
                        .foregroundStyle(.colorBackgroundDark)
                        .padding(.vertical, normalizeHeight(2))
                        .padding(.horizontal, normalizeWidth(10))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(color)
                        )
                }
                .buttonStyle(LFAPressStyle())
            }

            if badgeCount > 0 {
                Text("\(badgeCount)")
                    .font(.inter(normalize(10), weight: .bold))
                    .foregroundStyle(.white)
                    .padding(normalize(6))
                    .background(Circle().fill(Color.red))
                    .padding(.leading, normalizeWidth(4))
            }

            if isExpandable {
                Button {
                    hapticFeedback()
                    withAnimation(.bouncy) {
                        isExpanded.toggle()
                    }
                } label: {
                    Image("CaretDown")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(16),
                            height: normalizeWidth(16)
                        )
                        .foregroundStyle(.colorTextMutedDark2)
                        .rotationEffect(.degrees(isExpanded ? -180 : 0))
                }
                .buttonStyle(LFAPressStyle())
            }

        }
        .padding(.horizontal, normalizeWidth(26))
        .padding(.vertical, normalizeHeight(6))
        .contentShape(Rectangle())
        .onTapGesture {
            // B · KÖPRÜ — Profil satırlarının ORTAK affordance'ı. Buraya konması
            // bilinçli: 11 çağrı yerinin hiçbiri kendi hissini taşımıyor
            // (ölçüldü), tek yerde vermek çift-his riskini de kapatır.
            SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
            onTapAction()
        }
    }

    // MARK: - Section Switch (küçük parçalara bölündü)
    @ViewBuilder
    private var sectionView: some View {
        switch section {
        case .wallet: walletSection
        case .tradeAsk: tradeAskSection
        case .inventory: inventorySection
        case .friends: friendsSection
        case .notifications: notificationsSection
        case .none: EmptyView()
        }
    }

    // MARK: - Wallet
    private var walletSection: some View {
        VStack {
            HStack {
                Text("Balance")
                    .font(.dmSans(normalize(16), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                Spacer()
                Text("\(TrueScale.exactAmount(userVM.wallet?.p1xBalance ?? "0")) P1X")
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .contentTransition(.numericText())
            }
            .padding(.horizontal, normalizeWidth(16))

            HStack {
                Text("GOLD")
                    .font(.dmSans(normalize(16), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                Spacer()
                Text(
                    "\(TrueScale.exact(userVM.goldItem?.availableQuantity ?? 0))"
                )
                .font(.dmSans(normalize(16), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .contentTransition(.numericText())
            }
            .padding(.horizontal, normalizeWidth(16))

            // K4 kural satırı — ScoreHeading reçetesi (7pt mono, sessiz):
            // iki bakiye üst üste listelendi, kural bir dokunuş altında.
            Button {
                hapticFeedback()
                showCurrencyPrimer = true
            } label: {
                Text(LocalizedStringKey("currency.rule.strip"))
                    .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(.colorTextDark.opacity(0.35))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
            }
            .buttonStyle(LFAPressStyle())
            .accessibilityLabel(Text(LocalizedStringKey("currency.rule.title")))
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(2))
        }
        .padding(.horizontal, normalizeWidth(10))
        .padding(.bottom, normalizeHeight(10))
        .sheet(isPresented: $showCurrencyPrimer) {
            CurrencyPrimerSheet()
        }
    }

    // MARK: - Trade & Ask
    private var tradeAskSection: some View {
        VStack(spacing: normalizeHeight(8)) {
            //MARK: CryptoHighway akışı eklendiğinde gelecek.
            //            UnderlineSegmentedImagePicker(
            //                selection: $imageSelectionNumber,
            //                items: imageSelection
            //            )
            if storeItemsVM.isLoadingUserItemsFirstPage
                && storeItemsVM.userStoreItems.isEmpty
            {
                ProgressView().tint(.colorPrimary2)
                    .padding(.top, normalizeHeight(12))
            } else if storeItemsVM.userStoreItems.isEmpty {
                // Adım 6 altın standart — "No Sales Yet!" sebepsiz ve çıkışsızdı;
                // sıfır satışta alttaki "See all" da boş listeye götüren ölü
                // butondu. Tek yönlendiren buton: pazarı aç.
                EmptyListView(
                    title: AppLocale.t("sales.empty.title"),
                    subtitle: AppLocale.t("sales.empty.reason"),
                    actionTitle: AppLocale.t("sales.empty.cta"),
                    action: { router.pushTrade() }
                )
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(8)) {
                        ForEach(storeItemsVM.userStoreItems.prefix(3)) { item in
                            TradeItem(
                                tradeText:
                                    "\(item.name)",
                                quantity: item.quantity,
                                closeTrade: {
                                    router.pushTrade()
                                }
                            )
                        }
                    }
                }
            }

            if !storeItemsVM.userStoreItems.isEmpty {
                UnderlineButton(text: "See all") {
                    router.pushTrade()
                }
            }
        }
    }

    // MARK: - Inventory
    private var inventorySection: some View {
        VStack(spacing: normalizeHeight(8)) {
            if userVM.isLoading {
                ProgressView().tint(.colorPrimary2)
                    .padding(.top, normalizeHeight(12))
            } else if userVM.userItems.isEmpty {
                Text("No Items Yet!")
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
                    .padding(.top, normalizeHeight(12))
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(8)) {
                        ForEach(Array(userVM.userItems.prefix(3))) {
                            item in
                            InventoryItem(
                                imageName: item.imageUrl,
                                itemCode: item.itemCode,
                                title: item.name,
                                description: item.description
                            )
                        }
                    }
                }
            }

            UnderlineButton(text: "See all") {
                router.pushInventory()
            }
        }
    }

    // MARK: - Friends
    private var friendsSection: some View {
        VStack(spacing: normalizeHeight(8)) {
            if friendsVM.isLoadingFirstPage {
                ProgressView().tint(.colorPrimary2)
                    .padding(.top, normalizeHeight(12))
            } else if friendsVM.friends.isEmpty {
                VStack {
                    Text("No friends yet")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)

                    Text("Add players you meet to get matchmaking bonuses.")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(4))
                }
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(8)) {
                        ForEach(Array(friendsVM.friends.prefix(3))) {
                            item in
                            FriendsItem(username: item.username, avatarUrl: item.avatarUrl)
                        }
                    }
                }
            }
            // Bkz. `FeatureGate.friendsSurfaceEnabled` — gönderme yolu
            // olmadan bu giriş gidilecek bir yer vaat ediyor.
            if FeatureGate.friendsSurfaceEnabled {
                UnderlineButton(text: "See all") {
                    router.pushFriends()
                }
            }
        }
    }

    //MARK: - Notifications
    private var notificationsSection: some View {
        VStack(spacing: normalizeHeight(8)) {
            if userVM.isNotificationsLoading {
                ProgressView().tint(.colorPrimary2)
                    .padding(.top, normalizeHeight(12))
            } else if userVM.notificationsItems.isEmpty {
                VStack {
                    Text("No notifications yet")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)

                    Text("You will see notifications here when they are any")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(4))
                }
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(8)) {
                        ForEach(Array(userVM.notificationsItems.prefix(3))) {
                            item in
                            let notificationType = NotificationType(rawValue: item.topic.uppercased()) ?? .system
                            NotificationsItem(
                                imageName: notificationType.iconName,
                                notificationName: item.topic,
                                sentAt: item.sentAt,
                                title: item.title,
                                description: item.body
                            )
                            .padding(.leading, normalizeWidth(26))
                        }
                    }
                }
            }
            UnderlineButton(text: "See all") {
                //MARK: Router
                router.pushNotificationsScreen()
            }
        }
    }
}

#Preview {
    Profile(context: .terminal)
        .environmentObject(UserViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(StoreItemsViewModel())
        .environmentObject(FriendsViewModel())
        .environmentObject(SignalViewModel())
}
