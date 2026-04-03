import SwiftUI

struct AdminCampaignDetail: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminNotificationsViewModel
    let campaignId: String

    @State private var showExecuteAlert = false
    @State private var executeMessage = ""

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: "Campaign Detail") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                if vm.isLoading { Spacer(); ProgressView().tint(.white); Spacer() }
                else if let c = vm.selectedCampaign {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: normalizeHeight(16)) {
                            AdminFormSection(title: "Info") {
                                infoRow("Name", c.name ?? "N/A")
                                infoRow("Type", c.type ?? "N/A")
                                infoRow("Status", c.status ?? "N/A")
                                infoRow("Scheduled", c.scheduledAt ?? "N/A")
                                infoRow("Created", c.createdAt ?? "N/A")
                            }

                            if let override = c.titleOverride, !override.isEmpty {
                                AdminFormSection(title: "Content") {
                                    infoRow("Title Override", override)
                                    infoRow("Body Override", c.bodyOverride ?? "N/A")
                                    infoRow("Deep Link", c.deepLink ?? "N/A")
                                }
                            }

                            if let err = c.lastError, !err.isEmpty {
                                AdminFormSection(title: "Error") {
                                    Text(err).font(.inter(normalize(12), weight: .regular)).foregroundStyle(.red)
                                }
                            }

                            if c.status == "SCHEDULED" || c.status == "DRAFT" {
                                CustomButton(title: "Execute Now", bgColor: .orange) {
                                    vm.executeCampaign(id: campaignId) { msg in
                                        executeMessage = msg
                                        showExecuteAlert = true
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16)).padding(.top, normalizeHeight(8))
                    }
                }
            }
        }
        .onAppear { vm.loadCampaignDetail(id: campaignId) }
        .alert("Executed", isPresented: $showExecuteAlert) { Button("OK") {} } message: { Text(executeMessage) }
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.inter(normalize(13), weight: .medium)).foregroundStyle(.colorTextDark.opacity(0.5))
            Spacer()
            Text(value).font(.inter(normalize(13), weight: .semibold)).foregroundStyle(.colorTextDark).lineLimit(1)
        }
    }
}
