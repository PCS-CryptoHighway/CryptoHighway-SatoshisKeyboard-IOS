//
//  ActivityView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.01.2026.
//

import SwiftUI

struct ActivityView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var lfaVM: LFAViewModel
    // Plan §60 PASS 7 (2026-04-27) — Pro tab AKTİF (showProTab=true PASS 5).
    // Activity tab'ında PnL kartı + CryptoMarket nav section görünür. Mount
    // olunca positionsVM/signalVM/pnlStatsVM scoped observer'lar kurulur
    // (ActivityExtras leaf pattern korunur — body re-render impact minimal).
    private let showExtraModules = true

    var body: some View {

        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                /// Top-Navigator — Activity sayfasında eski büyük versiyon
                /// (page title + sync strip + 4 metric). Diğer sayfalar
                /// compact (single-line) HeaderView'ı kullanır.
                HeaderView(
                    avatarUrl: authVM.user?.avatarUrl ?? "Unknown",
                    compact: false
                )
//
                ScrollView(showsIndicators: false) {
                    Text(authVM.user?.username ?? "")
                        .font(.inter(normalize(14), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.8))
                        .padding(.top, normalizeHeight(21))

                    // Animated balance — numericText transition makes
                    // every P1X earn/spend feel responsive. Mono digits
                    // for sci-fi readout consistency.
                    HStack(spacing: 6) {
                        Text(formatToShortNumber(userVM.wallet?.p1xBalance ?? ""))
                            .font(.system(size: normalize(40), weight: .semibold, design: .monospaced))
                            .foregroundStyle(.colorTextDark)
                            .contentTransition(.numericText())
                            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: userVM.wallet?.p1xBalance ?? "")
                        Text("P1X")
                            .font(.inter(normalize(20), weight: .black))
                            .foregroundStyle(Color(hex: "2DD4A8"))
                            .tracking(2)
                    }
                    .padding(.top, normalizeHeight(8))

                    LFAEquipmentSection()
                        .padding(.top, normalizeHeight(24))

                    LFABadgeSection()
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(12))

                    if showExtraModules {
                        ActivityExtrasPnlCard()
                    }

                    InstantComboView()
                        .padding(.horizontal, normalizeHeight(16))
                        .padding(.top, normalizeHeight(12))

                    if showExtraModules {
                        ActivityExtrasNavSection()
                    }
                }
            }

            LFASlashOverlay()
        }
        .onAppear {
            DispatchQueue.main.async {
                userVM.getUserItems()
                userVM.getUserWallet()
                lfaVM.fetchEquippedItems()
            }
            // Plan §59 PASS 2 — page title sol-üst Top-Navigator yukarısı
            router.pageTitle = "Activity"
        }
        .refreshable {
            DispatchQueue.main.async {
                userVM.getUserItems()
                userVM.getUserWallet()
                lfaVM.fetchEquippedItems()
            }
        }
    }
}

// MARK: - Activity Extras (re-enable için scoped observer host'ları)
// showExtraModules=false iken mount olmaz; positionsVM/signalVM/pnlStatsVM subscription'ları
// LFA-only launch'ta hiç kurulmaz.

private struct ActivityExtrasPnlCard: View {
    @EnvironmentObject var pnlStatsVM: PnlStatsViewModel

    var body: some View {
        ActivityPnl(
            pnl24h: pnlStatsVM.pnlStats?.data.pnl24h.percentage ?? 0,
            pnl7d: pnlStatsVM.pnlStats?.data.pnl7d.percentage ?? 0,
            isLoading: pnlStatsVM.isLoading
        )
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(36))
        .onAppear {
            pnlStatsVM.getPnlStats()
        }
    }
}

private struct ActivityExtrasNavSection: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var positionsVM: PositionsViewModel

    var body: some View {
        Group {
            // Plan §60 PASS 7 (2026-04-27) — lorem ipsum placeholder
            // (Apple Guideline 2.1 violation) replaced with real copy.
            // "Implement Signals" → Plan §16.3 Daily Challenge transformation
            // (Signal post-launch ayrı tab değil; LFA daily mission yapısı).
            ActivityCard(
                title: "Daily Challenge",
                description:
                    "Today's mental focus mission.\nEarn extra P1X.",
                openString: "Open",
                openValue: "→",
                imageName: "2gold"
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(20))
            .onTapGesture {
                hapticFeedback()
                router.pushDailyChallenge()
            }

            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.colorTextDark.opacity(0.05))
                .padding(.top, normalizeHeight(12))
                .padding(.horizontal, normalizeWidth(16))

            // Plan §60 PASS 7 — lorem ipsum placeholder replaced with
            // brand-aligned + Apple-compliance hint copy ("Simulated").
            ActivityCard(
                title: "Crypto Market",
                description:
                    "Simulated leverage market.\nVirtual positions only.",
                openString: "Open Positions",
                openValue: "\(positionsVM.openPositions.count)",
                imageName: "crypto_market",
                bgColor: Color(hex: "330909")
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))

            CustomTextButton(
                text: "Open Market",
                action: {
                    router.selectedBottomTab = .pro
                    router.activeTab = .pro
                }
            )
            .padding(.top, normalizeHeight(20))
            .padding(.bottom, normalizeHeight(28))
        }
        .onAppear {
            positionsVM.refreshPositions(forceRefresh: true)
        }
    }
}

#Preview {
    ActivityView()
        .environmentObject(AuthViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(LFAViewModel())
        .environmentObject(LFAStore())
        .environmentObject(PositionsViewModel())
        .environmentObject(PnlStatsViewModel())
        .environmentObject(MainFlowRouter())
}
