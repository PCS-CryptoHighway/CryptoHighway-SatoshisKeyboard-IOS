//
//  UserWallet.swift
//  CryptoHighway
//
//  Backend MemoryCore response model
//

import Foundation

struct UserWallet: Decodable, Identifiable {
    let id: String
    let userId: String
    let mode: String
    let distributionType: String?
    var strategyMode: String?
    let createdAt: String
    let updatedAt: String
    let poolBalances: [PoolWallet]
    let distributions: [DistributionWallet]?
    let p1xBalance: String
    let p1xReserved: String

    var isBarbellActive: Bool {
        strategyMode == "BARBELL"
    }

    /// Total balance as Double
    var totalBalanceDouble: Double {
        Double(p1xBalance) ?? 0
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
    var marketAvailableBalance: Double {
        if isBarbellActive {
            if let marketPool = poolBalances.first(where: { $0.pool == "MARKET" }) {
                let balance = Double(marketPool.p1xBalance) ?? 0
                let reserved = Double(marketPool.p1xReserved) ?? 0
                let available = max(balance - reserved, 0)
                if available > 0 { return available }
            }
            return totalBalanceDouble * 0.1
        }
        return totalBalanceDouble
    }

    // MARK: - Backward compatibility aliases (eski kod usdBalance kullanıyor)
    var usdBalance: String { p1xBalance }
    var usdReserved: String { p1xReserved }
}

struct PoolWallet: Decodable, Identifiable {
    let id: String
    let memoryCoreId: String
    let pool: String
    let p1xBalance: String
    let p1xReserved: String
    let createdAt: String
    let updatedAt: String

    // Backward compat
    var usdBalance: String { p1xBalance }
    var usdReserved: String { p1xReserved }
    var walletId: String { memoryCoreId }
}

struct DistributionWallet: Decodable, Identifiable {
    let id: String
    let memoryCoreId: String
    let pool: String
    let percentage: Int

    var walletId: String { memoryCoreId }
}
