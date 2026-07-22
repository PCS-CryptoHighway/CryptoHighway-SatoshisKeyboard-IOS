//
//  TerminalActionPanel.swift
//  CryptoHighway
//
//  NewTerminalView'in safeAreaInset(.bottom)'una yerleşen Buy/Sell button +
//  TerminalNumpad bloğu. Tek-akış scroll yapısında scroll Item bölgesinden
//  Store bölgesine geçtiğinde fade-out olur (parent kontrol eder).
//

import SwiftUI

struct TerminalActionPanel: View {
    @ObservedObject var vm: NewTerminalViewModel
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @EnvironmentObject var userVM: UserViewModel

    /// Buy/Sell başarılı olduğunda parent'in tetiklemek istediği akış
    /// (örn. requestMarketQuote ve handlePairSelection refresh).
    var onTradeSuccess: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            NewActionButton(
                name: vm.isBuyMode ? "Buy" : "Sell",
                // Maximinimalist semantic trading renkleri (Color.swift token):
                //   BUY (bullish/long action)  → .brandGreen (#10B981)
                //   SELL (bearish/short action) → .brandRed   (#EF4444)
                // Main-Navigator Terminal tab tint'i de aynı renge senkron
                // (router.terminalIsBuyMode → MainTabView.currentTabTint).
                backgroundColor: vm.isBuyMode ? .brandGreen : .brandRed,
                isLoading: vm.isTrading,
                emitDefaultHaptic: false,
                action: {
                    SFXManager.shared.playEnhanced(vm.isBuyMode ? ActionSound.buy : ActionSound.sell)
                    AnalyticsManager.shared.track("trade_submit", props: ["surface": "terminal"])
                    HapticManager.fire(.heavy)
                    vm.validateAndExecuteTrade(
                        marketplaceVM: marketplaceVM,
                        userVM: userVM
                    ) {
                        SFXManager.shared.playEnhanced(ActionSound.win)
                        AnalyticsManager.shared.track("trade_filled", props: ["surface": "terminal"])
                        HapticManager.fire(.success)
                        // Doctrine Signature Strike — dolan trade kuşandığın doktrinin
                        // silahıyla mühürlenir (Bushidō katana / Tempest şimşek / Tetsu
                        // örs). Görsel-only (.win sesi zaten çaldı — çift ses yok).
                        NotificationCenter.default.post(name: .doctrineStrike, object: nil)
                        onTradeSuccess()
                    }
                }
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.bottom, normalizeHeight(10))

            TerminalNumpad(
                input: $vm.numpadValue,
                maxValue: vm.calculateMaxNumpadValue(
                    snapshot: marketplaceVM.pairSnapshot,
                    wallet: userVM.wallet
                )
            )
            .padding(.horizontal, normalizeWidth(16))
        }
        // Doktrin atmosferi — Terminal alt panel (Buy/Sell + numpad) da kuşanılan
        // dünyaya döner; düz colorTabBar arkadaki temalı içerikle çakışıp "kırık"
        // görünüyordu. Yapısal butonlar cyan kalır, yalnız ZEMİN doktrini alır.
        .background { DoctrineAtmosphere() }
    }
}
