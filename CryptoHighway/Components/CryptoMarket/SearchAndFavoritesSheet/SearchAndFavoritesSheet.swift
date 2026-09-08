//
//  🗄 ÖLÜ YÜZEY MÜHÜRÜ (SearchAndFavoritesSheet, 2026-09-08 · PK-surec-15 turu) — bu sheet
//  yalnız `Market.swift`ten ve kendi `#Preview`ından doğuyor. `Market.swift`
//  2026-08-14'te ÖLÜ ilan edildi (üretimde sıfır çağrı, rota yok), yani
//  `SearchAndFavoritesSheet` bugüne kadar **ölü bir ebeveyn sayesinde CANLI sayılıyordu**.
//
//  🔴 KUSUR NÖBETTEYDİ, KODDA DEĞİL: `muhur_envanter_guard` "bir dış dosyada
//  geçiyorsa CANLI" diyordu ve o dış dosyanın kendisinin ölü olup olmadığına
//  bakmıyordu. Canlılık GEÇİŞLİ DEĞİLDİR ([[feedback_var_olmak_anlamli_degil]]).
//  Aynı turda `#Preview` de kullanım sayılmaz oldu — önizleme derleyiciye
//  görünür, OYUNCUYA görünmez; zaten `Market.swift`i ölü ilan eden ÖLÇÜT
//  buydu (PK-surec-15: *"yalnız kendi #Preview'larından doğuyor"*).
//
//  SİLİNMEDİ: Market ekranı bir gün rota kazanırsa bu sheet'ler onunla
//  birlikte döner. DİRİLME ŞARTI: `MainFlowRouter`a `case market` rotası
//  eklenmesi — o gün bu mühür kaldırılır ve yüzey kendi dil/uyum nöbetlerine
//  girer.
//
//
//  SearchAndFavoritesSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct SearchAndFavoritesSheet: View {
    @EnvironmentObject var favoritesVM: FavoritesViewModel
    @EnvironmentObject var symbolSearchVM: SymbolSearchViewModel
    // SİLİNDİ: @EnvironmentObject var pricesVM: PricesViewModel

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
                        // MARK: - FAVORITES TAB
                        let allFavCoins = favoritesVM.favorites.map(\.coin)
                        let filteredFavCoins = allFavCoins.filter {
                            matches(searchText, coin: $0)
                        }
                        let backendCoins = filteredFavCoins.map { toBackend($0) }

                        if allFavCoins.isEmpty {
                            EmptySearch(text: AppLocale.t("market.empty.noFavorites"))
                                .padding(.top, normalizeHeight(24))
                        } else if backendCoins.isEmpty {
                            EmptySearch(text: AppLocale.t("market.empty.noFavorites"))
                                .padding(.top, normalizeHeight(24))
                        } else {
                            LazyVStack(spacing: normalizeHeight(10)) {
                                ForEach(backendCoins, id: \.self) { bsym in
                                    // Yardımcı Container Kullanıyoruz
                                    FavoritesRowContainer(
                                        backendSymbol: bsym,
                                        shortSymbol: toShort(bsym),
                                        isFavorite: true,
                                        favoritesVM: favoritesVM
                                    )
                                }
                            }
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.top, normalizeHeight(16))
                        }
                    } else {
                        // MARK: - NEW (SEARCH) TAB
                        let isSearchEmpty = searchText.trimmingCharacters(in: .whitespaces).isEmpty
                        let displayList = isSearchEmpty ? symbolSearchVM.topCoins : symbolSearchVM.results
                        
                        if symbolSearchVM.isLoadingTopCoins && isSearchEmpty {
                           ProgressView()
                                .padding(.top, normalizeHeight(24))
                        } else if displayList.isEmpty {
                            EmptySearch(text: isSearchEmpty ? "Loading markets..." : "No results!")
                                .padding(.top, normalizeHeight(24))
                        } else {
                            LazyVStack(spacing: normalizeHeight(10)) {
                                ForEach(displayList, id: \.symbol) { info in
                                    let bsym = info.symbol.uppercased()
                                    let short = info.baseAsset.uppercased()
                                    let fav = favoritesVM.isFavorite(short)

                                    // Yardımcı Container Kullanıyoruz
                                    FavoritesRowContainer(
                                        backendSymbol: bsym,
                                        shortSymbol: short,
                                        isFavorite: fav,
                                        favoritesVM: favoritesVM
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
            // SİLİNDİ: pricesVM.startTracking
        }
        .onChange(of: searchText) { _, q in
            symbolSearchVM.search(q)
            // SİLİNDİ: pricesVM.startTracking logicleri
        }
        // SİLİNDİ: .onChange(of: favoritesVM.favorites) logicleri
        .presentationDetents([.height(normalizeHeight(635))])
    }

    private func matches(_ query: String, coin: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if q.isEmpty { return true }
        let base = coin.uppercased()
        let full = toBackend(coin).uppercased()
        return base.contains(q) || full.contains(q)
    }
}

// MARK: - Helper Container
// Bu container PriceStore'u dinler ve PNL bilgisini günceller.
// Fiyat için ise LivePriceText bileşenini kullanır.
struct FavoritesRowContainer: View {
    let backendSymbol: String // Örn: BTCUSDT
    let shortSymbol: String   // Örn: BTC
    let isFavorite: Bool
    @ObservedObject var favoritesVM: FavoritesViewModel
    
    // Store'u dinliyoruz (PNL rengi ve değeri için)
    @ObservedObject private var store = PriceStore.shared
    
    var body: some View {
        let data = store.tickers[backendSymbol]
        let pnlString = data != nil ? formattedPnl(data!.changePercent) : nil
        
        FavoritesRow(
            isFavorite: isFavorite,
            shortSymbol: shortSymbol,
            pairSuffix: "/USDT",
            pnlText: pnlString,
            onToggleFavorite: {
                favoritesVM.toggleFavorite(coin: shortSymbol)
            },
            priceContent: {
                // Fiyat otomatik renklenir ve güncellenir
                LivePriceText(
                    symbol: backendSymbol,
                    font: .dmSans(normalize(14), weight: .semibold)
                )
            }
        )
    }
}
