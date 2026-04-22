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
            Color.colorTabBar
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: normalizeHeight(16)) {
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                    Text("Statistics")
                        .padding(.top, normalizeHeight(20))
                        .font(.inter(normalize(22), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, normalizeWidth(16))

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
        .onAppear {
            statsVM.fetchStatistics()
        }
    }

    // MARK: - Game Picker

    private var gamePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: normalizeWidth(8)) {
                ForEach(statsVM.availableTitles, id: \.self) { title in
                    let isSelected = statsVM.selectedTitle == title
                    Button {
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

    // MARK: - All-time Card

    private func allTimeCard(_ info: AllTimeRankInfo) -> some View {
        VStack(spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "trophy.fill")
                    .font(.system(size: normalize(20)))
                    .foregroundStyle(Color(hex: "FFD700"))

                Text("All-Time")
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)

                Spacer()
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Rank")
                        .font(.dmSans(normalize(11), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.5))
                    Text(info.rank != nil ? "#\(info.rank!)" : "-")
                        .font(.inter(normalize(24), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("Score")
                        .font(.dmSans(normalize(11), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.5))
                    Text(info.formattedScore)
                        .font(.inter(normalize(24), weight: .bold))
                        .foregroundStyle(.brand)
                }
            }
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(
                    LinearGradient(
                        colors: [Color(hex: "0A2A1F"), Color(hex: "0D3B2E")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color(hex: "2DD4A8").opacity(0.2), lineWidth: 1)
                )
        )
    }

    // MARK: - Period Card

    private func periodCard(title: String, period: PeriodBestRanks) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(title)
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(.colorTextDark)

            if period.bestRanks.isEmpty {
                Text("No records yet")
                    .font(.inter(normalize(13), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .padding(.vertical, normalizeHeight(8))
            } else {
                ForEach(period.bestRanks) { entry in
                    HStack {
                        Text("#\(entry.rank)")
                            .font(.inter(normalize(16), weight: .bold))
                            .foregroundStyle(rankColor(entry.rank))
                            .frame(width: normalizeWidth(48), alignment: .leading)

                        VStack(alignment: .leading, spacing: 1) {
                            Text(entry.formattedPeriod)
                                .font(.dmSans(normalize(11), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.5))
                            Text("Score: \(entry.formattedScore)")
                                .font(.inter(normalize(13), weight: .semibold))
                                .foregroundStyle(.colorTextDark)
                        }

                        Spacer()
                    }
                    .padding(.vertical, normalizeHeight(4))
                }
            }
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.colorTextDark.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(Color.colorTextDark.opacity(0.08), lineWidth: 1)
                )
        )
    }

    private func rankColor(_ rank: Int) -> Color {
        switch rank {
        case 1: return Color(hex: "FFD700")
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
