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
    /// Bağlamsal tutorial — ilk Activity girişinde coachmark turu + ⓘ replay.
    @EnvironmentObject var coachmark: TutorialCoordinator
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel
    // Plan §60 PASS 7 (2026-04-27) — Pro tab AKTİF (showProTab=true PASS 5).
    // Activity tab'ında PnL kartı + CryptoMarket nav section görünür. Mount
    // olunca positionsVM/signalVM/pnlStatsVM scoped observer'lar kurulur
    // (ActivityExtras leaf pattern korunur — body re-render impact minimal).
    private let showExtraModules = true

    var body: some View {

        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            // 2026-07-19 görsel sentez P8 — kimlik ambiyans tint'i: takılı
            // hattın aksanı zeminde %4 statik radyal sıcaklık (CR sezon
            // ambiyansı — kompozisyon milimetrik aynı, yalnız atmosfer).
            IdentityAmbientTint()

            VStack(spacing: 0) {
                /// Top-Navigator — Activity sayfasında eski büyük versiyon
                /// (page title + sync strip + 4 metric). Diğer sayfalar
                /// compact (single-line) HeaderView'ı kullanır.
                HeaderView(
                    avatarUrl: authVM.user?.avatarUrl ?? "Unknown",
                    compact: false
                )
//
                ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    // Coachmark ⓘ replay — Activity'nin header'ı büyük/dolu
                    // (compact:false) olduğu için ⓘ içerik üstüne sağa konur
                    // (header metrikleriyle çakışmaz).
                    HStack {
                        Spacer()
                        CoachmarkReplayButton(screen: .activity)
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(8))

                    // Activity başlangıç hero'su artık StreakHeroCard'ın
                    // içine yedirildi: tek hairline halka, içinde @username
                    // + P1X (count-up) + streak günü. Önceki ayrı identity
                    // card silindi (user: "maxi minimalist, hepsini yedir").
                    StreakHeroCard()
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(16))
                        .coachmarkAnchor("activity.hero")

                    LFAEquipmentSection()
                        .padding(.top, normalizeHeight(16))

                    LFABadgeSection()
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(12))

                    if showExtraModules {
                        ActivityExtrasPnlCard()
                    }

                    InstantComboView()
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(12))
                        .id("activity.core")
                        .coachmarkAnchor("activity.core")

                    if showExtraModules {
                        ActivityExtrasNavSection()
                            .id("activity.nav")
                            .coachmarkAnchor("activity.nav")
                    }
                }
                .onChange(of: coachmark.scrollToken) { _, _ in
                    guard coachmark.activeScreen == .activity,
                          let sid = coachmark.currentStep?.scrollID else { return }
                    withAnimation(.easeInOut(duration: 0.35)) {
                        proxy.scrollTo(sid, anchor: .center)
                    }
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
            if !disclaimerVM.showFirstLaunchModal {
                coachmark.startIfNeeded(.activity)
            }
        }
        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, showing in
            if !showing { coachmark.startIfNeeded(.activity) }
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

// MARK: - Kimlik ambiyans tint'i (P8 — statik, equip-frekanslı)

/// Takılı kimlik hattının aksanını Activity zeminine %4 opacity radyal
/// tint olarak sızdırır. Hat yoksa hiç render olmaz. Tamamen statik —
/// animasyon yalnız hat DEĞİŞİMİNDE tek cross-fade.
private struct IdentityAmbientTint: View {
    @AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""
    // Ryu Etkisi (Dōjō Homeguard) — seans başına İLK Activity açılışında
    // dōjō seni SEÇTİĞİN kimlik olarak selamlar (WR homeguard): ambient
    // tint tek derinleşen nabız atar. Günlük yeniden-bağlanma ritüeli.
    @AppStorage("dojoHomeguardDate") private var homeguardDate: String = ""
    @State private var greetOpacity: Double = 0.04

