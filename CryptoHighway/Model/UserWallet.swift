//
//  UserWallet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.09.2025.
//

import Foundation

struct UserWallet: Decodable, Identifiable {
    let id: String
    let userId: String
    let mode: String
    let distributionType: String
    let solanaPublicKey: String?
    let solanaProvider: String?
    let solanaLinkStatus: String
    let solanaLinkedAt: String?
    let solanaRevokedAt: String?
    let solanaRevokeReason: String?
    let createdAt: String
    let updatedAt: String
    let poolBalances: [PoolWallet]
    let distributions: [DistributionWallet]
    let usdBalance: String
    let usdReserved: String
}

struct PoolWallet: Decodable, Identifiable {
    let id: String
    let walletId: String
    let pool: String
    let usdBalance: String
    let usdReserved: String
    let createdAt: String
    let updatedAt: String
}

struct DistributionWallet: Decodable, Identifiable {
    let id: String
    let walletId: String
    let pool: String
    let percentage: Int
}
