//
//  SearchAndFavoritesSheet.swift · CryptoHighway
//
//  ✅ CANLI (2026-09-14) — `Market` ekranıyla birlikte gezinme grafiğine
//  girdi. Tarihçe DURUM.md 21.124'te.
//
//  ⚠ Bu sayfa CANLI fiyat listeliyor: liste başındaki SIMULATED mührü
//    Apple 3.1.5(a) gereğidir ve `simulated_kapsam_guard` onu ölçer.
//
import SwiftUI

struct SearchAndFavoritesSheet: View {
    @EnvironmentObject var favoritesVM: FavoritesViewModel
    @EnvironmentObject var symbolSearchVM: SymbolSearchViewModel
    // SİLİNDİ: @EnvironmentObject var pricesVM: PricesViewModel

    @Binding var searchSelection: Int
    @Binding var searchText: String
    /// X400 (Y-A2) — satıra dokununca seçilen coinin KISA adı («ETH») çağırana gider; çağıran seçer ve sayfayı kapatır
    /// (emsal Pro coin listesi). İki sekmenin satırı da aynı yoldan seçer. `nil` = satır yalnız favori yönetir (eski hâl).
    var onSelect: ((String) -> Void)? = nil

    private func toBackend(_ s: String) -> String {
        let up = s.buyukHarf(.kod)
        return up.hasSuffix("USDT") ? up : up + "USDT"
    }
    
    private func toShort(_ s: String) -> String {
        let up = s.buyukHarf(.kod)
        return up.hasSuffix("USDT") ? String(up.dropLast(4)) : up
    }

