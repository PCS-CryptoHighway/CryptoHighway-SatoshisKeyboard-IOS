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
    let usdBalance: String
    let goldBalance: String
    let pcsBalance: String
    let usdReserved: String
    let goldReserved: String
    let pcsReserved: String
    let solanaPublicKey: String?
    let solanaProvider: String?
    let solanaLinkStatus: String
    let solanaLinkedAt: String?
    let solanaRevokedAt: String?
    let solanaRevokeReason: String?
    let btcBalance: String?
    let pnl: PNLInfo
}

extension UserWallet {
    var usdBalanceValue: Double {
        Double(usdBalance) ?? 0
    }
    var pcsBalanceValue: Double {
        Double(pcsBalance) ?? 0
    }
    var goldBalanceValue: Double {
        Double(goldBalance) ?? 0
    }
}

struct PNLInfo: Decodable {
    let total: PNLValues
    let usd: PNLValues
    let gold: PNLValues
}

struct PNLValues: Decodable {
    let amount: String
    let percentage: Double
}
