//
//  ApplySignalData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.12.2025.
//

import Foundation

// Legacy model kept for backward compatibility
struct ApplySignalData: Decodable {
    let applied: Bool
    let results: [ApplyOrder]?

    struct ApplyOrder: Decodable {
        let symbol: String
        let status: String
        let orderId: String?
    }
}

// V3 Execute Response
struct ExecuteSignalResponse: Decodable {
    let data: ExecuteSignalData
}

struct ExecuteSignalData: Decodable {
    let applied: Bool
    let action: String
    let message: String?
    let signalStatus: String?
    let results: [ExecuteResult]?
    let meta: ExecuteMeta?

    struct ExecuteResult: Decodable {
        let symbol: String
        let status: String
        let orderId: String?
        let positionId: String?
        let amountUsd: String?
        let error: String?
    }

    struct ExecuteMeta: Decodable {
        let cycleId: String?
        let addedMarginUsd: String?
    }
}

// Can Execute Response
struct CanExecuteResponse: Decodable {
    let data: CanExecuteData
}

struct CanExecuteData: Decodable {
    let canExecute: Bool
    let message: String?
}