    var body: some View {
        ZStack {
            Color.rdlGirdi.ignoresSafeArea()

            VStack(spacing: 0) {
                // Search
                SearchField(searchText: $searchText)
                    .padding(.top, normalizeHeight(32))
                    .padding(.horizontal, normalizeWidth(16))

                // Segmented
                // Onay 290 (1a)+(1b): «Favorites / Favoriler» · «All / Tümü». Seçici `LocalizedStringKey` ile arar;
                // ilk sekme noktalı anahtar (`strings_doctor` C4 cümle-anahtar mandalı 579; emsal `lfa.mode.title.information`),
                // ikincisi var olan `"All"` anahtarı. Bayt okurunki.
                ScrollableUnderlinePicker(
                    selection: $searchSelection,
                    items: ["market.tab.favorites", "All"]
                )
                .padding(.top, normalizeHeight(16))

                // 🔴 SIMULATED İŞARETİ (2026-09-14, Apple 3.1.5(a)).
                //    Bu sayfa CANLI fiyat listeliyor ve Market dirilince
                //    `simulated_kapsam_guard` onu yakaladı — nöbetin kendi
                //    kaydında bu vaka adıyla yazılıydı:
                //    *"SearchAndFavoritesSheet CANLI fiyat listeliyor,
                //    SIMULATED yok."*
                // ⚠ Liste başına TEK mühür: satır başına koymak 200+ satırda
                //    gürültü olur ve okunmayan uyarı, olmayan uyarıdır.
                Text(AppLocale.t("sim.badge"))
                    .rdlYazi(.rozet)   // X390: mühür bir ROZETtir (plan § 0.3 rol kuralı 700 · 10 px; emsal `TerminalValueCard`)
                    .skSatirSarar(dogalEn: true)   // #469: mühür küçülmez, sözcük bölünmez
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, normalizeHeight(6))
                    .accessibilityLabel(AppLocale.t("a11y.simulated"))

                ScrollView(showsIndicators: false) {
                    if searchSelection == 0 {
                        // MARK: - FAVORITES TAB
                        let allFavCoins = favoritesVM.favorites.map(\.coin)
                        let filteredFavCoins = allFavCoins.filter {
                            matches(searchText, coin: $0)
                        }
                        let backendCoins = filteredFavCoins.map { toBackend($0) }

                        // X335 (2026-11-16) — boş liste üç ayrı hâldir: istek sürüyor (çark, «All»
                        // sekmesinin yükleme kalıbı) · istek düştü (hatanın kendi yerelleşmiş sözü) ·
                        // gerçekten favori yok. Önceden üçü de «Henüz favori yok!» diyordu.
                        if allFavCoins.isEmpty && favoritesVM.isLoading {
                            yuklemeCarki
                        } else if allFavCoins.isEmpty, let hata = favoritesVM.errorMessage {
                            EmptySearch(text: hata)
                                .padding(.top, normalizeHeight(24))
                        } else if allFavCoins.isEmpty {
                            EmptySearch(text: AppLocale.t("market.empty.noFavorites"))
                                .padding(.top, normalizeHeight(24))
                        } else if backendCoins.isEmpty {
                            // Onay 290 (1c): favori var, arama eşleşmedi — «Henüz favori yok!» yalnız gerçekten favori yokken.
                            EmptySearch(text: AppLocale.t("market.empty.noMatch"))
                                .padding(.top, normalizeHeight(24))
                        } else {
                            LazyVStack(spacing: normalizeHeight(8)) {
                                ForEach(backendCoins, id: \.self) { bsym in
                                    // Yardımcı Container Kullanıyoruz
                                    FavoritesRowContainer(
                                        backendSymbol: bsym,
                                        shortSymbol: toShort(bsym),
                                        isFavorite: true,
                                        favoritesVM: favoritesVM,
                                        onSelect: onSelect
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
                            yuklemeCarki
                        } else if displayList.isEmpty {
                            // Onay 290 (1c)+(1d): iki söz tablodan (`EmptySearch` `Text(String)` yerelleştirmez).
                            EmptySearch(text: isSearchEmpty ? AppLocale.t("market.search.loading") : AppLocale.t("market.empty.noMatch"))
                                .padding(.top, normalizeHeight(24))
                        } else {
                            LazyVStack(spacing: normalizeHeight(8)) {
                                ForEach(displayList, id: \.symbol) { info in
                                    let bsym = info.symbol.buyukHarf(.kod)
                                    let short = info.baseAsset.buyukHarf(.kod)
                                    let fav = favoritesVM.isFavorite(short)

                                    // Yardımcı Container Kullanıyoruz
                                    FavoritesRowContainer(
                                        backendSymbol: bsym,
                                        shortSymbol: short,
                                        isFavorite: fav,
                                        favoritesVM: favoritesVM,
                                        onSelect: onSelect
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
            // X338: satırların 24 sa yüzdesi depodan; yoklama (Pro / açık pozisyon) kapalıyken depo onu hiç okumuyordu.
            PriceTickService.shared.yuzdeleriOku()
            // SİLİNDİ: pricesVM.startTracking
        }
        .onChange(of: searchText) { _, q in
            symbolSearchVM.search(q)
            // SİLİNDİ: pricesVM.startTracking logicleri
        }
        // SİLİNDİ: .onChange(of: favoritesVM.favorites) logicleri
        .presentationDetents([.height(normalizeHeight(635))])
    }

    /// X335 — sayfanın TEK yükleme çarkı; iki sekme de bunu çizer (`tek_yukleme_dili`: yeni ad-hoc çark yok).
    private var yuklemeCarki: some View {
        ProgressView()
            .padding(.top, normalizeHeight(24))
    }

    private func matches(_ query: String, coin: String) -> Bool {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).buyukHarf(.kod)
        if q.isEmpty { return true }
        let base = coin.buyukHarf(.kod)
        let full = toBackend(coin).buyukHarf(.kod)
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
    /// X400 — satırın seçimi (sayfanın `onSelect`i; kısa ad).
    var onSelect: ((String) -> Void)? = nil
    
    // Store'u dinliyoruz (PNL rengi ve değeri için)
    @ObservedObject private var store = PriceStore.shared
    
    var body: some View {
        let data = store.tickers[backendSymbol]
        // X338: yüzde bilinmiyorsa (depoda yok ya da henüz okunmadı) «—» — eskiden bilinmeyen 0 «%0,00» basılıyordu.
        let pnlString = data?.changePercent.map { formattedPnl($0, dil: AppLocale.paraDili) } ?? "—"
        
        FavoritesRow(
            isFavorite: isFavorite,
            shortSymbol: shortSymbol,
            pairSuffix: "/USDT",
            pnlText: pnlString,
            onToggleFavorite: {
                favoritesVM.toggleFavorite(coin: shortSymbol)
            },
            onSelect: onSelect.map { sec in { sec(shortSymbol) } },
            priceContent: {
                // Fiyat otomatik renklenir ve güncellenir
                LivePriceText(
                    symbol: backendSymbol,
                    font: .inter(normalize(14), weight: .semibold)
                )
            }
        )
    }
}
