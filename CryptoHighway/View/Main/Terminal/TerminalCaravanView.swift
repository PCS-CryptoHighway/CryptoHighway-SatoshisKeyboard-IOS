//
//  TerminalCaravanView.swift
//  CryptoHighway
//
//  Tek-akış Terminal'de Store bölgesinin görsel kısmı (CaravanSection IAP CTA
//  bloğu + Merchant Zone başlığı + arama/filtre + marketplace listesi).
//  Item bölgesinin altında, parent NewTerminalView'in scroll'una embed edilir.
//
//  Marketplace item tap'i NewTerminalView'a delege edilir (`onItemTap`):
//  parent pair lookup + scrollTo("itemSection") yapar. Owner item'lar için
//  delete sheet hâlâ default davranış olarak korunur (callback yoksa).
//

import SwiftUI

struct TerminalCaravanView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var gamesVM: GamesViewModel
    @EnvironmentObject var caravanVM: CaravanViewModel
    @EnvironmentObject var caravanTopupsVM: CaravanTopupsViewModel
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel

    /// Marketplace item tap delegate. nil ise legacy davranış (kendi item ise
    /// delete sheet) çalışır. Tek-akış'ta NewTerminalView bu callback'i set
    /// edip pair seçimi + scroll yönlendirmesini üstlenir.
    var onItemTap: ((StoreItem) -> Void)? = nil

    @State private var selectedSearchIndex: Int = 0
    @State private var searchText: String = ""
    @State private var showSearch: Bool = false
    @State private var sort: String = ""
    @State private var activeSheet: ActiveSheet? = nil
    @State private var selectedItem: StoreItem? = nil

    private let refreshTimer = Timer.publish(every: 8, on: .main, in: .common).autoconnect()

    @State private var price: String = ""
    @State private var quantity: String = "1"
    @State private var total: String = ""
    @State private var note: String = ""

    @FocusState private var searchFocused: Bool

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                if !showSearch {
                    CaravanSection()
                        .padding(.top, normalizeHeight(20))

                    CaravanThresholdHeader()
                        .transition(.move(edge: .top).combined(with: .opacity))
                }

                MerchantSearchFilter(
                    games: gamesVM.games,
                    selectedSearchIndex: $selectedSearchIndex,
                    sort: $sort,
                    showSearch: $showSearch
                )
                .padding(.top, normalizeHeight(20))

                MerchantItems(
                    games: gamesVM.games,
                    selectedSearchIndex: $selectedSearchIndex,
                    searchText: $searchText,
                    sort: $sort,
                    selectedItem: $selectedItem
                )
            }
            .padding(.horizontal, normalizeWidth(16))
            .frame(maxWidth: .infinity, alignment: .top)
            // Tüccar/Merchant bölgesi — düz %60 nötr veil doktrin atmosferini
            // örtüp "kırık" gösteriyordu (kullanıcı raporu); doktrine döner.
            .background { DoctrineAtmosphere() }
            .safeAreaInset(edge: .bottom) {
                if showSearch && onItemTap == nil {
                    // Legacy mode: search bar safeArea'da. Tek-akış'ta parent
                    // NewTerminalView search'i kendi seviyesinde yönetir
                    // (numpad fade-out ile çakışmaması için).
                    searchBar
                }
            }
            .onAppear { setupView() }
            .onDisappear { showSearch = false }
            .onReceive(refreshTimer) { _ in
                guard !showSearch else { return }
                storeItemsVM.gameId = gameIdForCurrentIndex()
                storeItemsVM.loadFirstPage(forceRefresh: true)
            }
            .onChange(of: showSearch) { _, new in
                if new {
                    searchFocused = true
                } else {
                    searchText = ""
                    searchFocused = false
                }
            }
            .onChange(of: selectedSearchIndex, handleSearchChange)
            .onChange(of: selectedItem, handleItemSelection)
            .scrollDismissesKeyboard(.immediately)
            .sheet(item: $activeSheet, onDismiss: { selectedItem = nil }) { sheetType in
                sheetContent(for: sheetType)
            }

            if !showSearch && onItemTap == nil {
                FloatingPlusButton(color: .brand) {
                    HapticManager.fire(.tap)
                    activeSheet = .inventory
                }
                .padding()
            }
        }
    }

    @ViewBuilder
    private var searchBar: some View {
        HStack(spacing: normalizeWidth(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)

                TextField("Search", text: $searchText)
                    .focused($searchFocused)

                if !searchText.isEmpty {
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.colorTextDark.opacity(0.4))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.vertical, normalizeHeight(12))
            .background {
                if #available(iOS 26.0, *) {
                    RoundedRectangle(cornerRadius: 100)
                        .glassEffect()
                } else {
                    RoundedRectangle(cornerRadius: 100)
                        .fill(Color(UIColor.secondarySystemBackground))
                }
            }

            Button {
                HapticManager.fire(.tap)
                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                    showSearch = false
                }
            } label: {
                Image(systemName: "xmark")
                    .resizable()
                    .frame(width: normalizeWidth(18), height: normalizeWidth(18))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .padding(.vertical, normalizeHeight(14))
                    .padding(.horizontal, normalizeWidth(14))
                    .background {
                        if #available(iOS 26.0, *) {
                            Circle()
                                .glassEffect()
                        } else {
                            Circle()
                                .fill(Color(UIColor.secondarySystemBackground))
                        }
                    }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(10))
        .background(.clear)
    }

    private func setupView() {
        DispatchQueue.main.async {
            caravanVM.getCurrentCaravanRotation()
            caravanTopupsVM.load()
            storeItemsVM.gameId = gameIdForCurrentIndex()
            storeItemsVM.loadFirstPage(forceRefresh: true)
            gamesVM.loadFirstPage(forceRefresh: true)
        }
    }

    func gameIdForCurrentIndex() -> String? {
        switch selectedSearchIndex {
        case 1: return "game-1"
        case 2: return "game-2"
        case 3: return "game-3"
        default: return nil
        }
    }

    private func handleSearchChange(_ old: Int, _ new: Int) {
        storeItemsVM.gameId = gameIdForCurrentIndex()
        storeItemsVM.refresh()
    }

    private func handleItemSelection(_ old: StoreItem?, _ new: StoreItem?) {
        guard let item = new else { return }

        // Tek-akış mode: parent (NewTerminalView) tap'i alır → pair seç + scroll.
        if let onItemTap {
            DispatchQueue.main.async { selectedItem = nil }
            onItemTap(item)
            return
        }

        // Legacy mode (destination push'tan açılınca): kendi item'ım ise
        // delete sheet, başkasının pasif (Apple anti-fraud).
        if FirebaseAuthService.shared.currentUser?.uid == item.sellerId {
            activeSheet = .itemDetail(item: item)
        } else {
            DispatchQueue.main.async { selectedItem = nil }
        }
    }

    @ViewBuilder
    private func sheetContent(for sheetType: ActiveSheet) -> some View {
        switch sheetType {
        case .inventory:
            CreateStoreItem { selected in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    activeSheet = .openMerchant(item: selected)
                }
            }

        case .openMerchant(let item):
            OpenMerchant(
                item: item,
                price: $price,
                quantity: $quantity,
                total: $total,
                note: $note,
                cancelAction: { activeSheet = nil },
                listForSaleAction: {
                    storeItemsVM.createStoreItem(
                        userItemId: item.id,
                        price: price,
                        quantity: Int(quantity) ?? 1,
                        note: note
                    ) {
                        activeSheet = nil
                        storeItemsVM.refresh()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            // Item pazara LİSTELENDİ — kasa sesi (haptik zaten var).
                            SFXManager.shared.playEnhanced(.sell)
                            HapticManager.fire(.success)
                            activeSheet = .success
                        }
                    }
                }
            )
            .presentationDragIndicator(.visible)

        case .itemDetail(let item):
            DeleteItemSheet(
                title: "Delete Listing?",
                description:
                    "This will remove your listing from the market.\n You can't undo this action.",
                action: {
                    HapticManager.fire(.heavy)
                    storeItemsVM.deleteStoreItem(id: item.id) {
                        activeSheet = nil
                        storeItemsVM.loadFirstPage(forceRefresh: true)
                        userVM.getUserItems(forceRefresh: true)
                    }
                }
            )

        case .success:
            Image_TextSheet(
                imageName: "success-2",
                text: "Item listed successfully!"
            )
            .presentationDetents([.height(normalizeHeight(212))])
            .presentationDragIndicator(.visible)

        case .insufficientBalance:
            EmptyView()
        }
    }
}

