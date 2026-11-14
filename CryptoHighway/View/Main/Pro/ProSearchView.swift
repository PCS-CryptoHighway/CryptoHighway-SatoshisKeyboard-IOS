//
//  ProSearchView.swift
//  🗄 ÖLÜ YÜZEY MÜHÜRÜ (ProSearchView, 2026-11-14 · X232) — bu görünüm hiçbir yerden açılmaz: `ProSearchView(`
//  çağrısı sıfır, rota yok (Pro kapısı 75ecea78'de geri alındı; canlı Pro `CryptoView`). Silinmez (kural 7).
//  CANLANDIRMA ŞARTLARI: (1) GEREK-0159 — beyan (`TradingDisclaimerFooter`) burada kaydırılan içeriğin sonunda;
//  Reader'ın Pro ailesi «sayfanın sonuna» kararı (2026-09-15, `compliance_metin_guard` READER_KARARI) bu dosyaya
//  genişletilmeli ya da beyan `safeAreaInset`e alınmalı. (2) `.signal` satırı (`CryptoTickerRow`) fiyatı yalnız depodan
//  ve tazeyken basar (X232, `x232_pro_liste_fiyat_guard`); `.item`/`.store` dalları ayrıca denetlenmeli.
//

import SwiftUI

struct ProSearchView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @EnvironmentObject var marketVM: MarketViewModel
    @EnvironmentObject var gamesVM: GamesViewModel
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var userVM: UserViewModel

    @State private var searchText = ""
    @State private var selectedItem: StoreItem? = nil
    @State private var activeSheet: ActiveSheet? = nil
    @State private var bidAskText: String = ""
    @State private var note: String = ""

    private var filteredPairs: [PairData] {
        let sorted = marketplaceVM.pairs.sorted {
            (Double($0.volume24h) ?? 0) > (Double($1.volume24h) ?? 0)
        }
        guard !searchText.isEmpty else { return sorted }
        return sorted.filter {
            $0.baseItemName.localizedCaseInsensitiveContains(searchText) ||
            $0.quoteAsset.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var filteredTickers: [Ticker24h] {
        guard !searchText.isEmpty else { return marketVM.allTickers }
        return marketVM.allTickers.filter {
            $0.symbol.localizedCaseInsensitiveContains(searchText)
        }
    }

    private var prompt: String {
        switch router.selectedTerminalTab {
        case .item:    return "Search items..."
        case .store:   return "Search market..."
        case .signal:  return "Search coins..."
        }
    }

    /// Buy/bid hata yönlendirme — `TerminalCaravanView.routePurchaseError`
    /// AYNASI. Metin gerçekten bakiye hatasıysa InsufficientBalance sheet'i;
    /// değilse dürüst toast. "Add Funds" CTA'sı YALNIZ gerçek bakiye
    /// kıtlığında görünür.
    private func routePurchaseError(_ error: String?) {
        guard let error, let item = selectedItem else { return }
        if error.localizedCaseInsensitiveContains("balance")
            || error.localizedCaseInsensitiveContains("insufficient") {
            activeSheet = .insufficientBalance(item: item)
        } else {
            notifyLedgerRefusal(error, title: AppLocale.t("market.err.trade"))
        }
    }

    /// Sessiz başarısızlık yasak: ses + haptik + toast (üç duyu, aynı
    /// koşuldan). Sheet KAPATILMAZ — oyuncu alanları düzeltip yeniden dener.
    private func notifyLedgerRefusal(_ error: String?, title: String) {
        guard let error else { return }
        SFXManager.shared.playEnhanced(ActionSound.error)
        HapticManager.fire(.error)
        NotificationCenter.default.post(
            name: .showInAppToast,
            object: nil,
            userInfo: [
                "title": title,
                "message": error,
                "icon": "exclamationmark.triangle.fill",
                "color": Color.hataMercanHex,
            ]
        )
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
          VStack(spacing: 0) {
            LazyVStack(spacing: normalizeHeight(8)) {
                switch router.selectedTerminalTab {
                case .item:
                    ForEach(filteredPairs) { pair in
                        PairRowItem(pair: pair)
                    }
                case .store:
                    MerchantItems(
                        games: gamesVM.games,
                        selectedSearchIndex: .constant(0),
                        searchText: $searchText,
                        sort: .constant(""),
                        selectedItem: $selectedItem
                    )
                    .onChange(of: selectedItem) { _, new in
                        if let item = new { activeSheet = .itemDetail(item: item) }
                    }
                    // 🔴 HATA DÜRÜSTLÜĞÜ (2026-09-15, diriliş bedeli).
                    //
                    // ESKİSİ HER HATADA "paran yetmedi" DİYORDU: `error != nil`
                    // yeterliydi ve bağlantı kopsa da, ürün satılsa da, sunucu
                    // 500 dönse de oyuncuya **bakiye** sheet'i açılıyordu —
                    // üstelik içinde "Add Funds" CTA'sıyla. Yani oyuncu para
                    // hakkında YANLIŞ bir cümle duyup harcamaya yönlendiriliyordu.
                    //
                    // Canlı ikizi `TerminalCaravanView` bu kusuru İŞLEV #6'da
                    // kapatmıştı; ölü ikiz eski hâliyle duruyordu. İKİZ EKRAN
                    // KURALI: tek yerde kapatılan kusur ikizinde yaşar.
                    .onReceive(storeItemsVM.$buyStoreError) { error in
                        routePurchaseError(error)
                    }
                    .onReceive(storeItemsVM.$bidStoreError) { error in
                        routePurchaseError(error)
                    }
                case .signal:
                    ForEach(filteredTickers, id: \.symbol) { ticker in
                        CryptoTickerRow(ticker: ticker)
                    }
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(16))

            // X232 (GEREK-0137): satır artık biçimli canlı fiyat basıyor → fiyat yüzeyi işaretli. ProView'daki AYNI beyan,
            // sayfanın sonunda (Reader 2026-09-15 yeri). Yüzey ölü (çağıran / rota yok, 75ecea78); dirilirse borçsuz doğar.
            TradingDisclaimerFooter()
                .padding(.bottom, normalizeHeight(16))
          }
        }
        .background(DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")))
        .searchable(text: $searchText, placement: .automatic, prompt: prompt)
        .sheet(item: $activeSheet, onDismiss: { selectedItem = nil }) { sheetType in
            sheetContent(for: sheetType)
        }
    }

    @ViewBuilder
    private func sheetContent(for sheetType: ActiveSheet) -> some View {
        switch sheetType {
        case .itemDetail(let item):
            if FirebaseAuthService.shared.currentUser?.uid == item.sellerId {
                DeleteItemSheet(
                    title: AppLocale.t("market.delete.title"),
                    description: AppLocale.t("market.delete.body"),
                    action: {
                        storeItemsVM.deleteStoreItem(id: item.id) {
                            activeSheet = nil
                            storeItemsVM.loadFirstPage(forceRefresh: true)
                            userVM.getUserItems(forceRefresh: true)
                        }
                    }
                )
            } else {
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
                            storeItemsVM.bidStoreItem(id: item.id, bid: P1XSymbol.gonderim(bidAskText, birim: item.currency)) {
                                activeSheet = nil
                                selectedItem = nil
                            }
                        } else {
                            storeItemsVM.buyStoreItem(id: item.id) {
                                activeSheet = nil
                                userVM.getUserWallet(forceRefresh: true)
                            }
                        }
                    }
                    .toolbar(.hidden, for: .navigationBar)
                }
            }
        case .insufficientBalance(let item):
            // İŞLEV #6 — currency-aware künye (TerminalCaravanView T7 aynası):
            // fiyat kendi para birimiyle; bakiye USD ilanında cüzdan USD'si,
            // item-currency (GOLD vb.) ilanında o item'ın gerçek adedi.
            // PARA İŞARETİ (P1XSymbol.swift) — künyedeki BİRİM adı; backend
            // kodu "USD" ama oyuncunun cüzdanı P1X.
            let purseText: String = P1XSymbol.isSoftCurrency(item.currency)
                ? P1XSymbol.dolar(userVM.wallet?.usdBalance, dil: AppLocale.paraDili)
                // Envanter okunmadıysa "—" (okunamaz rolü); GOLD tek kaynaktan.
                : "\(userVM.esyaAdedi(item.currency).map { "\($0)" } ?? ZeroLaw.unknownTight) \(item.currency)"
            // SAYI POLİTİKASI §7b.2 FACT-4 (maliyet) + FACT-8 (yetersiz bakiye
            // uyarısı) — TerminalCaravanView ile aynı kural, aynı fix.
            InsufficientBalanceSheet(
                itemPrice: P1XSymbol.tutar(item.price, birim: item.currency, dil: AppLocale.paraDili),
                yourBalance: purseText,
                bidAskText: $bidAskText,
                action: {
                    if !bidAskText.isEmpty {
                        storeItemsVM.bidStoreItem(id: item.id, bid: P1XSymbol.gonderim(bidAskText, birim: item.currency)) {
                            activeSheet = nil
                        }
                    }
                },
                addFunds: {
                    activeSheet = nil
                    if P1XSymbol.isSoftCurrency(item.currency) {
                        router.pushLFA()
                    } else {
                        router.pushPurchase(tab: .gold)
                    }
                },
                ctaTitle: P1XSymbol.isSoftCurrency(item.currency)
                    ? AppLocale.t("insufficient.cta.earnP1X")
                    : AppLocale.t("insufficient.cta.getGold")
            )
            .presentationDragIndicator(.visible)
            .onAppear { userVM.getUserWallet() }
        default:
            EmptyView()
        }
    }
}
