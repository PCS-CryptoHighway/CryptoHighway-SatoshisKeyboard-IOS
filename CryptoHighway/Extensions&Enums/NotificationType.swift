//
//  NotificationType.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 20.01.2026.
//

import Foundation

enum NotificationType: String, CaseIterable, Identifiable {
    case all = "All"
    case marketPlace = "MARKETPLACE"
    case trade = "TRADE"
    case social = "SOCIAL"
    case system = "SYSTEM"
    case marketing = "MARKETING"
    
    var id: String {
        self.rawValue
    }
    
    var title: String {
        switch self {
        case .all:  return "All"
        case .marketPlace: return "MarketPlace"
        case .trade: return "Trade"
        case .social: return "Social"
        case .system: return "System"
        case .marketing: return "Marketing"
        }
    }
    
    var iconName: String {
            switch self {
            case .all: return ""
            case .social: return "social-notification"
            case .trade: return "trade-notification"
            case .marketPlace: return "market-notification"
            case .system: return "system-notification"
            case .marketing: return "marketing"
            }
        }
}
