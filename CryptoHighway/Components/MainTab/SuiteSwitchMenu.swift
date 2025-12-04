//
//  SuiteSwitchMenu.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct SuiteSwitchMenu: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var userVM: UserViewModel
    @Binding var isPresented: Bool
    let currentMode: MainTabView.SuiteMode
    let onSelectSilkroad: () -> Void
    let onSelectCrypto: () -> Void

    private let cardWidth: CGFloat = normalizeWidth(250)
    private let cardCorner: CGFloat = normalize(12)
    private let verticalOffset: CGFloat = normalizeHeight(25)
    private let dipDepthFactor: CGFloat = 0.9

    var body: some View {
        ZStack(alignment: .bottom) {

            VStack(spacing: 0) {
                VStack(spacing: normalizeHeight(8)) {
                    VStack(spacing: normalizeHeight(6)) {
                        MenuOptionRow(
                            title: "Silkroad",
                            icon: "CaretDownFill",
                            selected: currentMode == .gaming
                        ) {
                            withAnimation(
                                .spring(response: 0.25, dampingFraction: 0.9)
                            ) {
                                isPresented = false
                            }
                            onSelectSilkroad()
                        }
                        MenuOptionRow(
                            title: "CryptoHighway",
                            icon: "cryptohighway2",
                            lockIcon: "LockKey",
                            //                            lockIcon: (userVM.wallet?.solanaPublicKey?.isEmpty ?? true) ? "LockKey" : nil,
                            selected: currentMode == .crypto
                        ) {
                            withAnimation(
                                .spring(response: 0.25, dampingFraction: 0.9)
                            ) {
                                isPresented = false
                            }
                            //MARK: CryptoHighway akışı eklendiğinde açılacak
                            //                            if (userVM.wallet?.solanaPublicKey?.isEmpty ?? true){
                            //                                router.pushConnectSolanaWallet()
                            //                            }else{
                            //                                onSelectCrypto()
                            //                            }
                            DispatchQueue.main.async {
                                router.pushMaintenance(
                                    title: "Coming Soon",
                                    description:
                                        "We’re preparing the CryptoHighway experience for you. This feature will be available very soon.\n Thank you for your patience!"
                                )
                            }

                        }
                    }
                    .padding(.horizontal, normalizeWidth(14))
                    .padding(.bottom, normalizeHeight(35))
                    .padding(.top, normalizeHeight(12))
                }
                .frame(width: cardWidth)
                .background(
                    SuiteMenuSVGBackground(depthFactor: dipDepthFactor)
                        .fill(Color.colorSurfaceDark)
                )
                .overlay(
                    SuiteMenuSVGBackground(depthFactor: dipDepthFactor)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
            }
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
        .task {
            userVM.getUserWallet()
        }
    }
}
