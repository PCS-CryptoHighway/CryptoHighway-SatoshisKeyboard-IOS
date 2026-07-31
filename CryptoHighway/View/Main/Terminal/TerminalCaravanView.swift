//
//  TerminalCaravanView.swift
//  CryptoHighway
//
//  Tek-akış Terminal'de Store bölgesinin görsel kısmı (CaravanSection IAP CTA
//  bloğu + Merchant Zone başlığı + arama/filtre + marketplace listesi).
//  Item bölgesinin altında, parent NewTerminalView'in scroll'una embed edilir.
//
//  VITRIN-1 işlev kapanışı: marketplace item tap'i ARTIK delege edilmez —
//  owner item DeleteItemSheet, başkasının item'ı BuyItemModal (buy/bid) açar
//  (ProSearchView'deki kanonik akışın birebir taşınması). "+" (listeleme) ve
//  arama tek-akışta da canlıdır.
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
    @State private var bidAskText: String = ""

    @FocusState private var searchFocused: Bool

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                if !showSearch {
                    CaravanSection()
                        .padding(.top, normalizeHeight(20))

                    CaravanThresholdHeader()
                        .transition(.move(edge: .top).combined(with: .opacity))
                } else {
                    // VITRIN-1 — arama onarımı: input alanı tek-akışta hiç
                    // render edilmiyordu (safeAreaInset legacy-only guard'ı;
                    // parent'ta vaat edilen search implementasyonu yoktu).
                    // Scroll-embed'de safeAreaInset ekrana pinlenmez — bar
                    // bölge başında inline gelir.
                    searchBar
                        .padding(.top, normalizeHeight(12))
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
                // Buy/bid hatası → InsufficientBalance sheet (ProSearchView
                // kanonik deseni; error=nil reset'lerinde guard sessiz geçer).
                .onReceive(storeItemsVM.$buyStoreError) { error in
                    if error != nil, let item = selectedItem {
                        activeSheet = .insufficientBalance(item: item)
                    }
                }
                .onReceive(storeItemsVM.$bidStoreError) { error in
                    if error != nil, let item = selectedItem {
                        activeSheet = .insufficientBalance(item: item)
                    }
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            .frame(maxWidth: .infinity, alignment: .top)
            // Tüccar/Merchant bölgesi — düz %60 nötr veil doktrin atmosferini
            // örtüp "kırık" gösteriyordu (kullanıcı raporu); doktrine döner.
            .background { DoctrineAtmosphere() }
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

            // VITRIN-1 — "+" onarımı: eski `onItemTap == nil` guard'ı canlı
            // tek-akış Terminal'de butonu HİÇ render etmiyordu (legacy rota
            // ölüydü) → dükkan açma girişi kayıptı.
            if !showSearch {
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
        // VITRIN-1 — al-sat onarımı: tap sheet makinesine gider. Owner →
        // delete sheet (mevcut davranış korunur), değilse → BuyItemModal
        // (buy/bid). selectedItem sheet kapanana dek dolu kalır —
        // insufficient-balance onReceive'i ve onDismiss temizliği onu okur.
        activeSheet = .itemDetail(item: item)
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
            if FirebaseAuthService.shared.currentUser?.uid == item.sellerId {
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
            } else {
                // VITRIN-1 — satın alma: MEVCUT buyStoreItem/bidStoreItem
                // servisleri; UI deseni ProSearchView'den birebir taşındı.
                NavigationStack {
                    BuyItemModal(
                        itemId: item.itemId,
                        bidAskText: $bidAskText,
                        imageUrl: item.imageUrl,
                        itemCode: item.itemCode,
                        itemText: item.name,
                        itemPrice: item.price,
                        itemCurrency: item.currency,
                        description: item.description,
                        note: $note
                    ) {
                        if !bidAskText.isEmpty {
                            storeItemsVM.bidStoreItem(id: item.id, bid: bidAskText) {
                                activeSheet = nil
                                selectedItem = nil
                            }
                        } else {
                            storeItemsVM.buyStoreItem(id: item.id) {
                                activeSheet = nil
                                userVM.getUserWallet(forceRefresh: true)
                                userVM.getUserItems(forceRefresh: true)
                            }
                        }
                    }
                    .toolbar(.hidden, for: .navigationBar)
                }
            }

        case .success:
            Image_TextSheet(
                imageName: "success-2",
                text: "Item listed successfully!"
            )
            .presentationDetents([.height(normalizeHeight(212))])
            .presentationDragIndicator(.visible)

        case .insufficientBalance(let item):
            InsufficientBalanceSheet(
                itemPrice: item.price,
                yourBalance: userVM.wallet?.usdBalance ?? "0",
                bidAskText: $bidAskText,
                action: {
                    if !bidAskText.isEmpty {
                        storeItemsVM.bidStoreItem(id: item.id, bid: bidAskText) {
                            activeSheet = nil
                        }
                    }
                },
                addFunds: {
                    activeSheet = nil
                    router.pushPurchase(tab: .gold)
                }
            )
            .presentationDragIndicator(.visible)
            .onAppear { userVM.getUserWallet() }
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
                    // Provisioner's Ledger — düz provision cümlesi GERÇEK-VERİ
                    // tanımayla DEĞİŞİR (upgrade, clutter değil): worn unvanı +
                    // persisted combo zirvesi + streak günü + ziyaretler-arası
                    // snapshot diff. Veri/eşik yoksa mevcut nötr cümleye düşer.
                    // Detay aşağıdaki CaravanLedgerLine'da.
                    CaravanLedgerLine(worn: worn)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, normalizeHeight(32))
    }
}

