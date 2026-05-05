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
                    // 2026-05-04 — User: "Activity sayfasini gorsel olarak
                    // LFACore select sayfalarina yaptigimiz authentic teknikle
                    // uygula." Identity readout (username + P1X) ve Equipment
                    // HStack şimdi LFA pages'in 12pt corner + .colorBlack
                    // .opacity(0.2) authentic frame'inde sunulur. Diğer
                    // section component'leri (LFABadgeSection / ActivityPnl /
                    // InstantComboView / nav holoFrame'ler) kendi rich
                    // chrome'unu korur — onların identity'si zaten card-like.

                    // MARK: Identity & Wallet card
                    VStack(spacing: normalizeHeight(8)) {
                        Text(authVM.user?.username ?? "")
                            .font(.inter(normalize(14), weight: .semibold))
                            .foregroundStyle(.colorTextDark.opacity(0.8))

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
                    }
                    .frame(maxWidth: .infinity)
                    .authenticCard()
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))

                    StreakHeroCard()
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(16))

                    LFAEquipmentSection()
                        .padding(.top, normalizeHeight(16))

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
            // 2026-05-03 — Sıralama: Daily Challenge → Crypto Market → LFA.
            // Üçü de aynı HUD anatomisinde (HoloFrame + hero glyph + monospace
            // tracker + gradient CTA), accent'ler farklı:
            //   • Daily Challenge — .orange (DAILY OP)
            //   • Crypto Market   — .cyan   (MARKET OPS, GAMEPLAY ONLY chip)
            //   • LFA             — .purple (FOCUS LOOP, ultimate flow)
            DailyChallengeActivityCard()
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

            CryptoMarketActivityCard()
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))
                .onTapGesture {
                    hapticFeedback()
                    router.selectedBottomTab = .pro
                    router.activeTab = .pro
                }

            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.colorTextDark.opacity(0.05))
                .padding(.top, normalizeHeight(12))
                .padding(.horizontal, normalizeWidth(16))

            LFAActivityCard(
                onEnter: { router.pushLFA() }
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))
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
        .environmentObject(SignalViewModel())
        .environmentObject(MainFlowRouter())
}
