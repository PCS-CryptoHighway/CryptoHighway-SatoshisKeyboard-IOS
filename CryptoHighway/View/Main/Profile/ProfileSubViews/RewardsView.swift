//
//  RewardsView.swift
//  CryptoHighway
//

import SwiftUI

struct RewardsView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var rewardVM = RewardViewModel()

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            ScrollView(showsIndicators: false) {
                ZStack(alignment: .top) {
                    StarfieldBackdrop(
                        starCount: 50,
                        height: normalizeHeight(180),
                        accent: Color.brandPurple
                    )

                    VStack(spacing: normalizeHeight(16)) {
                        HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                        HStack(spacing: 6) {
                            Image(systemName: "gift.fill")
                                .font(.system(size: normalize(13), weight: .bold))
                                .foregroundStyle(Color.brandPurple)
                            Text("REWARDS")
                                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                                .foregroundStyle(Color.brandPurple)
                                .tracking(2.5)
                        }
                        .padding(.top, normalizeHeight(12))

                        Text(AppLocale.t("rewards.active"))
                            .font(.dmSans(normalize(20), weight: .bold))
                            .foregroundStyle(.colorTextDark)

                    if rewardVM.isLoading {
                        ProgressView()
                            .tint(.brand)
                            .padding(.top, normalizeHeight(40))
                    } else if rewardVM.campaigns.isEmpty {
                        emptyState
                    } else {
                        campaignsList
                    }

                    if let error = rewardVM.errorMessage {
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
            rewardVM.fetchCampaigns()
        }
        .pageTitle(AppLocale.t("page.rewards"))
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: "gift")
                .font(.system(size: normalize(40)))
                .foregroundStyle(.colorTextDark.opacity(0.3))

            Text(AppLocale.t("rewards.empty.title"))
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text(AppLocale.t("rewards.empty.body"))
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(32))
        }
        .padding(.top, normalizeHeight(40))
    }

    // MARK: - Campaigns List

    private var campaignsList: some View {
        LazyVStack(spacing: normalizeHeight(12)) {
            ForEach(rewardVM.campaigns) { campaign in
                campaignCard(campaign)
                    .padding(.horizontal, normalizeWidth(16))
            }
        }
    }

    // MARK: - Campaign Card

    private func campaignCard(_ campaign: RewardCampaign) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            // Header row — sci-fi icon badge + status pill
            HStack {
                HStack(spacing: normalizeWidth(10)) {
                    ZStack {
                        Circle()
                            .stroke(
                                Color(hex: campaign.isActive ? "8B5CF6" : "94A3B8").opacity(0.45),
                                lineWidth: 1
                            )
                            .frame(width: normalize(34), height: normalize(34))
                        Image(systemName: campaignIcon(campaign.type))
                            .font(.system(size: normalize(15), weight: .bold))
                            .foregroundStyle(
                                campaign.isActive
                                    ? Color.brandPurple
                                    : .colorTextDark.opacity(0.3)
                            )
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(campaign.isActive ? "ACTIVE" : "ENDED")
                            .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                            .foregroundStyle(
                                campaign.isActive
                                    ? Color.brandPurple
                                    : .colorTextDark.opacity(0.4)
                            )
                            .tracking(2)
                        Text(campaign.name)
                            .font(.dmSans(normalize(15), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                    }
                }

                Spacer()
            }

            // Description
            if let description = campaign.description, !description.isEmpty {
                Text(description)
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.65))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Info row — mono numerics for sci-fi readout feel
            HStack {
                // ZERO LAW (Doktrin 2. Kural) — "0d" süre çipi basılmaz.
                if let duration = campaign.durationDays, duration > 0 {
                    infoChip(label: "DURATION", value: "\(duration)d")
                }

                Spacer()

                infoChip(label: "REWARD", value: campaign.formattedReward)

                if !campaign.participantProgress.isEmpty {
                    Spacer()
                    infoChip(label: "PLAYERS", value: campaign.participantProgress)
                }
            }
            .padding(.top, normalizeHeight(2))
        }
        .padding(normalizeWidth(14))
        .holoFrame(
            accent: campaign.isActive ? .purple : .cyan,
            label: campaign.isActive ? "OP" : nil
        )
    }

    // MARK: - Helpers

    private func infoChip(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.45))
                .tracking(1.5)
            Text(value)
                .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                .foregroundStyle(.colorTextDark)
        }
    }

    private func campaignIcon(_ type: String) -> String {
        switch type {
        case "NEW_USER_DAILY": return "calendar.badge.clock"
        case "FIRST_N_USERS": return "person.3.fill"
        default: return "gift.fill"
        }
    }
}

#Preview {
    RewardsView()
        .environmentObject(AuthViewModel())
        .environmentObject(MainFlowRouter())
}
