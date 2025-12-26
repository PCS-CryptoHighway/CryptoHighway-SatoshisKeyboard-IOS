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
    let onSelectMode: (MainTabView.SuiteMode) -> Void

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
                            handleSelection(mode: .gaming)
                        }
                        MenuOptionRow(
                            title: "CryptoHighway",
                            icon: "cryptohighway2",
                            lockIcon: "LockKey",
                            //                            lockIcon: (userVM.wallet?.solanaPublicKey?.isEmpty ?? true) ? "LockKey" : nil,
                            selected: currentMode == .crypto
                        ) {
                            // handleSelection(mode: .crypto)

                            closeMenu()
                            pushMaintenance(for: "CryptoHighway")
                        }
                        MenuOptionRow(
                            title: "MergeFall",
                            icon: nil,
                            lockIcon: "LockKey",
                            selected: currentMode == .mergeFall
                        ) {
                            handleSelection(mode: .mergeFall)
                            pushMaintenance(for: "MergeFall")
                        }

                        MenuOptionRow(
                            title: "MineRift",
                            icon: nil,
                            lockIcon: "LockKey",
                            selected: currentMode == .mineRift
                        ) {
                            handleSelection(mode: .mineRift)
                            pushMaintenance(for: "MineRift")
                        }

                        MenuOptionRow(
                            title: "FightArena",
                            icon: nil,
                            lockIcon: "LockKey",
                            selected: currentMode == .fightArena
                        ) {
                            handleSelection(mode: .fightArena)
                            pushMaintenance(for: "FightArena")
                        }

                        MenuOptionRow(
                            title: "LFA",
                            icon: nil,
                            lockIcon: "LockKey",
                            selected: currentMode == .lfaGame
                        ) {
                            handleSelection(mode: .lfaGame)
                            pushMaintenance(for: "LFA")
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

    private func closeMenu() {
        withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
            isPresented = false
        }
    }

    private func handleSelection(mode: MainTabView.SuiteMode) {
        closeMenu()
        onSelectMode(mode)  // Ana sayfadaki modu değiştirir
    }

    private func pushMaintenance(for feature: String) {
        DispatchQueue.main.async {
            router.pushMaintenance(
                title: "Coming Soon",
                description:
                    "We’re preparing the \(feature) experience for you. This feature will be available very soon.\n Thank you for your patience!"
            )
        }
    }
}

//Silkroad
//CryptoHighway
//MergeFall
//MineRift
//FightArena
//LFA
