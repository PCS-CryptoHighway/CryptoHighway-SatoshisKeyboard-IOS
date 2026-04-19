//
//  Positions.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 31.10.2025.
//

import Foundation

struct Position: Decodable, Identifiable {
    let id: String
    let orderId: String?
    let userId: String
    let symbol: String
    let side: String
    let leverage: Int?
    let fee: Int
    let entryPrice: String
    let sizeUsd: String
    let marginUsd: String
    var pnlUsd: String
    let status: String
    let liquidationPrice: String?
    let stopLossPrice: String?
    let takeProfitPrice: String?
    let closePrice: String?
    let closeReason: String?
    let openedAt: String
    let closedAt: String?
    let mode: String
    let source: String
    let signalLocked: Bool?
    let actioned: Bool
}
