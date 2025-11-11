//
//  CaravanItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 24.09.2025.
//

import Foundation

struct CaravanItem: Decodable, Identifiable{
    let id: String
    let startsAt: String
    let endsAt: String
    let itemId: String
    let name: String
    let imageUrl: String
    let defaultPrice: String
    let defaultPriceCurrency: String
    let googleProductId: String
    let appleProductId: String
}
