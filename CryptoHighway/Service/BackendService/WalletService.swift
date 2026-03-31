//
//  WalletService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.10.2025.
//

import Foundation
import Combine

//MARK: Create Challenge Request
struct CreateChallengeRequest: Encodable {
    let publicKey: String
    let provider: String
}

//MARK: Create Challenge Response
struct CreateChallengeResponse: Decodable {
    let data: SolanaWallet
}

struct SolanaWalletLinkRequest: Encodable {
    let challengeId: String
    let publicKey: String
    let signature: String
    let provider: String
}

struct SolanaLinkData: Codable {
    let linked: Bool
    let wallet: SolanaLink
}

struct SolanaWalletLinkResponse: Decodable {
    let data: SolanaLinkData
}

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

    func createChallenge(publicKey: String, provider: String, bearerToken: String) -> AnyPublisher<CreateChallengeResponse, APIError> {
        let endpoint = Endpoint(path: "/wallets/solana/challenge", method: .POST)
        let body = CreateChallengeRequest(publicKey: publicKey, provider: provider)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func link(challengeId: String, publicKey: String, signature: String, provider: String, bearerToken: String) -> AnyPublisher<SolanaWalletLinkResponse, APIError> {
        let endpoint = Endpoint(path: "/wallets/solana/link", method: .POST)
        let body = SolanaWalletLinkRequest(challengeId: challengeId, publicKey: publicKey, signature: signature, provider: provider)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    func updateStrategyMode(mode: String, bearerToken: String) -> AnyPublisher<StrategyModeResponse, APIError> {
        let endpoint = Endpoint(path: "/wallets/strategy-mode", method: .PATCH)
        let body = StrategyModeRequest(mode: mode)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
