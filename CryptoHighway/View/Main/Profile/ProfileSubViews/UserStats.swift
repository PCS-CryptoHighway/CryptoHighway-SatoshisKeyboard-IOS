//
//  UserStats.swift
//  CryptoHighway
//

import SwiftUI

struct UserStats: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var statsVM = StatisticsViewModel()

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            ScrollView(showsIndicators: false) {
                ZStack(alignment: .top) {
                    StarfieldBackdrop(
                        starCount: 50,
                        height: normalizeHeight(180),
                        accent: Color.brandGold
                    )

                    VStack(spacing: normalizeHeight(16)) {
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                    HStack(spacing: 6) {
                        Image(systemName: "chart.bar.xaxis")
                            .font(.system(size: normalize(13), weight: .bold))
                            .foregroundStyle(Color.brandGold)
                        Text("STATISTICS")
                            .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.brandGold)
                            .tracking(2.5)
                    }
                    .padding(.top, normalizeHeight(12))

                    Text("Career Performance")
                        .font(.dmSans(normalize(20), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    // Game picker
                    gamePicker
                        .padding(.horizontal, normalizeWidth(16))

                    if statsVM.isLoading {
                        ProgressView()
                            .tint(.brand)
                            .padding(.top, normalizeHeight(40))
                    } else if let stats = statsVM.statistics {
                        statsContent(stats)
                    } else if let error = statsVM.errorMessage {
                        Text(error)
                            .font(.inter(normalize(13), weight: .medium))
                            .foregroundStyle(.colorError)
                            .padding(.horizontal, normalizeWidth(16))
                    }

                    Spacer()
                        .frame(height: normalizeHeight(32))
                    }
                }
            }
        }
        .onAppear {
            statsVM.fetchStatistics()
        }
        .pageTitle("Statistics")
    }

    // MARK: - Game Picker

    private var gamePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: normalizeWidth(8)) {
                ForEach(statsVM.availableTitles, id: \.self) { title in
                    let isSelected = statsVM.selectedTitle == title
                    Button {
                        SFXManager.shared.playEnhanced(.tab, haptic: .selectionChange)
                        statsVM.fetchStatistics(title: title)
                    } label: {
                        Text(statsVM.displayName(for: title))
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(isSelected ? .white : .colorTextDark.opacity(0.6))
                            .padding(.horizontal, normalizeWidth(14))
                            .padding(.vertical, normalizeHeight(8))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(8))
                                    .fill(isSelected ? Color.brand : Color.colorTextDark.opacity(0.05))
                            )
                    }
                }
            }
        }
    }

    // MARK: - Stats Content

    private func statsContent(_ stats: UserLeaderboardStatistics) -> some View {
        VStack(spacing: normalizeHeight(12)) {
            // All-time card
            allTimeCard(stats.allTime)
                .padding(.horizontal, normalizeWidth(16))

            // Period cards
            periodCard(title: "Daily Best", period: stats.daily)
                .padding(.horizontal, normalizeWidth(16))

            periodCard(title: "Weekly Best", period: stats.weekly)
                .padding(.horizontal, normalizeWidth(16))

            periodCard(title: "Monthly Best", period: stats.monthly)
                .padding(.horizontal, normalizeWidth(16))
        }
    }

    // MARK: - All-time Card (HoloFrame wrapped)

    private func allTimeCard(_ info: AllTimeRankInfo) -> some View {
        VStack(spacing: normalizeHeight(10)) {
            HStack(spacing: normalizeWidth(8)) {
                ZStack {
                    Circle()
                        .stroke(Color.brandGold.opacity(0.5), lineWidth: 1)
                        .frame(width: normalize(36), height: normalize(36))
                    Image(systemName: "trophy.fill")
                        .font(.system(size: normalize(16), weight: .bold))
                        .foregroundStyle(Color.brandGold)
                        .shadow(color: Color.brandGold.opacity(0.5), radius: 4)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("ALL-TIME")
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.brandGold)
                        .tracking(2)
                    Text("Career Best")
                        .font(.dmSans(normalize(15), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                }
                Spacer()
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("RANK")
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                        .foregroundStyle(.colorTextDark.opacity(0.45))
                        .tracking(1.5)
                    Text(info.rank != nil ? "#\(info.rank!)" : "—")
                        .font(.system(size: normalize(28), weight: .black, design: .monospaced))
                        .foregroundStyle(.colorTextDark)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("SCORE")
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                        .foregroundStyle(.colorTextDark.opacity(0.45))
                        .tracking(1.5)
                    Text(info.formattedScore)
                        .font(.system(size: normalize(28), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.brandGold)
                        .shadow(color: Color.brandGold.glowShadow(), radius: 4)
                }
            }
        }
        .padding(normalizeWidth(16))
        .holoFrame(accent: .orange, label: "CAREER")
    }

    // MARK: - Period Card (HoloFrame wrapped)

    private func periodCard(title: String, period: PeriodBestRanks) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: 6) {
                Image(systemName: periodIcon(title))
                    .font(.system(size: normalize(13), weight: .bold))
                    .foregroundStyle(Color.brandBlue)
                Text(title.uppercased())
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.brandBlue)
                    .tracking(2)
                Spacer()
            }

            if period.bestRanks.isEmpty {
                Text("No records yet")
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .padding(.vertical, normalizeHeight(8))
            } else {
                ForEach(period.bestRanks) { entry in
                    HStack {
                        ZStack {
                            Circle()
                                .fill(rankColor(entry.rank).opacity(0.15))
                                .frame(width: normalize(32), height: normalize(32))
                                .overlay(
                                    Circle()
                                        .stroke(rankColor(entry.rank).opacity(0.5), lineWidth: 0.8)
                                )
                            Text("#\(entry.rank)")
                                .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                                .foregroundStyle(rankColor(entry.rank))
                        }

                        VStack(alignment: .leading, spacing: 1) {
                            Text(entry.formattedPeriod)
                                .font(.system(size: normalize(10), weight: .semibold, design: .monospaced))
                                .foregroundStyle(.colorTextDark.opacity(0.5))
                            Text(entry.formattedScore)
                                .font(.system(size: normalize(14), weight: .black, design: .monospaced))
                                .foregroundStyle(.colorTextDark)
                        }
                        .padding(.leading, normalizeWidth(4))

                        Spacer()
                    }
                    .padding(.vertical, normalizeHeight(4))
                }
            }
        }
        .padding(normalizeWidth(14))
        .holoFrame(accent: .cyan, label: title.uppercased().prefix(6) == "DAILY " ? "DAY" : "PERIOD")
    }

    private func periodIcon(_ title: String) -> String {
        if title.contains("Daily") { return "sun.max.fill" }
        if title.contains("Weekly") { return "calendar" }
        if title.contains("Monthly") { return "calendar.badge.clock" }
        return "clock.fill"
    }

    private func rankColor(_ rank: Int) -> Color {
        switch rank {
        case 1: return Color.brandGold
        case 2: return Color(hex: "C0C0C0")
        case 3: return Color(hex: "CD7F32")
        default: return .colorTextDark
        }
    }
}

#Preview {
    UserStats()
        .environmentObject(AuthViewModel())
        .environmentObject(MainFlowRouter())
}
