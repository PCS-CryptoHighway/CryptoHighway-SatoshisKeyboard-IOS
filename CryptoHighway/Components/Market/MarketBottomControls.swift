//
//  MarketBottomControls.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import SwiftUI

struct MarketBottomControls: View {
    @EnvironmentObject var lfaVM: LFAViewModel

    let selectedSymbol: String
    let pnl: String
    let currentPrice: String

    @Binding var value: Double
    @Binding var limitInput: String
    @Binding var selection: Int
    @Binding var marginUsdInput: String
    @Binding var coinValue: Double

    // Action'lar
    let onCreateShort: () -> Void
    let onCreateLong: () -> Void
    let onHarvestAction: () -> Void

    // Loading State
    let isLoading: Bool

    var onLeverageInteraction: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            CoinAction(text: selectedSymbol, pnl: pnl)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))

            ActionButton(
                shortAction: onCreateShort,
                action: onHarvestAction,
                longAction: onCreateLong
            )
            .disabled(isLoading || !lfaVM.isKeyboardEquipped)
            .opacity(!lfaVM.isKeyboardEquipped ? 0.4 : 1.0)
            .padding(.top, normalizeHeight(12))

            LeverageLimitMarket(
                value: $value,
                limitInput: $limitInput,
                selection: $selection,
                marginUsdInput: $marginUsdInput,
                coinValue: $coinValue,
                onSliderTouch: onLeverageInteraction
            )
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(20))
        }
        .background(Color.colorTabBar)
    }
}
