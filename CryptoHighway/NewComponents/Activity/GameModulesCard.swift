//
//  GameModulesCard.swift
//  CryptoHighway
//
//  Faz A — Activity > GAME MODULES giriş kartı. Self-gating: hiçbir
//  oyun modülü available değilken EmptyView (SIFIR iz — dark-launch).
//  LFA kalp statüsü korunur: kart LFA kartının ALTINDA yaşar, LFA'dan
//  daha sessiz bir dilde (tek satır + çip; hero yarışı yok).
//

import SwiftUI

struct GameModulesCard: View {
    @EnvironmentObject var router: MainFlowRouter
    @ObservedObject private var arenaVM = FightArenaViewModel.shared

    var body: some View {
        if arenaVM.isAvailable {
            Button {
                hapticFeedback()
                router.pushGamesHub()
            } label: {
                HStack(spacing: normalizeWidth(12)) {
                    ZStack {
                        RoundedRectangle(cornerRadius: normalize(10))
                            .fill(Color.brandCyan.opacity(0.1))
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(10))
                                    .strokeBorder(Color.brandCyan.opacity(0.3), lineWidth: 1)
                            )
                        Image(systemName: "gamecontroller.fill")
                            .font(.system(size: normalize(15), weight: .bold))
                            .foregroundStyle(Color.brandCyan)
                    }
                    .frame(width: normalize(36), height: normalize(36))

                    VStack(alignment: .leading, spacing: 2) {
                        Text(AppLocale.t("activity.gameModules"))
                            .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.brandCyan)
                            .tracking(1.2)

                        Text("The Dōjō is open. Train the reflex, keep the discipline.")
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark2)
                            .lineLimit(1)
                    }

                    Spacer()

                    BrandChip("DŌJŌ LIVE", accent: Color.brandCyan)
                }
                .padding(.horizontal, normalizeWidth(14))
                .padding(.vertical, normalizeHeight(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .fill(Color.deepNavy.opacity(0.45))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(16))
                                .strokeBorder(Color.brandCyan.opacity(0.18), lineWidth: 1)
                        )
                )
            }
            .buttonStyle(LFAPressStyle())
            .padding(.horizontal, normalizeWidth(16))
            .onAppear { arenaVM.fetchIfStale() }
        } else {
            // Karanlık — yalnız fetch dener, layout'ta iz bırakmaz.
            Color.clear
                .frame(height: 0)
                .onAppear { arenaVM.fetchIfStale() }
        }
    }
}
