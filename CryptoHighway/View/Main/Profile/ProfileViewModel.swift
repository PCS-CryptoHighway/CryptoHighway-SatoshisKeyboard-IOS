//
//  ProfileViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.12.2025.
//

import SwiftUI

class ProfileViewModel: ObservableObject {
    let walletSection: ProfileItem.Section = .wallet
    @Published var walletExpanded: Bool = false
    
    let tradeAskSection: ProfileItem.Section = .tradeAsk
    @Published var tradeAskExpanded: Bool = false
    
    let inventorySection: ProfileItem.Section = .inventory
    @Published var inventoryExpanded: Bool = false
    
    let friendsSection: ProfileItem.Section = .friends
    @Published var friendsExpanded: Bool = false
    
    let notificationsSection: ProfileItem.Section = .notifications
    @Published var notificationsExpanded: Bool = false
    
    @Published var subscriptionExpanded: Bool = false
    @Published var showcaseExpanded: Bool = false
    @Published var statisticsExpanded: Bool = false
    @Published var rewardsExpanded: Bool = false
    @Published var tutorialsExpanded: Bool = false
    @Published var achievementsExpanded: Bool = false

    @Published var imageSelectionNumber: Int = 0
}
