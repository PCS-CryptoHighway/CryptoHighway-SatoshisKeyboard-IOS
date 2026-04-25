//
//  LFAOmegatsuResultHost.swift
//  CryptoHighway
//
//  Chain Complete sonuç overlay'i — minimalist refined design (Apple/Stripe/Linear
//  language). Generous whitespace, hairline borders, monospaced numerics, decisive
//  spring motion. Tier rare ise daha güçlü SFX + haptic kombinasyonu (rareKind).
//
//  Tasarım kararları:
//   • Bolt-icon header KALDIRILDI — tier indicator'ı tek görsel anchor
//   • Sayılar SF Mono (monospacedDigit) — aynı pozisyonda kalır, oynamaz
//   • Background: deep navy + 1px hairline tier renk strok, geniş ama yumuşak shadow
//   • Daily bonus: ince pill, "rozet" değil — bilgi
//   • Item drop: hairline border, tier rengi accent olarak sadece sol kenarda
//   • Entry: opacity 0 → 1 + scale 0.94 → 1 spring(response: 0.4, damping: 0.78)
//   • Exit: opacity 1 → 0 + scale 1 → 0.96 ease-out 0.22s
//

import SwiftUI

struct LFAOmegatsuResultHost: View {
    @EnvironmentObject var lfaStore: LFAStore
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var signalVM: SignalViewModel

    @State private var showOmegatsuResult: Bool = false
    @State private var showItemDrop: Bool = false
    @State private var dropItem: LFADropInfo? = nil
    @State private var dropTier: ItemTier = .standard

    // Plan §29.2 — first-ever streak celebration: extra pulse rendered
    // inside the result modal the very first time the player reaches
    // streak == 1. One-shot, persisted across launches.
    @AppStorage("firstStreakEverShown") private var firstStreakEverShown: Bool = false
    @State private var celebrateFirstStreak: Bool = false

    var body: some View {
        ZStack {
            if showOmegatsuResult, let result = lfaStore.omegatsuResult {
                omegatsuResultOverlay(result)
                    .transition(
                        .scale(scale: 0.94)
                        .combined(with: .opacity)
                    )
            }

            if showItemDrop, let drop = dropItem {
                ItemDropPopup(
                    dropType: DropType.from(tier: dropTier),
                    itemName: drop.itemName,
                    tier: dropTier,
                    onDismiss: {
                        SFXManager.shared.play(.dismiss, haptic: .light)
                        withAnimation(.easeOut(duration: 0.22)) {
                            showItemDrop = false
                        }
                        dropItem = nil
                    }
                )
                .zIndex(100)
            }
        }
        .onChange(of: lfaStore.omegatsuResult) { _, result in
            guard let result else { return }

            // SFX + haptic — tier rare ise daha cömert geri bildirim
            let isRare = ["Primal", "Ancient", "Paragon"].contains(result.dropTier)
            SFXManager.shared.play(
                isRare ? .rare : .success,
                haptic: isRare ? .successPop : .medium
            )

            withAnimation(.spring(response: 0.4, dampingFraction: 0.78)) {
                showOmegatsuResult = true
            }

            // Plan §29.2 first-streak celebration trigger: only fires when
            // the player's currentStreak == 1 AND we haven't celebrated
            // before on this device.
            if let streak = result.currentStreak, streak == 1, !firstStreakEverShown {
                firstStreakEverShown = true
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                    celebrateFirstStreak = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        celebrateFirstStreak = false
                    }
                }
            }

