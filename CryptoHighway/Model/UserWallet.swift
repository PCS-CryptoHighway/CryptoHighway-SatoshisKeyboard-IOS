//
//  UserWallet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.09.2025.
//

import Foundation

struct UserWallet: Decodable, Identifiable{
    let id: String
    let userId: String
    let usdBalance: String
    let pcsBalance: String
    let solanaWalletAddress: String?
    let createdAt: String
    let updatedAt: String
}

extension UserWallet {
    var usdBalanceValue: Double{
        Double(usdBalance) ?? 0
    }
    var pcsBalanceValue: Double{
        Double(pcsBalance) ?? 0
    }
}
