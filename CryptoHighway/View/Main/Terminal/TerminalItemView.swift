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
            TerminalMerchantsCard(
                pair: vm.selectedPair,
                userItem: vm.isBuyMode ? vm.quoteUserItem : vm.baseUserItem,
                isBuyMode: vm.isBuyMode,
                action: {
                    HapticManager.fire(.tap)
                    vm.showSelectPairSheet = true
                }
            )
            .padding(.top, normalizeHeight(12))
            .zIndex(0)

            TerminalValueCard(
                valueText: vm.numpadValue,
                baseImageUrl: vm.selectedPair?.baseItemImageUrl,
                estimatedText: estimatedTotalText,
                quoteUnit: getQuoteUnit(),
                isLoading: marketplaceVM.isGetMarketQuoteLoading
            )
            .padding(.top, 1)
            .zIndex(1)

            TerminalCashCard(
                isBuyMode: $vm.isBuyMode,
                pair: vm.selectedPair,
                userItem: vm.isBuyMode ? vm.baseUserItem : vm.quoteUserItem,
                valueText: vm.numpadValue,
                estimatedText: estimatedTotalText,
                isLoading: marketplaceVM.isGetMarketQuoteLoading
            )
            .padding(.top, normalizeHeight(4))
            .zIndex(1)

            TerminalCashCardInfo(
                pair: vm.selectedPair,
                snapshot: marketplaceVM.pairSnapshot,
                overridePriceText: vm.limitPriceText,
                onMarketTap: {
                    HapticManager.fire(.tap)
                    priceInfoSheet = true
                },
                onMarketModeSelected: {
                    HapticManager.fire(.selectionChanged)
                    vm.isLimitMode = false
                },
                onSetTap: {
                    HapticManager.fire(.selectionChanged)
                    vm.isLimitMode = true
                    vm.showPriceSheet = true
                },
                isLoading: marketplaceVM.isGetPairSnapshotLoading,
                lastTimerTriggerDate: vm.lastTimerTriggerDate,
                // 2026-05-03 — KRİTİK eksik bağ. isBuyMode geçilmediğinden
                // default `true` kullanılıyor → Sell mode'da bile UI Market'i
                // aktif/Limit'i kilitli gösteriyordu (yasak Market Sell
                // kombinasyonu). Plan §28 kilit semantiği:
                //   BUY  → Market ✓, Limit 🔒
                //   SELL → Limit ✓, Market 🔒
                isBuyMode: vm.isBuyMode
            )
            .padding(.top, 1)
        }
        .padding(.horizontal, normalizeWidth(16))
        // Numpad scroll-içi olduğu için Item bölgesinin minHeight'ı yok;
        // sadece 4 card'in natural yüksekliği. Numpad hemen altında konumlanır,
        // birlikte ekrana sığar.
    }

    private func getQuoteUnit() -> String {
        guard let pair = vm.selectedPair else { return "USD" }
        return pair.quoteAsset == "USD"
            ? "USD" : (pair.quoteItemName ?? pair.quoteAsset)
    }

    private var estimatedTotalText: String? {
        guard let qty = Int(vm.numpadValue), qty > 0 else { return nil }
        guard let quote = marketplaceVM.marketQuote,
            quote.tradePairId == vm.selectedPair?.id
        else { return nil }
        return quote.estimatedTotal
    }
}
