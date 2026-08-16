import SwiftUI

struct LeaderBoard: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var leaderBoardVM: LeaderBoardViewModel
    @EnvironmentObject var authVM: AuthViewModel
    let context: PageContext

    // UI state
    @State private var period: LBPeriod = .daily
    @State private var module: LBModule = .market
    @State private var silkroadIconVisibility: Bool = true
    @State private var cryptoIconVisibility: Bool = false
    @State private var didBootstrap = false
    // "Hall of Fame" girişte bir kez yaşar — trophy glow + başlık draw-in
    // (WR sezon-crest lobisi damarı; sosyal-kanıt yüzeyi). repeatForever YOK.
    @State private var hallIn = false

    private func applyFilters() {
        let result = LeaderBoardQueryBuilder.buildQueries(
            sourceIsCrypto: (context == .cryptoMarket),
            period: period,
            module: module
        )
        leaderBoardVM.setFilters(title: result.title, queries: result.queries)
    }
    
    private func setupInitialState() {
        if !didBootstrap {
            // Context'e göre default module pre-select.
            // .lfa context: TopNavigatorBar tap (live sync bar) + Side-Navigator → Leaderboards.
            // .cryptoMarket context: Pro tab post-launch.
            // default: LFA-only launch'ta tek active leaderboard `.lfa` (plan §16);
            // trading-pair `.market` post-launch açılınca buraya geri döner.
            switch context {
            case .lfa:           module = .lfa
            case .cryptoMarket:  module = .market
            default:             module = .lfa
            }

            didBootstrap = true
            applyFilters()
        }
    }

    var body: some View {
            ZStack {
                DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

                // 2026-05-04 — Terminal pattern parite: StarfieldBackdrop kaldırıldı.

                VStack(spacing: 0) {
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                    // 2026-05-04 — LFA pages cross-page sticky pair-card.
                    // Sadece LFA context'inde göster (cryptoMarket leaderboard
                    // farklı bir modül; LFA ailesi dışında).
                    if context == .lfa {
                        LFAModeStickyHeader(currentMode: .rank)
                    }

                    // HUD-style title strip
                    HStack(spacing: 6) {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: normalize(13), weight: .bold))
                            .foregroundStyle(Color.brandGold)
                            .shadow(color: Color.brandGold.glowShadow(), radius: hallIn ? normalize(7) : 0)
                        Text(AppLocale.t("leaderboard.hallOfFame"))
                            .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.brandGold)
                            .tracking(hallIn ? 2.5 : 1.2)
                    }
                    .padding(.top, normalizeHeight(8))
                    .opacity(hallIn ? 1 : 0)
                    .offset(y: hallIn ? 0 : normalizeHeight(6))

                    // EKSEN ŞERİDİ (2026-08-12, ADIM 6) — TÜM PARA YOLUNUN
                    // GÜVEN ZEMİNİ.
                    //
                    // Mağazası, VIP'i, abonelikleri ve paketleri olan bir
                    // oyunda "bir şey satın alınamaz" iddiasının TEK kanıt
                    // yüzeyi burasıdır — ve o cümle bugüne dek oyunun HİÇBİR
                    // yerinde yazmıyordu (repo taraması: 0 sonuç). Sıralama
                    // gerçekten çiğ parmak sayısıdır (`lfa.redis.ts:190-200`
                    // → `scoreBN += 1n`); iddia doğru, yalnız söylenmemişti.
                    //
                    // YALNIZ .lfa bağlamında: crypto market tahtası ekonomiyle
                    // sürülür ve orada aynı cümle YANLIŞ olurdu.
                    if context == .lfa {
                        VStack(spacing: normalizeHeight(3)) {
                            Text(LocalizedStringKey("lfa.rank.axis.headline"))
                                .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                                .foregroundStyle(Color.brandCyan.opacity(0.95))
                                .tracking(1.2)
                            Text(LocalizedStringKey("lfa.rank.axis.body"))
                                .font(.system(size: normalize(9), weight: .medium, design: .monospaced))
                                .foregroundStyle(.colorTextDark.opacity(0.45))
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, normalizeWidth(28))
                        }
                        .padding(.top, normalizeHeight(6))
                        .opacity(hallIn ? 1 : 0)
                    }

                    ZStack(alignment: .top) {
                        // Liste
                        LeaderBoardListView(module: module)
                            .padding(.top, normalizeHeight(60))
                            .padding(.bottom, normalizeHeight(72))

                        // Filtre bar
                        LeaderBoardFilterBar(
                            sourceIsCrypto: (context == .cryptoMarket),
                            period: $period,
                            module: $module,
                            silkroadIconVisibility: $silkroadIconVisibility,
                            cryptoIconVisibility: $cryptoIconVisibility,
                            onChanged: { applyFilters() }
                        )
                    }

                    Spacer()
                }
            }
            .ignoresSafeArea(edges: .bottom)
            .onAppear {
                setupInitialState()
                // Tek-atış giriş — trophy glow + başlık tracking draw-in.
                withAnimation(.easeOut(duration: 0.55).delay(0.05)) { hallIn = true }
            }
            .listenToLiveEquity(using: userVM)
            .pageTitle(AppLocale.t("page.leaderboard"))
    }
}

#Preview {
    LeaderBoard(context: .terminal)
        .environmentObject(LeaderBoardViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(SignalViewModel())
}
