import Foundation
import SwiftUI

@MainActor
final class AdminFlowRouter: ObservableObject {
    @Published var path: [Screen] = []

    enum Screen: Hashable {
        // Dashboard
        case dashboard

        // App Version
        case appVersionManagement

        // Signal Management
        case signalHome
        case signalCreate
        case signalUpdate
        case signalHistory

        // Caravan Management
        case caravanHome
        case storeProductsList
        case storeProductForm(id: String?)
        case topUpsList
        case topUpForm(id: String?)
        case caravanItemsList
        case caravanItemForm(id: String?)

        // Game Management
        case gameList
        case gameForm(id: String?)

        // Item Management
        case itemList
        case itemForm(id: String?)
        case categoryList
        case categoryForm(id: String?)

        // User Management
        case userList
        case userDetail(id: String)

        // Subscription Management
        case subscriptionHome
        case plansList
        case planForm
        case userSubscriptionsList
        case userSubscriptionForm(id: String?)

        // Leaderboard Rewards
        case rewardConfigsList
        case rewardConfigForm(id: String?)
        case distributionsList
        case manualDistribution

        // Notification Management
        case notificationHome
        case campaignsList
        case campaignForm(id: String?)
        case campaignDetail(id: String)
        case templatesList
        case templateForm(id: String?)
        case variantForm(templateId: String)
        case deliveryLog

        // Hashable conformance for associated values
        func hash(into hasher: inout Hasher) {
            switch self {
            case .dashboard: hasher.combine(0)
            case .appVersionManagement: hasher.combine(1)
            case .signalHome: hasher.combine(2)
            case .signalCreate: hasher.combine(3)
            case .signalUpdate: hasher.combine(4)
            case .signalHistory: hasher.combine(5)
            case .caravanHome: hasher.combine(6)
            case .storeProductsList: hasher.combine(7)
            case .storeProductForm(let id): hasher.combine(8); hasher.combine(id)
            case .topUpsList: hasher.combine(9)
            case .topUpForm(let id): hasher.combine(10); hasher.combine(id)
            case .caravanItemsList: hasher.combine(11)
            case .caravanItemForm(let id): hasher.combine(12); hasher.combine(id)
            case .gameList: hasher.combine(13)
            case .gameForm(let id): hasher.combine(14); hasher.combine(id)
            case .itemList: hasher.combine(15)
            case .itemForm(let id): hasher.combine(16); hasher.combine(id)
            case .categoryList: hasher.combine(17)
            case .categoryForm(let id): hasher.combine(18); hasher.combine(id)
            case .userList: hasher.combine(19)
            case .userDetail(let id): hasher.combine(20); hasher.combine(id)
            case .subscriptionHome: hasher.combine(21)
            case .plansList: hasher.combine(22)
            case .planForm: hasher.combine(23)
            case .userSubscriptionsList: hasher.combine(24)
            case .userSubscriptionForm(let id): hasher.combine(25); hasher.combine(id)
            case .rewardConfigsList: hasher.combine(26)
            case .rewardConfigForm(let id): hasher.combine(27); hasher.combine(id)
            case .distributionsList: hasher.combine(28)
            case .manualDistribution: hasher.combine(29)
            case .notificationHome: hasher.combine(30)
            case .campaignsList: hasher.combine(31)
            case .campaignForm(let id): hasher.combine(32); hasher.combine(id)
            case .campaignDetail(let id): hasher.combine(33); hasher.combine(id)
            case .templatesList: hasher.combine(34)
            case .templateForm(let id): hasher.combine(35); hasher.combine(id)
            case .variantForm(let tid): hasher.combine(36); hasher.combine(tid)
            case .deliveryLog: hasher.combine(37)
            }
        }
    }

    // MARK: - Navigation Actions
    func push(_ screen: Screen) {
        path.append(screen)
    }

    func pop() {
        if !path.isEmpty {
            path.removeLast()
        }
    }

    func popToRoot() {
        path.removeAll()
    }

    // MARK: - View Builder
    @ViewBuilder
    func destinationView(for screen: Screen) -> some View {
        Group {
            switch screen {
            case .dashboard:
                AdminDashboard()
            case .appVersionManagement:
                AdminAppVersionView()
            case .signalHome:
                AdminSignalHome()
            case .signalCreate:
                AdminSignalForm(mode: .create)
            case .signalUpdate:
                AdminSignalForm(mode: .update)
            case .signalHistory:
                AdminSignalHistory()
            case .caravanHome:
                AdminCaravanHome()
            case .storeProductsList:
                AdminStoreProductsList()
            case .storeProductForm(let id):
                AdminStoreProductForm(editingId: id)
            case .topUpsList:
                AdminTopUpsList()
            case .topUpForm(let id):
                AdminTopUpForm(editingId: id)
            case .caravanItemsList:
                AdminCaravanItemsList()
            case .caravanItemForm(let id):
                AdminCaravanItemForm(editingId: id)
            case .gameList:
                AdminGameList()
            case .gameForm(let id):
                AdminGameForm(editingId: id)
            case .itemList:
                AdminItemList()
            case .itemForm(let id):
                AdminItemForm(editingId: id)
            case .categoryList:
                AdminCategoryList()
            case .categoryForm(let id):
                AdminCategoryForm(editingId: id)
            case .userList:
                AdminUserList()
            case .userDetail(let id):
                AdminUserDetail(userId: id)
            case .subscriptionHome:
                AdminSubscriptionHome()
            case .plansList:
                AdminPlansList()
            case .planForm:
                AdminPlanForm()
            case .userSubscriptionsList:
                AdminUserSubscriptionsList()
            case .userSubscriptionForm(let id):
                AdminUserSubscriptionForm(editingId: id)
            case .rewardConfigsList:
                AdminRewardConfigsList()
            case .rewardConfigForm(let id):
                AdminRewardConfigForm(editingId: id)
            case .distributionsList:
                AdminDistributionsList()
            case .manualDistribution:
                AdminManualDistribution()
            case .notificationHome:
                AdminNotificationHome()
            case .campaignsList:
                AdminCampaignsList()
            case .campaignForm(let id):
                AdminCampaignForm(editingId: id)
            case .campaignDetail(let id):
                AdminCampaignDetail(campaignId: id)
            case .templatesList:
                AdminTemplatesList()
            case .templateForm(let id):
                AdminTemplateForm(editingId: id)
            case .variantForm(let templateId):
                AdminVariantForm(templateId: templateId)
            case .deliveryLog:
                AdminDeliveryLog()
            }
        }
        .navigationBarBackButtonHidden()
    }
}
