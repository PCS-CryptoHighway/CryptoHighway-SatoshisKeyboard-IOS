import SwiftUI

struct AdminPanelView: View {
    @StateObject private var adminRouter = AdminFlowRouter()
    @StateObject private var caravanVM = AdminCaravanViewModel()
    @StateObject private var gamesVM = AdminGamesViewModel()
    @StateObject private var itemsVM = AdminItemsViewModel()
    @StateObject private var subscriptionsVM = AdminSubscriptionsViewModel()
    @StateObject private var rewardsVM = AdminRewardsViewModel()
    @StateObject private var notificationsVM = AdminNotificationsViewModel()

    var body: some View {
        NavigationStack(path: $adminRouter.path) {
            AdminDashboard()
                .navigationDestination(for: AdminFlowRouter.Screen.self) { screen in
                    adminRouter.destinationView(for: screen)
                }
        }
        .environmentObject(adminRouter)
        .environmentObject(caravanVM)
        .environmentObject(gamesVM)
        .environmentObject(itemsVM)
        .environmentObject(subscriptionsVM)
        .environmentObject(rewardsVM)
        .environmentObject(notificationsVM)
    }
}