            // Plan §29.4 retention hook — reschedule the 22 h streak reminder
            // local notification on every chain that advances the streak.
            // Also persist the chain timestamp so MainTabView can show the
            // "!" badge on the Streak tab when today's chain is missing.
            // Reminder gated by user toggle (NotificationsSettingsView →
            // Game Reminders). Defaults to enabled when the flag is unset.
            if let streak = result.currentStreak, streak > 0 {
                let remindersEnabled =
                    (UserDefaults.standard.object(forKey: "lfaStreakRemindersEnabled") as? Bool) ?? true
                if remindersEnabled {
                    LFAStreakReminderScheduler.schedule()
                }
                UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "lfaLastChainTs")
                UserDefaults.standard.set(streak, forKey: "lfaLastChainStreak")
            }

            // Backend cache refresh — chain count + streak için
            signalVM.fetchSignalProgress()

            DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
                withAnimation(.easeOut(duration: 0.22)) {
                    showOmegatsuResult = false
                }
                lfaStore.omegatsuResult = nil
                userVM.getUserWallet(forceRefresh: true)
                signalVM.fetchSignalProgress()

                if let drop = result.drop {
                    let tier = TierDisplayInfo.from(internalLevel: drop.level).tier
                    self.dropItem = drop
                    self.dropTier = tier
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                        SFXManager.shared.play(.combo, haptic: .selectionChange)
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) {
                            self.showItemDrop = true
                        }
                    }
                }
            }
        }
    }

    // MARK: - Result Overlay (minimalist refined)

    private func omegatsuResultOverlay(_ result: LFAOmegatsuResult) -> some View {
        let tierAccent = tierColor(result.dropTier)

        return VStack(spacing: 0) {
            // MARK: Tier indicator strip — single hairline at top
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [tierAccent.opacity(0.0), tierAccent, tierAccent.opacity(0.0)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 1.5)
                .frame(maxWidth: normalizeWidth(180))

            VStack(spacing: normalizeHeight(20)) {
                // MARK: Tier label + chain # (compact header)
                VStack(spacing: normalizeHeight(6)) {
                    HStack(spacing: normalizeWidth(8)) {
                        Circle()
                            .fill(tierAccent)
                            .frame(width: normalize(6), height: normalize(6))
                        Text(result.dropTier.uppercased())
                            .font(.inter(normalize(11), weight: .black))
                            .foregroundStyle(tierAccent)
                            .tracking(2.5)
                    }

                    Text("CHAIN COMPLETE")
                        .font(.inter(normalize(22), weight: .black))
                        .foregroundStyle(.colorTextDark)
                        .tracking(1)

                    if let chainCount = result.currentChainCount, chainCount > 0 {
                        Text("#\(chainCount)")
                            .font(.system(size: normalize(13), weight: .bold, design: .monospaced))
                            .foregroundStyle(.colorTextDark.opacity(0.45))
                    }
                }
                .padding(.top, normalizeHeight(20))

                // Plan §29.2 — first-ever-streak celebration capsule.
                // Renders only on the very first streak == 1 result on this
                // device (firstStreakEverShown @AppStorage flag), then never.
                if celebrateFirstStreak {
                    HStack(spacing: normalizeWidth(8)) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: normalize(13), weight: .bold))
                            .foregroundStyle(Color(hex: "F59E0B"))
                            .shadow(color: Color(hex: "F59E0B").opacity(0.6), radius: 8)
                        Text("FIRST STREAK!")
                            .font(.inter(normalize(11), weight: .black))
                            .foregroundStyle(.colorTextDark)
                            .tracking(2)
                        Text("Show up tomorrow to keep it alive")
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                    }
                    .padding(.horizontal, normalizeWidth(14))
                    .padding(.vertical, normalizeHeight(8))
                    .background(
                        Capsule()
                            .fill(Color(hex: "F59E0B").opacity(0.12))
                            .overlay(
                                Capsule()
                                    .strokeBorder(Color(hex: "F59E0B").opacity(0.4), lineWidth: 0.5)
                            )
                    )
                    .transition(.scale.combined(with: .opacity))
                }

                // MARK: Stats row — monospaced, generous spacing
                HStack(spacing: 0) {
                    statColumn(
                        label: "SCORE",
                        value: result.displayScore,
                        accent: .colorTextDark
                    )
                    statDivider
                    statColumn(
                        label: "PEAK APS",
                        value: result.peakAPS,
                        accent: Color(hex: "F97316")
                    )
                    if let streak = result.currentStreak, streak > 0 {
                        statDivider
                        statColumn(
                            label: "STREAK",
                            value: "\(streak)d",
                            accent: Color(hex: "F59E0B")
                        )
                    }
                }
                .padding(.horizontal, normalizeWidth(16))

                // MARK: Daily streak bonus pill
                if result.isFirstChainOfDay,
                   let reward = result.dailyP1xReward,
                   reward != "0",
                   let rewardNum = Double(reward), rewardNum > 0 {
                    HStack(spacing: normalizeWidth(6)) {
                        Image(systemName: "sparkle")
                            .font(.system(size: normalize(10), weight: .semibold))
                            .foregroundStyle(Color(hex: "2DD4A8"))
                        Text("daily streak bonus")
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.55))
                            .tracking(0.5)
                        Text("+\(formatP1xReward(rewardNum)) P1X")
                            .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                            .foregroundStyle(Color(hex: "2DD4A8"))
                    }
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(6))
                    .background(
                        Capsule()
                            .fill(Color(hex: "2DD4A8").opacity(0.10))
                    )
                }

                // MARK: Item drop card — hairline accent, compact
                if let drop = result.drop {
                    let itemTier = TierDisplayInfo.from(internalLevel: drop.level).tier
                    HStack(spacing: normalizeWidth(12)) {
                        // Sol accent strip
                        Rectangle()
                            .fill(itemTier.nameColor)
                            .frame(width: 2)
                            .frame(maxHeight: .infinity)

                        TierFrameView(tier: itemTier, size: .small) {
                            AsyncImage(url: URL(string: drop.imageUrl)) { image in
                                image.resizable().scaledToFit()
                            } placeholder: {
                                Image(systemName: "shield.fill")
                                    .foregroundStyle(itemTier.nameColor.opacity(0.6))
                            }
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(formatItemName(drop.itemName, level: drop.level))
                                .font(.inter(normalize(13), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                                .lineLimit(1)
                            Text(drop.tierDisplay)
                                .font(.system(size: normalize(10), weight: .semibold, design: .monospaced))
                                .foregroundStyle(itemTier.nameColor.opacity(0.85))
                        }

                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, normalizeHeight(10))
                    .padding(.trailing, normalizeWidth(14))
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .fill(Color.white.opacity(0.02))
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(10))
                                    .strokeBorder(itemTier.nameColor.opacity(0.18), lineWidth: 0.5)
                            )
                    )
                    .padding(.horizontal, normalizeWidth(16))
                }

                Color.clear.frame(height: normalizeHeight(4))
            }
            .padding(.bottom, normalizeHeight(20))
        }
        .frame(maxWidth: normalizeWidth(320))
        .background(
            RoundedRectangle(cornerRadius: normalize(18))
                .fill(Color(hex: "0A1128"))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(18))
                        .strokeBorder(tierAccent.opacity(0.15), lineWidth: 0.5)
                )
                .shadow(color: tierAccent.opacity(0.18), radius: 40, y: 8)
                .shadow(color: .black.opacity(0.5), radius: 20, y: 4)
        )
        .padding(.horizontal, normalizeWidth(28))
    }

    // MARK: - Stat column (reusable)

    private func statColumn(label: String, value: String, accent: Color) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.inter(normalize(9), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(1.5)
            Text(value)
                .font(.system(size: normalize(20), weight: .black, design: .monospaced))
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity)
    }

    private var statDivider: some View {
        Rectangle()
            .fill(.colorTextDark.opacity(0.06))
            .frame(width: 0.5, height: normalize(28))
    }

    // MARK: - Helpers

    /// Daily streak P1X bonus için kompakt format (1.5K, 12K, 1.2M).
    private func formatP1xReward(_ value: Double) -> String {
        if value >= 1_000_000 {
            return String(format: "%.1fM", value / 1_000_000)
        } else if value >= 1_000 {
            return String(format: "%.0fK", value / 1_000)
        } else {
            return String(format: "%.0f", value)
        }
    }

    private func tierColor(_ tier: String) -> Color {
        switch tier {
        case "Primal":  return Color(hex: "EF4444")  // refined red
        case "Ancient": return Color(hex: "F97316")  // refined orange
        case "Paragon": return Color(hex: "FBBF24")  // refined gold
        case "Normal":  return Color(hex: "94A3B8")  // refined silver
        case "Basic":   return Color(hex: "64748B")  // muted slate
        default:        return Color(hex: "8B5CF6")  // purple fallback
        }
    }
}
