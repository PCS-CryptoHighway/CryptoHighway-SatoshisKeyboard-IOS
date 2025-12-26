//
//  GameSelectionMenu.swift
//  CryptoHighway
//
//  Created by Assistant on 3.09.2025.
//

import SwiftUI

struct GameSelectionMenu: View {
    @Binding var isPresented: Bool
    let selectedGame: MainTabView.GameSelection
//    let onSelectMineRift: () -> Void
//    let onSelectPVPArena: () -> Void
//    let onSelectMergeFall: () -> Void
    let onSelectMarket: () -> Void
//    let onSelectLFA: () -> Void

    private let cardWidth: CGFloat = normalizeWidth(150)
    private let verticalOffset: CGFloat = normalizeHeight(47)
    private let dipDepthFactor: CGFloat = 0.9

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                VStack(spacing: normalizeHeight(8)) {
                    VStack(spacing: normalizeHeight(6)) {
//                        MenuOptionRow(
//                            title: "MineRift",
//                            icon: nil,
//                            selected: selectedGame == .mineRift,
//                        ) {
//                            withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
//                                isPresented = false
//                            }
//                            onSelectMineRift()
//                        }
//                        .overlay(alignment: .trailing) {
//                            if selectedGame == .mineRift {
//                                Image("cryptogames")
//                                    .resizable()
//                                    .renderingMode(.template)
//                                    .scaledToFit()
//                                    .frame(width: normalizeWidth(20), height: normalizeHeight(22))
//                                    .foregroundStyle(Color.colorPrimary1)
//                                    .padding(.trailing, normalizeWidth(10))
//                            }
//                        }

//                        MenuOptionRow(
//                            title: "FightArena",
//                            icon: nil,
//                            selected: selectedGame == .fightArena,
//                        ) {
//                            withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
//                                isPresented = false
//                            }
//                            onSelectPVPArena()
//                        }
//                        .overlay(alignment: .trailing) {
//                            if selectedGame == .fightArena {
//                                Image("cryptogames")
//                                    .resizable()
//                                    .renderingMode(.template)
//                                    .scaledToFit()
//                                    .frame(width: normalizeWidth(20), height: normalizeHeight(22))
//                                    .foregroundStyle(Color.colorPrimary1)
//                                    .padding(.trailing, normalizeWidth(10))
//                            }
//                        }
//
//                        MenuOptionRow(
//                            title: "MergeFall",
//                            icon: nil,
//                            selected: selectedGame == .mergeFall,
//                        ) {
//                            withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
//                                isPresented = false
//                            }
//                            onSelectMergeFall()
//                        }
//                        .overlay(alignment: .trailing) {
//                            if selectedGame == .mergeFall {
//                                Image("cryptogames")
//                                    .resizable()
//                                    .renderingMode(.template)
//                                    .scaledToFit()
//                                    .frame(width: normalizeWidth(20), height: normalizeHeight(22))
//                                    .foregroundStyle(Color.colorPrimary1)
//                                    .padding(.trailing, normalizeWidth(10))
//                            }
//                        }
//                        
                        MenuOptionRow(
                            title: "Market",
                            icon: nil,
                            selected: selectedGame == .market,
                        ) {
                            withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
                                isPresented = false
                            }
                            onSelectMarket()
                        }
                        .overlay(alignment: .trailing) {
                            if selectedGame == .market {
                                Image("cryptogames")
                                    .resizable()
                                    .renderingMode(.template)
                                    .scaledToFit()
                                    .frame(width: normalizeWidth(20), height: normalizeHeight(22))
                                    .foregroundStyle(Color.colorPrimary1)
                                    .padding(.trailing, normalizeWidth(10))
                            }
                        }
                        
//                        MenuOptionRow(
//                            title: "LFA",
//                            icon: nil,
//                            selected: selectedGame == .lfaGame,
//                        ) {
//                            withAnimation(.spring(response: 0.25, dampingFraction: 0.9)) {
//                                isPresented = false
//                            }
//                            onSelectLFA()
//                        }
//                        .overlay(alignment: .trailing) {
//                            if selectedGame == .lfaGame {
//                                Image("cryptogames")
//                                    .resizable()
//                                    .renderingMode(.template)
//                                    .scaledToFit()
//                                    .frame(width: normalizeWidth(20), height: normalizeHeight(22))
//                                    .foregroundStyle(Color.colorPrimary1)
//                                    .padding(.trailing, normalizeWidth(10))
//                            }
//                        }
                    }
                    .padding(.horizontal, normalizeWidth(10))
                    .padding(.bottom, normalizeHeight(12))
                    .padding(.top, normalizeHeight(12))
                }
                .frame(width: cardWidth)
                .background(
                    RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                        .fill(Color.colorSurfaceDark)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.trailing, normalizeWidth(16))
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}

