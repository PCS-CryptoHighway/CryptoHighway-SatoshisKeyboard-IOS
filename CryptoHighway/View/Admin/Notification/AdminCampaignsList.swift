import SwiftUI

struct AdminCampaignsList: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminNotificationsViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Arrow_Header(title: "Campaigns") { adminRouter.pop() }
                    Spacer()
                    Button { adminRouter.push(.campaignForm(id: nil)) } label: {
                        Image(systemName: "plus.circle.fill").font(.system(size: normalize(22))).foregroundStyle(.brandTunes500)
                    }
                }
                .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                if vm.isLoading { Spacer(); ProgressView().tint(.white); Spacer() }
                else if vm.campaigns.isEmpty {
                    AdminEmptyState(icon: "megaphone", title: "No Campaigns", subtitle: "No campaigns found.")
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.campaigns) { campaign in
                                AdminListRow(
                                    title: campaign.name ?? "Campaign",
                                    subtitle: "\(campaign.type ?? "N/A") | \(campaign.scheduledAt ?? "Not scheduled")",
                                    status: campaign.status ?? "DRAFT",
                                    onTap: { adminRouter.push(.campaignDetail(id: campaign.id)) },
                                    onDelete: nil
                                )
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16)).padding(.top, normalizeHeight(8))
                    }
                }
            }
        }
        .onAppear { vm.loadCampaigns() }
    }
}
