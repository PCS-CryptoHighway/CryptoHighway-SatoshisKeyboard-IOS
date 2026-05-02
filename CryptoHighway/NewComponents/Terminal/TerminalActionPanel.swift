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
                backgroundColor: vm.isBuyMode ? .brandTunes500 : .colorPrimary2,
                isLoading: vm.isTrading,
                emitDefaultHaptic: false,
                action: {
                    HapticManager.fire(.heavy)
                    vm.validateAndExecuteTrade(
                        marketplaceVM: marketplaceVM,
                        userVM: userVM
                    ) {
                        HapticManager.fire(.success)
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
        .background(Color.colorTabBar)
    }
}
