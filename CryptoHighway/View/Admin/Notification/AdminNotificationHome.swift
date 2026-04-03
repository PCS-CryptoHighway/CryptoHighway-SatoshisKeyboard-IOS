import SwiftUI

struct AdminNotificationHome: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: "Notifications") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(12)) {
                        AdminDashboardCard(title: "Campaigns", subtitle: "Manage notification campaigns", iconName: "megaphone.fill", accentColor: .red) {
                            adminRouter.push(.campaignsList)
                        }
                        AdminDashboardCard(title: "Templates", subtitle: "Manage notification templates", iconName: "doc.text.fill", accentColor: .blue) {
                            adminRouter.push(.templatesList)
                        }
                        AdminDashboardCard(title: "Delivery Log", subtitle: "View delivery history", iconName: "list.bullet.clipboard.fill", accentColor: .purple) {
                            adminRouter.push(.deliveryLog)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16)).padding(.top, normalizeHeight(16))
                }
            }
        }
    }
}
