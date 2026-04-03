//
//  SignalProgress.swift
//  CryptoHighway
//

import Foundation

struct SignalProgressResponse: Decodable {
    let data: SignalProgress
}

struct SignalProgress: Decodable {
    let currentStreak: Int
    let longestStreak: Int
    let totalExecutions: Int
    let signalLevel: Int
    let signalXp: Int
    let paidTier: Int
    let lastActiveDate: String?
}
