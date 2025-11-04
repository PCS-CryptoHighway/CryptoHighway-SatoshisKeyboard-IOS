//
//  SignalData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.11.2025.
//

import Foundation

struct SignalData: Decodable, Identifiable {
    let id: String
    let truePosition: String
    let btcPercentage: Int
    let ethPercentage: Int
    let cashPercentage: Int
    let currentMarket: String
    let marketTrend: String
    let trendValue: Double
    let mediumTermProbability: String
    let mtpiValue: Double
    let longTermProbability: String
    let ltpiValue: Double
    let description: String
    let createdAt: String
    let updatedAt: String
}
