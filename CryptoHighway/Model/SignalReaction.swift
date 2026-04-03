//
//  SignalReaction.swift
//  CryptoHighway
//
//  Created by Claude on 3.04.2026.
//

import Foundation

struct ReactionsResponse: Decodable {
    let data: [ReactionCount]
}

struct ReactionCount: Decodable, Identifiable {
    let emoji: String
    let count: Int

    var id: String { emoji }
}

struct ReactResponse: Decodable {
    let data: ReactResult
}

struct ReactResult: Decodable {
    let emoji: String
    let count: Int
}
