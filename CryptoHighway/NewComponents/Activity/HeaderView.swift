//
//  HeaderView.swift — Top-Navigator (LEGACY WRAPPER)
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.02.2026.
//
//  ⚠️ Bu struct artık eski avatar/gold/p1x layout'unu RENDER ETMEZ.
//  29 callsite'de imza korunsun diye `HeaderView(avatarUrl:)` API'si kalıyor —
//  ama içeriği `TopNavigatorBar`'a delegate ediyor (transform, not delete).
//  avatarUrl parametresi backward-compat için kabul edilir, ignore edilir.
//

import SwiftUI

struct HeaderView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var realTimeVM: RealTimeViewModel
    @Environment(\.pageContext) private var activeContext
    @Environment(\.openSidebar) var openSidebar

    let avatarUrl: String
    /// 2026-05-02 (kullanıcı direktifi): Activity dışındaki tüm sayfalarda
    /// minimalist tek satır kompakt nav default. Activity'de eski büyük
    /// `TopNavigatorBar` (page title + sync + 4 metric) korunur — explicit
    /// `compact: false` geçilir.
    var compact: Bool = true

    // LFA-only launch flag'leri — legacy layout aktif değil; korunuyor (transform).
    private let showUPNL = false
    private let showStreakIndicator = false

    var body: some View {
        Group {
            if compact {
                compactBody
            } else {
                TopNavigatorBar()
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    /// Kompakt tek satır nav — page title + online + streak. 2026-05-03
    /// kullanıcı direktifi: CHAINS ve EFFORT metric'leri kaldırıldı,
    /// minimalist okunabilirlik için sadece üç bilgi kalır.
    private var compactBody: some View {
        let p = signalVM.signalProgress
        let streak = p?.currentStreak ?? 0
        let online = realTimeVM.onlineCount
        let title = router.pageTitle.isEmpty ? "TERMINAL" : router.pageTitle.uppercased()
        // ZERO LAW (Doktrin 2. Kural) — oyunun HER ekranının tepesinde duran
        // satır yeni oyuncuya "STREAK 0d" diyordu; vazgeçmenin glifi chrome'a
        // kazınmıştı. Sayaç henüz başlamadıysa rakam değil KELİME basılır.
        // Sahte sayı YOK: streak 1 gösterilmez, "DAY ONE" denir.
        let streakSegment = streak > 0 ? "STREAK \(streak)d" : ZeroLaw.dayOne

        return Button {
            hapticFeedback()
            router.pushLeaderBoard(context: activeContext)
            router.dismissNavLoading()
            openSidebar()
        } label: {
            VStack(spacing: normalizeHeight(3)) {
                Text("\(title) · \(online) ONLINE · \(streakSegment)")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(.colorTextDark.opacity(0.65))
                    .tracking(0.5)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                CompactTitleSigil()
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, normalizeHeight(6))
            .padding(.horizontal, normalizeWidth(12))
        }
        .buttonStyle(LFAPressStyle())
        .accessibilityLabel("\(title), \(online) online, \(ZeroLaw.daysVoice(streak))")
    }

    // MARK: - LEGACY layout (no longer rendered, kept as latent reference)

    @ViewBuilder
    private var legacyContent: some View {
        HStack(spacing: 6) {

            // 1. Profile-Icon
            Avatar(
                imageName: avatarUrl,
                frame: 32,
                showBadge: true
            )
            .onTapGesture {
                hapticFeedback()
                openSidebar()
            }

            // 2. Gold-Count — scoped userVM observer
            HeaderGoldCoin()

            headerDivider

            // 3. P1X-Count — scoped userVM observer
            HeaderP1XCoin()

            Spacer()

            // 4. Online-Count (centered at 393/2) — scoped observation
            HeaderOnlineCount()
                .onTapGesture {
                    hapticFeedback()
                    router.pushLeaderBoard(context: activeContext)
                }

            Spacer()

            // 5. Streak(DailyQuest) — LFA-only launch: gizli (showStreakIndicator=false). Re-enable için HeaderStreakBadge scoped.
            if showStreakIndicator {
                HeaderStreakBadge()
                    .onTapGesture {
                        hapticFeedback()
                        router.navigateToTerminal(.signal)
                    }
            }

            // 6. History
            CircularBlurButton(icon: "ClockClockwise", isTemplate: true, color: .colorTextMutedDark2) {
                hapticFeedback()
                router.pushHistoryView()
            }

            // 7. uPNL — LFA-only launch: gizli (showUPNL=false). Re-enable için HeaderUPNL scoped.
            if showUPNL {
                HeaderUPNL()
                    .onTapGesture {
                        hapticFeedback()
                        router.selectedBottomTab = .pro
                        router.activeTab = .pro
                    }
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, 12)
        // Not: initial fetch'ler HeaderGoldCoin / HeaderP1XCoin leaf onAppear'larına taşındı.
    }

    // MARK: - Sub-Components

    @ViewBuilder
    private func CircularBlurButton(
        icon: String,
        isTemplate: Bool = false,
        color: Color? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(icon)
                .resizable()
                .renderingMode(isTemplate ? .template : .original)
                .foregroundStyle(color ?? .white)
                .frame(width: 16, height: 16)
                .frame(width: normalizeWidth(40), height: normalizeHeight(22))
                .background(
                    TransparentBlurView(removeAllFilters: true)
                        .blur(radius: 4, opaque: true)
                        .background(.white.opacity(0.05))
                        .clipShape(Circle())
                )
                .clipShape(Circle())
        }
    }

    private var headerDivider: some View {
        Rectangle()
            .fill(.colorTextMutedDark2.opacity(0.3))
            .frame(width: 1, height: normalizeHeight(22))
    }
}

// MARK: - Gold Coin (scoped UserViewModel observer)
// HeaderView'in userVM publish'lerinde re-render olmasını engeller; sadece
// gold balance değiştiğinde bu leaf re-render olur.

struct HeaderGoldCoin: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter

    /// low_gold_chip_view eventi süreç başına bir kez (spam yok).
    private static var lowChipViewTracked = false

    /// MONEY IN — düşük-Gold çapası: forge maliyet formülü goldCost=targetLevel
    /// (ilk yükseltmeler ~10) → eşik <10. goldItem nil iken ("-") chip YOK.
    private var isLowGold: Bool {
        guard let gold = userVM.goldItem else { return false }
        return gold.availableQuantity < 10
    }

    var body: some View {
        HeaderCoin(
            label: "GOLD",
            value: userVM.goldItem.map { formatToShortNumber($0.availableQuantity) } ?? "-",
            valueColor: .colorPrimary2
        )
        // Statik mikro-kapsül — animasyonsuz (120Hz), layout kaydırmaz (overlay).
        .overlay(alignment: .bottom) {
            if isLowGold {
                Text("GET GOLD")
                    .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                    .tracking(0.5)
                    .foregroundStyle(Color(hex: "020E14"))
                    .padding(.horizontal, normalizeWidth(6))
                    .padding(.vertical, normalizeHeight(2))
                    .background(
                        Capsule().fill(
                            LinearGradient(
                                colors: [Color.brandGold, Color.brandAmber],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    )
                    .fixedSize()
                    .offset(y: normalizeHeight(9))
                    .onAppear {
                        guard !Self.lowChipViewTracked else { return }
                        Self.lowChipViewTracked = true
                        AnalyticsManager.shared.track("low_gold_chip_view")
                    }
            }
        }
        .onTapGesture {
            hapticFeedback()
            if isLowGold {
                AnalyticsManager.shared.track("low_gold_chip_tap")
            }
            router.pushPurchase(tab: .gold)
        }
        .onAppear {
            if userVM.goldItem == nil {
                userVM.fetchGoldItem()
            }
        }
    }
}

// MARK: - P1X Coin (scoped UserViewModel observer)

struct HeaderP1XCoin: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter

    var body: some View {
        HeaderCoin(
            label: "P1X",
            value: userVM.wallet.map { formatToShortNumber($0.p1xBalance) } ?? "-",
            valueColor: .colorTextDark
        )
        .onTapGesture {
            hapticFeedback()
            router.pushWallet()
        }
        .onAppear {
            if userVM.wallet == nil {
                userVM.getUserWallet()
            }
        }
    }
}

// MARK: - Online Count (scoped RealTimeViewModel observer)
// HeaderView'in 300ms equity tick'inde re-render olmasını engeller; sadece
// bu leaf görünür online sayısına duyarlıdır.

struct HeaderOnlineCount: View {
    @EnvironmentObject var realTimeVM: RealTimeViewModel

    var body: some View {
        HStack(spacing: 3) {
            Circle()
                .fill(.brand)
                .frame(width: 6, height: 6)
            Text(formatOnlineCount(realTimeVM.onlineCount))
                .font(.dmSans(normalize(10), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
                .contentTransition(.numericText())
        }
        .frame(width: normalizeWidth(40))
    }

    private func formatOnlineCount(_ count: Int) -> String {
        if count >= 1_000_000 { return "\(count / 1_000_000)M" }
        if count >= 1_000 { return "\(count / 1_000)K" }
        return "\(count)"
    }
}

// MARK: - Streak Badge (scoped SignalViewModel observer, re-enable hazır)

struct HeaderStreakBadge: View {
    @EnvironmentObject var signalVM: SignalViewModel

    var body: some View {
        StreakIndicator(progress: signalVM.signalProgress)
    }
}

// MARK: - uPNL Coin (scoped RealTimeViewModel observer, re-enable hazır)

struct HeaderUPNL: View {
    @EnvironmentObject var realTimeVM: RealTimeViewModel

    private var pnlColor: Color {
        if realTimeVM.unrealizedPnl < 0 { return .colorError }
        if realTimeVM.unrealizedPnl > 0 { return .colorPrimary1 }
        return .colorTextMutedDark2
    }

    var body: some View {
        HeaderCoin(
            label: "uPNL",
            value: realTimeVM.projectedUsd == "0"
                ? "-" : formatToShortNumber(realTimeVM.projectedUsd),
            valueColor: pnlColor
        )
        .monospacedDigit()
        .contentTransition(
            .numericText(countsDown: realTimeVM.unrealizedPnl < 0)
        )
        .animation(.default, value: realTimeVM.projectedUsd)
    }
}

// MARK: - Header Coin (same layout as WalletCoin, game colors, transparent bg)

struct HeaderCoin: View {
    let label: String
    let value: String
    var valueColor: Color = .colorTextDark

    var body: some View {
        VStack(spacing: 1) {
            Text(label)
                .font(.dmSans(normalize(10), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
            Text(value)
                .font(.dmSans(normalize(10), weight: .medium))
                .foregroundStyle(valueColor)
                .contentTransition(.numericText())
        }
        .frame(width: normalizeWidth(40))
    }
}

// MARK: - Streak Indicator (minimalist circle graph)

struct StreakIndicator: View {
    let progress: SignalProgress?

    var body: some View {
        let streak = progress?.currentStreak ?? 0
        let fraction = streakFraction()

        ZStack {
            Circle()
                .stroke(.white.opacity(0.1), lineWidth: 2)
                .frame(width: 20, height: 20)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(.brand, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .frame(width: 20, height: 20)
                .rotationEffect(.degrees(-90))
            // ZERO LAW (Doktrin 2. Kural) — 20pt halkanın içine kelime sığmaz;
            // "DAY ONE" mührünün sıkı biçimi basılır. Uydurma sayı DEĞİL:
            // streak yokken "1" yazılmaz, gün-bir mührü gösterilir.
            Text(streak > 0 ? "\(streak)" : ZeroLaw.dayOneTight)
                .font(.inter(streak > 0 ? 8 : 7, weight: .bold))
                .foregroundStyle(.white.opacity(0.8))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(width: normalizeWidth(40), height: normalizeHeight(22))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ZeroLaw.daysVoice(streak))
    }

    private func streakFraction() -> CGFloat {
        guard let progress else { return 0 }
        let streak = progress.currentStreak
        if streak <= 0 { return 0 }
        // Normalize streak within current level (0-1 range)
        let levels = [0, 7, 30, 90, 365]
        var base = 0
        var cap = 7
        for i in 0..<levels.count - 1 {
            if streak >= levels[i + 1] {
                base = levels[i + 1]
                cap = i + 2 < levels.count ? levels[i + 2] : levels[i + 1] * 2
            }
        }
        let range = max(cap - base, 1)
        return min(CGFloat(streak - base) / CGFloat(range), 1.0)
    }
}

/// Compact top-nav için sigil rule: merkez-anchor tek-atış sweep-in.
/// Kuşanılan doktrin accent'i yoksa nötr (görünmez).
private struct CompactTitleSigil: View {
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @State private var drawn = false
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    /// Kuşanılmamışta NÖTR chrome brandCyan (yapısal chrome = APP rengi,
    /// ActivitySectionLabel emsali) — sweep-in tek-atış HER oyuncuda görünür;
    /// doktrin yalnız rengi + glow'u devralır (kimlik iddiası earned kalır).
    private var accent: Color { worn?.accent ?? .brandCyan }

    var body: some View {
        Capsule(style: .continuous)
            .fill(accent.opacity(worn != nil ? 0.9 : 0.5))
            .frame(width: normalizeWidth(24), height: normalizeHeight(1.5))
            .shadow(color: worn != nil ? accent.glowShadow() : .clear, radius: normalize(2))
            .scaleEffect(x: drawn ? 1 : 0)      // .center anchor (default) → simetrik
            .opacity(drawn ? 1 : 0)
            .onAppear {
                withAnimation(.easeOut(duration: 0.4).delay(0.06)) { drawn = true }
            }
    }
}

