//
//  LFAStats.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.12.2025.
//

import Foundation

struct LFAStats: Decodable {
    let periodType: String
    let best: LFAStatsDetail
    let last: LFAStatsDetail
}

struct LFAStatsDetail: Decodable {
    let score: String
    let mr: String
    let rank: String
    let isBest: Bool?
}
