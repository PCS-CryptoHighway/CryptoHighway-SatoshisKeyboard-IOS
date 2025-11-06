// SearchAndFavoritesSheet.swift
import SwiftUI

struct SearchAndFavoritesSheet: View {
    @EnvironmentObject var favoritesVM: FavoritesViewModel
    @EnvironmentObject var symbolSearchVM: SymbolSearchViewModel
    @StateObject private var pricesVM = PricesViewModel()

    @Binding var searchSelection: Int
    @Binding var searchText: String

    private func toBackend(_ s: String) -> String {
        let up = s.uppercased()
        return up.hasSuffix("USDT") ? up : up + "USDT"
    }
    private func toShort(_ s: String) -> String {
        let up = s.uppercased()
        return up.hasSuffix("USDT") ? String(up.dropLast(4)) : up
    }
    private func priceText(_ backend: String) -> String {
        if let p = pricesVM.price(of: backend) {
            return "$" + formattedPrice(p)
        }
        return "—"
    }
    private func pnlText(_ backend: String) -> String? {
        guard let pct = pricesVM.changePercent(of: backend) else { return nil }
        return formattedPnl(pct)  // ör: "+2.10%"
    }

    var body: some View {
        ZStack {
            Color.colorSurfaceDark.ignoresSafeArea()

            VStack(spacing: 0) {
                // Search
                SearchField(searchText: $searchText)
                    .padding(.top, normalizeHeight(30))
                    .padding(.horizontal, normalizeWidth(16))

                // Segmented
                ScrollableUnderlinePicker(
                    selection: $searchSelection,
                    items: ["Favorites", "New"]
                )
                .padding(.top, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    if searchSelection == 0 {
                        // FAVORITES TAB
                        let allFavCoins = favoritesVM.favorites.map(\.coin)
                        let filteredFavCoins = allFavCoins.filter {
                            matches(searchText, coin: $0)
                        }
                        let backendCoins = filteredFavCoins.map {
                            toBackend($0)
                        }

                        if allFavCoins.isEmpty {
                            // boş durum
                           EmptySearch(text: "No favorites yet!")
                            .padding(.top, normalizeHeight(24))
                        } else if backendCoins.isEmpty {
                            EmptySearch(text: "No favorites yet!")
                             .padding(.top, normalizeHeight(24))
                        } else {
                            LazyVStack(spacing: normalizeHeight(10)) {
                                ForEach(backendCoins, id: \.self) { bsym in
                                    let short = toShort(bsym)  // "BTC"
                                    let price = priceText(bsym)  // "$…"
                                    let pnl = pnlText(bsym)
                                    FavoritesRow(
                                        isFavorite: true,
                                        shortSymbol: short,
                                        pairSuffix: "/USDT",
                                        currentText: price,
                                        pnlText: pnl,
                                        onToggleFavorite: {
                                            favoritesVM.toggleFavorite(
                                                coin: short
                                            )
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.top, normalizeHeight(16))
                        }
                    } else {
                        let results = symbolSearchVM.results
                        if searchText.trimmingCharacters(in: .whitespaces)
                            .isEmpty
                        {
                            EmptySearch(text: "Search a coin.")
                             .padding(.top, normalizeHeight(24))
                        } else if results.isEmpty {
                            EmptySearch(text: "No results!")
                             .padding(.top, normalizeHeight(24))
                        } else {
                            LazyVStack(spacing: normalizeHeight(10)) {
                                ForEach(results, id: \.symbol) { info in

                                    let bsym = info.symbol.uppercased()
                                    let short = toShort(bsym)  // "BTC"
                                    let price = priceText(bsym)  // "$…"
                                    let pnl = pnlText(bsym)  // "+2.10%" veya nil
                                    let fav = favoritesVM.isFavorite(short)

                                    FavoritesRow(
                                        isFavorite: fav,
                                        shortSymbol: short,
                                        pairSuffix: "/USDT",
                                        currentText: price,
                                        pnlText: pnl,
                                        onToggleFavorite: {
                                            favoritesVM.toggleFavorite(
                                                coin: short
                                            )
                                        }
                                    )
                                }
                            }
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.top, normalizeHeight(16))
                        }
                    }
                }
                .animation(nil, value: searchSelection)

                Spacer()
            }
        }
        .onAppear {
            symbolSearchVM.loadIfNeeded()
            favoritesVM.refreshFavorites(forceRefresh: true)

            let favSet = Set(
                favoritesVM.favorites.map(\.coin).map { toBackend($0) }
            )
            if !favSet.isEmpty { pricesVM.startTracking(symbols: favSet) }
        }
        .onChange(of: searchText) { _, q in
            symbolSearchVM.search(q)
            let favSet = Set(
                favoritesVM.favorites.map(\.coin).map { toBackend($0) }
            )
            let resSet = Set(
                symbolSearchVM.results.map { $0.symbol.uppercased() }
            )  // "BTCUSDT"
            let union = favSet.union(resSet)
            pricesVM.stop()
            if !union.isEmpty { pricesVM.startTracking(symbols: union) }
        }
        .onChange(of: favoritesVM.favorites.map(\.coin)) { _, coins in
            let favSet = Set(coins.map { toBackend($0) })
            let resSet = Set(
                symbolSearchVM.results.map { $0.symbol.uppercased() }
            )
            let union = favSet.union(resSet)
            pricesVM.stop()
            if !union.isEmpty { pricesVM.startTracking(symbols: union) }
        }
        .onDisappear {
            pricesVM.stop()
        }
        .presentationDetents([.height(normalizeHeight(635))])
    }

    private func matches(_ query: String, coin: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        if q.isEmpty { return true }  
        let base = coin.uppercased()
        let full = toBackend(coin).uppercased()
        return base.contains(q) || full.contains(q)
    }
}
