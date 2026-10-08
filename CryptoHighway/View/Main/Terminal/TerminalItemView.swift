//
//  TerminalItemView.swift
//  CryptoHighway
//
//  Tek-akış Terminal'de Item bölgesinin görsel kısmı.
//  Tüm orchestration (vm lifecycle, sheet/data/interaction listeners,
//  setupView, handlePairSelection, requestMarketQuote) NewTerminalView'a
//  taşındı; bu view sadece selectedPair'a göre 4 card'ı render eder ve
//  kullanıcı scroll'a başlamadan ekranın büyük kısmını doldurur.
//

import SwiftUI

struct ItemSectionContent: View {
    @ObservedObject var vm: NewTerminalViewModel
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @Binding var priceInfoSheet: Bool

    var body: some View {
        VStack(spacing: 0) {
            // 2026-05-04 — Pro/LFA pair-card pattern parite (4 standalone
            // kart). Eski "Merchants↔Value yapışık + Cash↔CashInfo yapışık"
            // (UnevenRoundedRectangle) yapısı yerine 4 ayrı RoundedRectangle
            // 12pt corner + .colorBlack.opacity(0.2) bg, aralarda 4pt gap.
            // Buy/Sell ↑↓ toggle (TerminalCashCard top overlay) Cash kartının
            // üstünde durmaya devam eder — gap içine taşar (visual continuity).
            TerminalValueCard(
                valueText: vm.numpadValue,
                baseImageUrl: vm.selectedPair?.baseItemImageUrl,
                baseItemCode: vm.selectedPair?.baseItemCode,
                estimatedText: estimatedTotalText,
                quoteUnit: getQuoteUnit(),
                kotaDolar: vm.selectedPair.map { P1XSymbol.isSoftCurrency($0.quoteAsset) } ?? true,
                isLoading: marketplaceVM.isGetMarketQuoteLoading
            )
            .padding(.top, normalizeHeight(4))
            .zIndex(1)
            // terminal.items anchor'ı buraya (kardeş kart) — eskiden
            // ItemSectionContent container'ında idi ve İÇİNDEKİ terminal.swap'ı
            // gölgeliyordu (aynı PreferenceKey, dış anchor içi eziyor → swap'ta
            // sadece fade). De-nested: items value card'da, swap cash card'da.
            .coachmarkAnchor("terminal.items")

            TerminalCashCard(
                isBuyMode: $vm.isBuyMode,
                pair: vm.selectedPair,
                userItem: vm.isBuyMode ? vm.baseUserItem : vm.quoteUserItem,
                adet: vm.isBuyMode ? vm.baseAdedi : vm.quoteAdedi,
                valueText: vm.numpadValue,
                estimatedText: estimatedTotalText,
                isLoading: marketplaceVM.isGetMarketQuoteLoading,
                onSelectPair: {
                    HapticManager.fire(.tap)
                    vm.showSelectPairSheet = true
                }
            )
            .padding(.top, normalizeHeight(4))
            .zIndex(1)
            // terminal.swap anchor'ı artık TOGGLE'ın kendisinde
            // (TerminalCashCard içi) — yeni CGRect-preference sistemi offset'li
            // overlay'i doğru yakalar; kart-geneli spotlight fazla genişti.

            TerminalCashCardInfo(
                pair: vm.selectedPair,
                snapshot: marketplaceVM.pairSnapshot,
                overridePriceText: vm.limitPriceText,
                onMarketTap: {
                    HapticManager.fire(.tap)
                    priceInfoSheet = true
                },
                onSetTap: {
                    HapticManager.fire(.selectionChanged)
                    vm.isLimitMode = true
                    vm.showPriceSheet = true
                },
                isLoading: marketplaceVM.isGetPairSnapshotLoading,
                lastTimerTriggerDate: vm.lastTimerTriggerDate,
                isBuyMode: vm.isBuyMode
            )
            .padding(.top, normalizeHeight(4))
        }
        .padding(.horizontal, normalizeWidth(16))
        // Numpad scroll-içi olduğu için Item bölgesinin minHeight'ı yok;
        // sadece 4 card'in natural yüksekliği. Numpad hemen altında konumlanır,
        // birlikte ekrana sığar.
    }

    private func getQuoteUnit() -> String {
        // Yumuşak para kodu (`"P1X"`, göç öncesi `"USD"`) kısa etiketi "$"
        // (h.34; P1X adı görünmez). NewTerminalView'daki `getQuoteUnit()` ile
        // İKİZDİR; ikisi de aynı geçitten geçer. Sayının kendisi ayrıca ÷100.
        guard let pair = vm.selectedPair else { return P1XSymbol.isaret }
        return P1XSymbol.isSoftCurrency(pair.quoteAsset)
            ? P1XSymbol.isaret : (pair.quoteItemName ?? pair.quoteAsset)
    }

    private var estimatedTotalText: String? {
        guard let qty = Int(vm.numpadValue), qty > 0 else { return nil }
        guard let quote = marketplaceVM.marketQuote,
            quote.tradePairId == vm.selectedPair?.id
        else { return nil }
        return quote.estimatedTotal
    }
}
