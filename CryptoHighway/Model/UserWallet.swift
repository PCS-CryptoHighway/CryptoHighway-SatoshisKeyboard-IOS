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
    let distributionType: String?
    var strategyMode: String?
    let solanaPublicKey: String?
    let solanaProvider: String?
    let solanaLinkStatus: String
    let solanaLinkedAt: String?
    let solanaRevokedAt: String?
    let solanaRevokeReason: String?
    let createdAt: String
    let updatedAt: String
    let poolBalances: [PoolWallet]
    let distributions: [DistributionWallet]?
    let usdBalance: String
    let usdReserved: String

    var isBarbellActive: Bool {
        strategyMode == "BARBELL"
    }

    /// Total balance as Double
    var totalBalanceDouble: Double {
        Double(usdBalance) ?? 0
    }

    /// Allocated balance for MARKET pool based on distribution percentages.
    var marketPoolAllocation: Double {
        guard isBarbellActive else { return 0 }
        if let dist = distributions?.first(where: { $0.pool == "MARKET" }) {
            return totalBalanceDouble * Double(dist.percentage) / 100.0
        }
        return totalBalanceDouble * 0.1
    }

    /// Allocated balance for SIGNAL pool based on distribution percentages.
    var signalPoolAllocation: Double {
        if let dist = distributions?.first(where: { $0.pool == "SIGNAL" }) {
            return totalBalanceDouble * Double(dist.percentage) / 100.0
        }
        return totalBalanceDouble * (isBarbellActive ? 0.9 : 1.0)
    }

    /// Available balance for manual (MARKET) trades.
    /// Uses MARKET pool balance when available, falls back to 10% of total.
    /// Wallet must be refreshed after opening positions for accurate values.
    var marketAvailableBalance: Double {
        if isBarbellActive {
            if let marketPool = poolBalances.first(where: { $0.pool == "MARKET" }) {
                let balance = Double(marketPool.usdBalance) ?? 0
                let reserved = Double(marketPool.usdReserved) ?? 0
                let available = max(balance - reserved, 0)
                if available > 0 { return available }
            }
            // Fallback: 10% of total
            return totalBalanceDouble * 0.1
        }
        return totalBalanceDouble
    }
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
