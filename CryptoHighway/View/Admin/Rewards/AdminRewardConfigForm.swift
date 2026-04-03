import SwiftUI

struct AdminRewardConfigForm: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminRewardsViewModel
    let editingId: String?

    @State private var leaderboardId = ""
    @State private var periodType = "WEEKLY"
    @State private var isActive = true
    @State private var showSuccess = false

    private var isEditing: Bool { editingId != nil }

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: isEditing ? "Edit Config" : "New Config") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        AdminFormSection(title: "Config Info") {
                            if !isEditing {
                                AdminFormField(label: "Leaderboard ID", text: $leaderboardId, placeholder: "Leaderboard ID")
                            }
                            Picker("Period Type", selection: $periodType) {
                                Text("Daily").tag("DAILY")
                                Text("Weekly").tag("WEEKLY")
                                Text("Monthly").tag("MONTHLY")
                                Text("All Time").tag("ALL_TIME")
                            }.pickerStyle(.segmented)
                            Toggle("Active", isOn: $isActive).tint(.brandTunes500)
                        }

                        if let error = vm.errorMessage { Text(error).font(.inter(normalize(13), weight: .medium)).foregroundStyle(.red) }
                        if vm.isSaving { ProgressView().tint(.white) }
                        else {
                            CustomButton(title: isEditing ? "Update" : "Create", bgColor: .brandTunes500) {
                                vm.createConfig(CreateRewardConfigRequest(
                                    leaderboardId: leaderboardId, periodType: periodType, isActive: isActive, tiers: []
                                )) { showSuccess = true }
                            }
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))
                }.scrollDismissesKeyboard(.interactively)
            }
        }
        .onAppear {
            if let id = editingId, let config = vm.configs.first(where: { $0.id == id }) {
                leaderboardId = config.leaderboardId ?? ""
                periodType = config.periodType ?? "WEEKLY"
                isActive = config.isActive ?? true
            }
        }
        .alert("Success", isPresented: $showSuccess) { Button("OK") { adminRouter.pop() } }
    }
}
