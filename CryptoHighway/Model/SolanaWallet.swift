//
//  SolanaWallet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.10.2025.
//

import Foundation

struct SolanaWallet: Codable {
    let challengeId: String
    let expiresAt: String
    let message: String
}

struct SolanaLink: Codable {
    let solanaPublicKey: String
    let solanaProvider: String?
    let solanaLinkStatus: String
    let solanaLinkedAt: String?
}


