//
//  SignalStreakBar.swift
//  CryptoHighway
//

import SwiftUI

struct SignalStreakBar: View {
    let progress: SignalProgress

    private var levelName: String {
        switch progress.signalLevel {
        case 3: return "Gold"
        case 2: return "Silver"
        default: return "Bronze"
        }
    }

    private var levelColor: Color {
        switch progress.signalLevel {
        case 3: return Color.brandGold
        case 2: return Color(hex: "C0C0C0")
        default: return Color(hex: "CD7F32")
        }
    }

    // Level thresholds: L1=0, L2=316, L3=640
    private var nextLevelThreshold: Int {
        switch progress.signalLevel {
        case 1: return 316
        case 2: return 640
        default: return 640
        }
    }

    private var currentLevelBase: Int {
        switch progress.signalLevel {
        case 2: return 316
        case 3: return 640
        default: return 0
        }
    }

    private var levelProgress: Double {
        if progress.signalLevel >= 3 { return 1.0 }
        let range = Double(nextLevelThreshold - currentLevelBase)
        guard range > 0 else { return 0 }
        let current = Double(progress.currentStreak - currentLevelBase)
        return min(max(current / range, 0), 1.0)
    }

    var body: some View {
        HStack(spacing: normalizeWidth(12)) {
            // Streak flame
            streakPill

            // Level badge
            levelBadge

            // XP
            xpPill

            Spacer()
        }
        .padding(.vertical, normalizeHeight(10))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(.colorBlack.opacity(0.2))
        )
    }

    // MARK: - Subviews
    private var streakPill: some View {
        HStack(spacing: normalizeWidth(4)) {
            Text("\(progress.currentStreak)")
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .contentTransition(.numericText())
            Text("day")
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.5))
        }
        .padding(.horizontal, normalizeWidth(10))
        .padding(.vertical, normalizeHeight(6))
        .background(
            Capsule()
                .foregroundStyle(.colorTextDark.opacity(0.08))
        )
    }

    private var levelBadge: some View {
        HStack(spacing: normalizeWidth(4)) {
            Circle()
                .fill(levelColor)
                .frame(width: normalizeWidth(8), height: normalizeWidth(8))
            Text("Lv.\(progress.signalLevel)")
                .font(.inter(normalize(12), weight: .bold))
                .foregroundStyle(levelColor)
                .contentTransition(.numericText())
            Text(levelName)
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.5))
        }
        .padding(.horizontal, normalizeWidth(10))
        .padding(.vertical, normalizeHeight(6))
        .background(
            Capsule()
                .fill(levelColor.opacity(0.12))
                .overlay(Capsule().strokeBorder(levelColor.opacity(0.4), lineWidth: 0.5))
        )
    }

    private var xpPill: some View {
        HStack(spacing: normalizeWidth(4)) {
            Image(systemName: "bolt.fill")
                .font(.system(size: normalize(11), weight: .bold))
                .foregroundStyle(Color.brandAmber.opacity(0.9))
            Text("\(progress.signalXp) XP")
                .font(.inter(normalize(11), weight: .semibold))
                .foregroundStyle(.colorTextDark.opacity(0.7))
                .contentTransition(.numericText())
        }
        .padding(.horizontal, normalizeWidth(10))
        .padding(.vertical, normalizeHeight(6))
        .background(
            Capsule()
                .foregroundStyle(.colorTextDark.opacity(0.08))
        )
    }
}

#Preview {
    ZStack {
        Color.colorTabBar.ignoresSafeArea()
        SignalStreakBar(
            progress: SignalProgress(
                currentStreak: 7,
                longestStreak: 42,
                totalExecutions: 156,
                signalLevel: 2,
                signalXp: 1560,
                paidTier: 0,
                lastActiveDate: nil
            )
        )
        .padding()
    }
}
