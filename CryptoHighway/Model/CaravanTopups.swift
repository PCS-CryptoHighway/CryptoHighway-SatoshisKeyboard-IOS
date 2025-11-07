//
//  CaravanTopups.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 7.11.2025.
//

import Foundation

struct CaravanTopups: Decodable, Identifiable {
    let id: String
    let currency: String
    let amount: String
    let googleProductId: String
    let appleProductId: String
    let defaultPrice: String
    let defaultPriceCurrency: String
}
