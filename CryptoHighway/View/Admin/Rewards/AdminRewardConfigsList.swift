import SwiftUI

struct AdminRewardConfigsList: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminRewardsViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Arrow_Header(title: "Reward Configs") { adminRouter.pop() }
                    Spacer()
                    Button { adminRouter.push(.rewardConfigForm(id: nil)) } label: {
                        Image(systemName: "plus.circle.fill").font(.system(size: normalize(22))).foregroundStyle(.brandTunes500)
                    }
                    Button { adminRouter.push(.distributionsList) } label: {
                        Image(systemName: "clock.arrow.circlepath").font(.system(size: normalize(18))).foregroundStyle(.brandTunes500)
                    }
                }
                .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                if vm.isLoading { Spacer(); ProgressView().tint(.white); Spacer() }
                else if vm.configs.isEmpty {
                    AdminEmptyState(icon: "trophy", title: "No Configs", subtitle: "No reward configurations found.")
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.configs) { config in
                                VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                                    HStack {
                                        Text(config.periodType ?? "Unknown")
                                            .font(.inter(normalize(14), weight: .bold)).foregroundStyle(.colorTextDark)
                                        Spacer()
                                        AdminStatusBadge(status: config.isActive == true ? "ACTIVE" : "INACTIVE")
                                    }
                                    Text("Leaderboard: \(config.leaderboardId ?? "N/A")")
                                        .font(.inter(normalize(12), weight: .medium)).foregroundStyle(.colorTextDark.opacity(0.6))
                                    Text("Tiers: \(config.tiers?.count ?? 0)")
                                        .font(.inter(normalize(11), weight: .regular)).foregroundStyle(.colorTextDark.opacity(0.4))
                                }
                                .padding(normalizeWidth(14))
                                .background(RoundedRectangle(cornerRadius: normalize(12)).fill(Color.colorTextDark.opacity(0.05)))
                                .onTapGesture { adminRouter.push(.rewardConfigForm(id: config.id)) }
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16)).padding(.top, normalizeHeight(8))
                    }
                }
            }
        }
        .onAppear { vm.loadConfigs() }
    }
}
