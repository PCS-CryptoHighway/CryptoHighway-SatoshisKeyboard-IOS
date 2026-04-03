import SwiftUI

struct AdminCaravanHome: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                Arrow_Header(title: "Caravan Management") {
                    adminRouter.pop()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(12)) {
                        AdminDashboardCard(
                            title: "Store Products",
                            subtitle: "Manage in-app purchase products",
                            iconName: "bag.fill",
                            accentColor: .blue
                        ) { adminRouter.push(.storeProductsList) }

                        AdminDashboardCard(
                            title: "Top-Ups",
                            subtitle: "Manage currency top-up packages",
                            iconName: "plus.circle.fill",
                            accentColor: .green
                        ) { adminRouter.push(.topUpsList) }

                        AdminDashboardCard(
                            title: "Caravan Items",
                            subtitle: "Manage caravan rotation items",
                            iconName: "cube.fill",
                            accentColor: .orange
                        ) { adminRouter.push(.caravanItemsList) }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))
                }
            }
        }
    }
}
