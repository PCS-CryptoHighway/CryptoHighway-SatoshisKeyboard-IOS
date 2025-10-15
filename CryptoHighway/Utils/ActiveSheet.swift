//
//  ActiveSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.10.2025.
//

import Foundation

enum ActiveSheet: Identifiable {
    case inventory
    case openMerchant(item: UserItem)
    case itemDetail(item: StoreItem)
    case success
    case insufficientBalance(item: StoreItem)
    
    var id: String {
        switch self {
        case .inventory: return "inventory"
        case .openMerchant(let item): return "openMerchant_\(item.id)"
        case .itemDetail(let item): return "itemDetail_\(item.id)"
        case .success: return "success"
        case .insufficientBalance(let item): return "insufficientBalance_\(item.id)"
        }
    }
}
