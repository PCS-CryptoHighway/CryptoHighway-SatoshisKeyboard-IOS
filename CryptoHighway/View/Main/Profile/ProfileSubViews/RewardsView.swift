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
            Color.colorTabBar
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: normalizeHeight(16)) {
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                    Text("Rewards")
                        .padding(.top, normalizeHeight(20))
                        .font(.inter(normalize(22), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, normalizeWidth(16))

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
        .onAppear {
            rewardVM.fetchCampaigns()
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: "gift")
                .font(.system(size: normalize(40)))
                .foregroundStyle(.colorTextDark.opacity(0.3))

            Text("No Active Rewards")
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text("Check back later for new reward campaigns and daily challenges.")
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
            // Header row
            HStack {
                HStack(spacing: normalizeWidth(8)) {
                    Image(systemName: campaignIcon(campaign.type))
                        .font(.system(size: normalize(18)))
                        .foregroundStyle(campaign.isActive ? .brand : .colorTextDark.opacity(0.3))

                    Text(campaign.name)
                        .font(.inter(normalize(15), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                }

                Spacer()

                Text(campaign.isActive ? "Active" : "Ended")
                    .font(.dmSans(normalize(11), weight: .bold))
                    .foregroundStyle(campaign.isActive ? .brand : .colorTextDark.opacity(0.4))
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.vertical, normalizeHeight(4))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(6))
                            .fill(campaign.isActive ? Color.brand.opacity(0.12) : Color.colorTextDark.opacity(0.05))
                    )
            }

            // Description
            if let description = campaign.description, !description.isEmpty {
                Text(description)
                    .font(.inter(normalize(13), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
                    .lineLimit(2)
            }

            Divider().background(.colorTextDark.opacity(0.1))

            // Info row
            HStack {
                if let duration = campaign.durationDays {
                    infoChip(label: "Duration", value: "\(duration) days")
                }

                Spacer()

                infoChip(label: "Reward", value: campaign.formattedReward)

                if !campaign.participantProgress.isEmpty {
                    Spacer()
                    infoChip(label: "Participants", value: campaign.participantProgress)
                }
            }
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .fill(Color.colorTextDark.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(14))
                        .stroke(campaign.isActive ? Color.brand.opacity(0.15) : Color.colorTextDark.opacity(0.08), lineWidth: 1)
                )
        )
    }

    // MARK: - Helpers

    private func infoChip(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.dmSans(normalize(10), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.4))
            Text(value)
                .font(.inter(normalize(12), weight: .bold))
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