/// MONEY IN — Caravan Threshold: düz "Merchant Zone" etiketi, kuşanılan House'un
/// PRESIDE ettiği bir eşik olur (soğuk-başlangıç kıtlığı → curated exclusivity).
/// Kuşanılmamışsa nötr "MERCHANT ZONE" (mevcut görünüm birebir). Statik, leaf-
/// izole, repeatForever YOK; brandGold yalnız IdentityTitleNameplate'in 5/5 yolu.
private struct CaravanThresholdHeader: View {
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: normalize(16), weight: .bold))
                    .foregroundStyle(worn?.accent ?? Color.brand)
                Text("MERCHANT ZONE")
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Spacer(minLength: 0)
            }
            if let worn {
                // Kuşanılan House bu kervanı SAĞLIYOR — tüccar kuşanılan doktrini
                // KAZANILMIŞ ADIYLA tanır ve ona seslenir (aidiyet anı; transaction
                // değil). Rozet = nameplate (badge); altındaki cümle = tanınma (voice).
                // Unvan accent'te söylenir — brandGold DEĞİL (yalnız 5/5 kazanımda gold).
                VStack(alignment: .leading, spacing: normalizeHeight(3)) {
                    IdentityTitleNameplate(size: 10, showRules: true)
                    (
                        Text("The House provisions the ")
                            .foregroundColor(.colorTextMutedDark2)
                        + Text(worn.title)
                            .foregroundColor(worn.accent)
                        + Text(" — take what your path has earned.")
                            .foregroundColor(.colorTextMutedDark2)
                    )
                    .font(.inter(normalize(10), weight: .medium))
                    .lineLimit(2)
                    .allowsHitTesting(false)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, normalizeHeight(32))
    }
}

#Preview {
    TerminalCaravanView()
        .environmentObject(MainFlowRouter())
        .environmentObject(CaravanViewModel())
        .environmentObject(CaravanTopupsViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(GamesViewModel())
        .environmentObject(UserViewModel())
}
