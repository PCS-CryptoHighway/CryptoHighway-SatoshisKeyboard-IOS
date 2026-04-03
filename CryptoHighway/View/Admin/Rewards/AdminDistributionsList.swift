import SwiftUI

struct AdminDistributionsList: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminRewardsViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Arrow_Header(title: "Distributions") { adminRouter.pop() }
                    Spacer()
                    Button { adminRouter.push(.manualDistribution) } label: {
                        Image(systemName: "paperplane.fill").font(.system(size: normalize(18))).foregroundStyle(.brandTunes500)
                    }
                }
                .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                if vm.isLoading { Spacer(); ProgressView().tint(.white); Spacer() }
                else if vm.distributions.isEmpty {
                    AdminEmptyState(icon: "tray", title: "No Distributions", subtitle: "No distributions found.")
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.distributions) { dist in
                                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                                    HStack {
                                        Text(dist.periodType ?? "Unknown")
                                            .font(.inter(normalize(14), weight: .bold)).foregroundStyle(.colorTextDark)
                                        Spacer()
                                        AdminStatusBadge(status: dist.status ?? "UNKNOWN")
                                    }
                                    Text("Period: \(dist.periodStart ?? "N/A")")
                                        .font(.inter(normalize(12), weight: .medium)).foregroundStyle(.colorTextDark.opacity(0.6))
                                    Text("Processed: \(dist.processedAt ?? "N/A")")
                                        .font(.inter(normalize(11), weight: .regular)).foregroundStyle(.colorTextDark.opacity(0.4))
                                }
                                .padding(normalizeWidth(14))
                                .background(RoundedRectangle(cornerRadius: normalize(12)).fill(Color.colorTextDark.opacity(0.05)))
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16)).padding(.top, normalizeHeight(8))
                    }
                }
            }
        }
        .onAppear { vm.loadDistributions() }
    }
}

struct AdminManualDistribution: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminRewardsViewModel

    @State private var leaderboardId = ""
    @State private var periodType = "WEEKLY"
    @State private var offsetDays = ""
    @State private var showSuccess = false
    @State private var distributedCount = 0

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: "Manual Distribution") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                VStack(spacing: normalizeHeight(20)) {
                    AdminFormSection(title: "Distribution") {
                        AdminFormField(label: "Leaderboard ID", text: $leaderboardId, placeholder: "Leaderboard ID")
                        Picker("Period", selection: $periodType) {
                            Text("Daily").tag("DAILY"); Text("Weekly").tag("WEEKLY"); Text("Monthly").tag("MONTHLY")
                        }.pickerStyle(.segmented)
                        AdminFormField(label: "Offset Days", text: $offsetDays, placeholder: "0", keyboardType: .numberPad)
                    }

                    if let error = vm.errorMessage { Text(error).font(.inter(normalize(13), weight: .medium)).foregroundStyle(.red) }
                    if vm.isSaving { ProgressView().tint(.white) }
                    else {
                        CustomButton(title: "Distribute", bgColor: .brandTunes500) {
                            vm.distributeManual(ManualDistributionRequest(
                                leaderboardId: leaderboardId, periodType: periodType,
                                offsetDays: Int(offsetDays)
                            )) { count in
                                distributedCount = count
                                showSuccess = true
                            }
                        }
                    }
                }
                .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))
                Spacer()
            }
        }
        .alert("Success", isPresented: $showSuccess) {
            Button("OK") { adminRouter.pop() }
        } message: {
            Text("Distributed to \(distributedCount) users.")
        }
    }
}
