//
//  AchievementsTeaserCard.swift
//  CryptoHighway
//
//  Profile hub teaser for the Achievement system. Shows unlock count,
//  progress bar, and the most recently unlocked badge (if any). Tap →
//  full AchievementsView grid.
//
//  Plan §29 retention loop: visible progress on the player's home tab
//  drives them back to grind for the next unlock. MONEY IN — engaged
//  players upgrade subscriptions.
//

import SwiftUI

struct AchievementsTeaserCard: View {
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var signalVM: SignalViewModel

    @StateObject private var vm = AchievementsViewModel()
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: normalizeWidth(14)) {
                // Sci-fi badge slot — purple ring + rosette glyph
                ZStack {
                    Circle()
                        .stroke(Color(hex: "8B5CF6").opacity(0.4), lineWidth: 1)
                        .frame(width: normalize(46), height: normalize(46))
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: "8B5CF6").opacity(0.3), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: normalize(22),
                            )
                        )
                        .frame(width: normalize(40), height: normalize(40))
                    Image(systemName: latestUnlock?.icon ?? "rosette")
                        .font(.system(size: normalize(20), weight: .semibold))
                        .foregroundStyle(Color(hex: latestUnlock?.category.color ?? "8B5CF6"))
                        .shadow(color: Color(hex: latestUnlock?.category.color ?? "8B5CF6").opacity(0.5), radius: 4)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Achievements")
                            .font(.dmSans(normalize(15), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                        Spacer()
                        Text("\(vm.totalUnlocked) / \(vm.totalCount)")
                            .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                            .foregroundStyle(Color(hex: "8B5CF6"))
                            .tracking(1)
                            .contentTransition(.numericText())
                    }

                    // Progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.white.opacity(0.06))
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "8B5CF6"), Color(hex: "60A5FA")],
                                        startPoint: .leading, endPoint: .trailing,
                                    )
                                )
                                .frame(width: max(0, geo.size.width * progress))
                        }
                    }
                    .frame(height: normalize(5))

                    // Latest unlock teaser OR next-up hint
                    if let unlock = latestUnlock {
                        HStack(spacing: 4) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: normalize(9)))
                                .foregroundStyle(Color(hex: unlock.category.color))
                            Text("Latest: \(unlock.title)")
                                .font(.inter(normalize(10), weight: .semibold))
                                .foregroundStyle(.colorTextDark.opacity(0.55))
                                .lineLimit(1)
                        }
                    } else if let nextUp = nextLockedAchievement {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.right.circle")
                                .font(.system(size: normalize(9)))
                                .foregroundStyle(.colorTextDark.opacity(0.45))
                            Text("Next: \(nextUp.title) · \(nextUp.progress)/\(nextUp.threshold)")
                                .font(.inter(normalize(10), weight: .semibold))
                                .foregroundStyle(.colorTextDark.opacity(0.5))
                                .lineLimit(1)
                        }
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(12), weight: .semibold))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
            }
            .padding(normalize(14))
            .background(
                RoundedRectangle(cornerRadius: normalize(14))
                    .fill(Color.colorBackgroundDark.opacity(0.55))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(14))
                            .stroke(Color(hex: "8B5CF6").opacity(0.18), lineWidth: 0.5)
                    )
            )
        }
        .buttonStyle(LFAPressStyle())
        .onAppear {
            vm.recompute(userVM: userVM, signalVM: signalVM)
        }
    }

    private var progress: Double {
        guard vm.totalCount > 0 else { return 0 }
        return Double(vm.totalUnlocked) / Double(vm.totalCount)
    }

    /// Most recently unlocked achievement (last one in computed list).
    private var latestUnlock: Achievement? {
        vm.achievements.last { $0.unlocked }
    }

    /// Closest-to-unlock locked achievement — drives "Next" hint.
    private var nextLockedAchievement: Achievement? {
        vm.achievements
            .filter { !$0.unlocked }
            .max { lhs, rhs in lhs.progressPercentage < rhs.progressPercentage }
    }
}