/// MONEY IN — Provisioner's Ledger: kuşanılan House'un düz "provisions the
/// STORMBORN" cümlesini GERÇEK-VERİ tanımayla yükseltir (yeni blok değil, aynı
/// satırın yerine geçer → clutter yok). Üç canlı sinyal, hepsi salt OKUNUR
/// (LFA-freeze — tap-zone/mekaniğe/tap-frekansa SIFIR dokunuş):
///   • worn.title/accent — kuşanılan House unvanı (IdentitySet).
///   • lfaPeakCombo — tüm-zamanların combo zirvesi (LFAPlayView persist eder;
///     yüksek-su-işareti). Eşik-altıysa SAYI GÖSTERİLMEZ → mevcut provision
///     cümlesine düşer (uydurma yok, koşullu render).
///   • lfaLastChainStreak — son streak günü (LFAOmegatsuResultHost persist eder).
/// BİRİKİM: caravanLedgerSeenPeak snapshot'ı — House'un GEÇEN ziyarette deftere
/// işlediği zirve. Bu ziyarette artış varsa "since you last stocked here +N"
/// olarak anlatıya döner, sonra snapshot bir sonraki dönüş için güncellenir
/// (OrderHomecomingBanner deseni). İlk ziyaret sessizce tohumlar. Leaf-izole,
/// repeatForever yok — tek-atış, per-instance computeOnce.
private struct CaravanLedgerLine: View {
    let worn: IdentitySet

    // Salt OKUMA — LFA gameplay'in persist ettiği gerçek rekorlar (yazılmaz).
    @AppStorage("lfaPeakCombo") private var peakCombo: Int = 0
    @AppStorage("lfaLastChainStreak") private var chainStreak: Int = 0

    // Anlamlı bir run eşiği — küçük/silik sayı "X-combo hand" olarak saçma
    // durmasın (sensei ritüelindeki >=100 disiplininin hafif sürümü).
    private let peakFloor = 50
    private let kSeen = "caravanLedgerSeenPeak"

    @State private var climb: Int = 0
    @State private var computed = false

    var body: some View {
        Group {
            if peakCombo >= peakFloor {
                recognition
            } else {
                // Veri yok/eşik altı → mevcut nötr provision cümlesi (uydurma yok).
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
            }
        }
        .allowsHitTesting(false)
        .onAppear(perform: computeOnce)
    }

    private var recognition: some View {
        let peakStr = NumberFormatter.localizedString(
            from: NSNumber(value: peakCombo), number: .decimal)
        return VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            // Birincil tanıma — unvan + gerçek zirve (+ varsa gün sayısı).
            (
                Text("The House keeps a ledger for the ")
                    .foregroundColor(.colorTextMutedDark2)
                + Text(worn.title)
                    .foregroundColor(worn.accent)
                + Text(" — a \(peakStr)-combo hand")
                    .foregroundColor(.colorTextDark)
                + Text(chainStreak > 0
                       ? ", \(chainStreak) day\(chainStreak == 1 ? "" : "s") on the road."
                       : ".")
                    .foregroundColor(.colorTextMutedDark2)
            )
            .font(.inter(normalize(10), weight: .medium))
            .lineLimit(2)

            // BİRİKİM payoff — yalnız geçen ziyaretten bu yana zirve arttıysa.
            if climb > 0 {
                let climbStr = NumberFormatter.localizedString(
                    from: NSNumber(value: climb), number: .decimal)
                (
                    Text("The ledger notes ")
                        .foregroundColor(.colorTextMutedDark2)
                    + Text("+\(climbStr)")
                        .foregroundColor(worn.accent)
                    + Text(" since you last stocked here.")
                        .foregroundColor(.colorTextMutedDark2)
                )
                .font(.inter(normalize(9), weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
            }
        }
    }

    /// Snapshot diff — House'un deftere işlediği önceki zirveyle karşılaştır,
    /// artışı anlatıya çevir, sonra bir sonraki dönüş için güncelle. Tek kez.
    private func computeOnce() {
        guard !computed else { return }
        computed = true
        let d = UserDefaults.standard
        let seen = d.integer(forKey: kSeen)   // 0 = ilk kez (sessiz tohum)
        if seen > 0, peakCombo > seen {
            climb = peakCombo - seen
        }
        d.set(peakCombo, forKey: kSeen)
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
