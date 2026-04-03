import SwiftUI

struct AdminSignalHome: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @StateObject private var vm = AdminSignalViewModel()

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                Arrow_Header(title: "Signal Management") {
                    adminRouter.pop()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(12)) {
                        // Current Signal Card
                        if let signal = vm.currentSignal {
                            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                                Text("Current Signal")
                                    .font(.inter(normalize(13), weight: .bold))
                                    .foregroundStyle(.colorTextDark.opacity(0.6))

                                HStack {
                                    Text(signal.truePositionLabel ?? "N/A")
                                        .font(.inter(normalize(16), weight: .bold))
                                        .foregroundStyle(.colorTextDark)
                                    Spacer()
                                    AdminStatusBadge(status: "ACTIVE")
                                }

                                Text("Market: \(signal.currentMarket ?? "N/A")")
                                    .font(.inter(normalize(13), weight: .medium))
                                    .foregroundStyle(.colorTextDark.opacity(0.6))

                                Text("Trend: \(signal.marketTrend ?? "N/A")")
                                    .font(.inter(normalize(13), weight: .medium))
                                    .foregroundStyle(.colorTextDark.opacity(0.6))
                            }
                            .padding(normalizeWidth(16))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(16))
                                    .fill(Color.colorTextDark.opacity(0.05))
                            )
                        }

                        // Action Cards
                        AdminDashboardCard(
                            title: "Create Signal",
                            subtitle: "Create a new trading signal",
                            iconName: "plus.circle.fill",
                            accentColor: .green
                        ) {
                            adminRouter.push(.signalCreate)
                        }

                        AdminDashboardCard(
                            title: "Update Signal",
                            subtitle: "Modify the current active signal",
                            iconName: "pencil.circle.fill",
                            accentColor: .orange
                        ) {
                            adminRouter.push(.signalUpdate)
                        }

                        AdminDashboardCard(
                            title: "Signal History",
                            subtitle: "View past signals",
                            iconName: "clock.fill",
                            accentColor: .blue
                        ) {
                            adminRouter.push(.signalHistory)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))
                }
            }
        }
        .onAppear { vm.loadCurrentSignal() }
    }
}
