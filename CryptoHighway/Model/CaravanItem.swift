//
//  CaravanItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 24.09.2025.
//

import Foundation

struct CaravanItem: Decodable, Identifiable{
    let id: String
    let itemId: String
    let name: String
    let imageUrl: String
    let itemCode: String
    let description: String
    let categoryId: String
    let category: String
    let stock: String
    let fiatAmount: String
    let fiatCurrency: String
    let googleProductId: String
    let appleProductId: String
}
