//
//  HeaderView.swift (Top-Navigator)
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.02.2026.
//

import SwiftUI

struct HeaderView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var realTimeVM: RealTimeViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var signalVM: SignalViewModel
    @Environment(\.pageContext) private var activeContext
    @Environment(\.openSidebar) var openSidebar

    let avatarUrl: String

    private var pnlColor: Color {
        if realTimeVM.unrealizedPnl < 0 {
            return .colorError
        } else if realTimeVM.unrealizedPnl > 0 {
            return .colorPrimary1
        } else {
            return .colorTextMutedDark2
        }
    }

    var body: some View {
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

            // 2. Gold-Count
            HeaderCoin(
                label: "GOLD",
                value: userVM.goldItem.map { formatToShortNumber($0.availableQuantity) } ?? "-",
                valueColor: .colorPrimary2
            )
            .onTapGesture {
                hapticFeedback()
                router.pushPurchase(tab: .gold)
            }

            headerDivider

            // 3. $-Count
            HeaderCoin(
                label: "$",
                value: userVM.wallet.map { formatToShortNumber($0.usdBalance) } ?? "-",
                valueColor: .colorTextDark
            )
            .onTapGesture {
                hapticFeedback()
                router.pushWallet()
            }

            Spacer()

            // 4. Online-Count (centered at 393/2)
            HStack(spacing: 3) {
                Circle()
                    .fill(.brand)
                    .frame(width: 6, height: 6)
                Text("\(formatOnlineCount(realTimeVM.onlineCount))")
                    .font(.dmSans(normalize(10), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
            }
            .frame(width: normalizeWidth(40))
            .onTapGesture {
                hapticFeedback()
                router.pushLeaderBoard(context: activeContext)
            }

            Spacer()

            // 5. Streak(DailyQuest) — minimalist circle graph
            StreakIndicator(
                progress: signalVM.signalProgress
            )
            .onTapGesture {
                hapticFeedback()
                router.navigateToTerminal(.signal)
            }

            // 6. History
            CircularBlurButton(icon: "ClockClockwise", isTemplate: true, color: .colorTextMutedDark2) {
                hapticFeedback()
                router.pushHistoryView()
            }

            // 7. uPNL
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
            .onTapGesture {
                hapticFeedback()
                router.selectedBottomTab = .pro
                router.activeTab = .pro
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, 12)
        .onAppear {
            if userVM.goldItem == nil {
                userVM.fetchGoldItem()
            }
            if userVM.wallet == nil {
                userVM.getUserWallet()
            }
        }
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

    private func formatOnlineCount(_ count: Int) -> String {
        if count >= 1_000_000 { return "\(count / 1_000_000)M" }
        if count >= 1_000 { return "\(count / 1_000)K" }
        return "\(count)"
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
            Text("\(streak)")
                .font(.inter(8, weight: .bold))
                .foregroundStyle(.white.opacity(0.8))
        }
        .frame(width: normalizeWidth(40), height: normalizeHeight(22))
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

