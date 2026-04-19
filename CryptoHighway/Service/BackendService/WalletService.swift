//
//  WalletService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.10.2025.
//

import Foundation
import Combine

// MARK: - Strategy Mode
struct StrategyModeRequest: Encodable {
    let mode: String
}

/// Minimal model matching the raw Wallet object the backend returns (no poolBalances/usdBalance).
struct StrategyModeWallet: Decodable {
    let id: String
    let strategyMode: String?
}

struct StrategyModeResponse: Decodable {
    let data: StrategyModeWallet
}

final class WalletService {
    static let shared = WalletService()
    private let client = APIClient()
    private init() {}

    func updateStrategyMode(mode: String, bearerToken: String) -> AnyPublisher<StrategyModeResponse, APIError> {
        let endpoint = Endpoint(path: "/memory-cores/strategy-mode", method: .PATCH)
        let body = StrategyModeRequest(mode: mode)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
