import SwiftUI

struct AdminSubscriptionHome: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: "Subscriptions") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(12)) {
                        AdminDashboardCard(title: "Plans", subtitle: "Manage subscription plans", iconName: "list.bullet.rectangle", accentColor: .mint) {
                            adminRouter.push(.plansList)
                        }
                        AdminDashboardCard(title: "User Subscriptions", subtitle: "View & manage active subscriptions", iconName: "person.crop.circle.badge.checkmark", accentColor: .cyan) {
                            adminRouter.push(.userSubscriptionsList)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16)).padding(.top, normalizeHeight(16))
                }
            }
        }
    }
}
