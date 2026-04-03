import SwiftUI

struct AdminDashboard: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @Environment(\.dismiss) private var dismiss

    private let columns = [
        GridItem(.flexible(), spacing: normalizeWidth(12)),
        GridItem(.flexible(), spacing: normalizeWidth(12))
    ]

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack(spacing: normalizeWidth(16)) {
                    Button {
                        hapticFeedback()
                        dismiss()
                    } label: {
                        Image("ArrowLeft")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(.colorTextDark)
                            .frame(
                                width: normalizeWidth(20),
                                height: normalizeWidth(20)
                            )
                    }

                    Text("Admin Panel")
                        .font(.inter(normalize(20), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .frame(height: normalizeHeight(1))
                        .foregroundStyle(.colorSurfaceDark)
                }

                ScrollView(showsIndicators: false) {
                    LazyVGrid(columns: columns, spacing: normalizeHeight(12)) {
                        AdminDashboardCard(
                            title: "Signals",
                            subtitle: "Manage trading signals",
                            iconName: "bolt.fill",
                            accentColor: .orange
                        ) {
                            adminRouter.push(.signalHome)
                        }

                        AdminDashboardCard(
                            title: "Caravan",
                            subtitle: "Products, top-ups & items",
                            iconName: "cart.fill",
                            accentColor: .blue
                        ) {
                            adminRouter.push(.caravanHome)
                        }

                        AdminDashboardCard(
                            title: "Games",
                            subtitle: "Manage game catalog",
                            iconName: "gamecontroller.fill",
                            accentColor: .purple
                        ) {
                            adminRouter.push(.gameList)
                        }

                        AdminDashboardCard(
                            title: "Items",
                            subtitle: "Items & categories",
                            iconName: "cube.fill",
                            accentColor: .green
                        ) {
                            adminRouter.push(.itemList)
                        }

                        AdminDashboardCard(
                            title: "Users",
                            subtitle: "User management",
                            iconName: "person.2.fill",
                            accentColor: .cyan
                        ) {
                            adminRouter.push(.userList)
                        }

                        AdminDashboardCard(
                            title: "Subscriptions",
                            subtitle: "Plans & user subs",
                            iconName: "creditcard.fill",
                            accentColor: .mint
                        ) {
                            adminRouter.push(.subscriptionHome)
                        }

                        AdminDashboardCard(
                            title: "Rewards",
                            subtitle: "Leaderboard rewards",
                            iconName: "trophy.fill",
                            accentColor: .yellow
                        ) {
                            adminRouter.push(.rewardConfigsList)
                        }

                        AdminDashboardCard(
                            title: "Notifications",
                            subtitle: "Campaigns & templates",
                            iconName: "bell.fill",
                            accentColor: .red
                        ) {
                            adminRouter.push(.notificationHome)
                        }

                        AdminDashboardCard(
                            title: "App Version",
                            subtitle: "Version management",
                            iconName: "iphone",
                            accentColor: .indigo
                        ) {
                            adminRouter.push(.appVersionManagement)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))
                    .padding(.bottom, normalizeHeight(32))
                }
            }
        }
    }
}