    private var todayKey: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = TimeZone(identifier: "UTC")
        return f.string(from: Date())
    }

    var body: some View {
        if let line = IdentitySet(rawValue: identityLineRaw) {
            RadialGradient(
                colors: [line.accent.opacity(greetOpacity), .clear],
                center: .top,
                startRadius: 0,
                endRadius: normalizeHeight(420)
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .animation(.easeOut(duration: 0.6), value: identityLineRaw)
            .onAppear {
                // Günde bir, one-shot nabız (0.04→0.09→0.04). Töreni/modalı
                // ezmesin diye deneme anında sakinlik kontrolü.
                guard homeguardDate != todayKey,
                      CelebrationExclusion.quietForAutoPresent else { return }
                homeguardDate = todayKey
                withAnimation(.easeOut(duration: 0.5)) { greetOpacity = 0.09 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation(.easeOut(duration: 0.7)) { greetOpacity = 0.04 }
                }
            }
        }
    }
}

// MARK: - Activity Extras (re-enable için scoped observer host'ları)
// showExtraModules=false iken mount olmaz; positionsVM/signalVM/pnlStatsVM subscription'ları
// LFA-only launch'ta hiç kurulmaz.

private struct ActivityExtrasPnlCard: View {
    @EnvironmentObject var pnlStatsVM: PnlStatsViewModel

    // Dalga 4 P5d — soğuk kart katlaması: hiç pozisyon geçmişi olmayan
    // yeni hesapta (veri nil / tümü sıfır) kart hiç render olmaz;
    // LFACore ilk screenful'a yaklaşır. Daily Return self-gating deseni.
    private var hasSignal: Bool {
        guard let data = pnlStatsVM.pnlStats?.data else { return false }
        return data.pnl24h.percentage != 0 || data.pnl7d.percentage != 0
    }

    var body: some View {
        Group {
            if hasSignal || pnlStatsVM.isLoading {
                ActivityPnl(
                    pnl24h: pnlStatsVM.pnlStats?.data.pnl24h.percentage ?? 0,
                    pnl7d: pnlStatsVM.pnlStats?.data.pnl7d.percentage ?? 0,
                    isLoading: pnlStatsVM.isLoading
                )
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(36))
            }
        }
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
            // ANA EKRAN VİTRİNİ — üç doktrin hattının ilk-bakış sergisi
            // (herkese görünür; Merchant'a inen canlı yol).
            IdentityLinesRail(switchesToTerminal: true)
                .padding(.top, normalizeHeight(16))

            // FAZ-2 — Daily Return kartı (self-gating: server available:false
            // iken EmptyView, layout'ta sıfır iz — dark-launch).
            DailyReturnActivityCard()
                .padding(.top, normalizeHeight(20))

            // Dalga 12 (FAZ-2 quest) — günlük görev şeridi (self-gating,
            // QUESTS_ENABLED kapalıyken sıfır iz).
            QuestStripView()
                .padding(.top, normalizeHeight(14))

            // Community — Order presence (self-gating: Order yoksa/kapalıysa
            // sıfır iz). Aidiyetin her gün görünürlüğü — "yalnız değilsin."
            OrderPresenceCard()
                .padding(.top, normalizeHeight(14))

            DailyChallengeActivityCard()
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(20))
                .onTapGesture {
                    SFXManager.shared.playEnhanced(.tab, haptic: .light)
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

            // Dalga 3 kademelendirme — LFA nav kartı kompakt satır (LFA
            // zaten ekranın üstünde LFACore olarak yaşıyor; üçüz kart
            // tekrarı kırıldı). Daily tam kart, Market dokunulmadı.
            LFAActivityCard(
                onEnter: { router.pushLFA() },
                compact: true
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(12))

            // Faz A — GAME MODULES girişi (self-gating: hiçbir modül
            // available değilken SIFIR iz). LFA kalp — kart LFA'nın ALTINDA.
            GameModulesCard()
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
