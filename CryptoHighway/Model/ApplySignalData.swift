//
//  ApplySignalData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.12.2025.
//

import Foundation

struct ApplySignalData: Decodable {
    let applied: Bool
    let results: [ApplyOrder]
    
    struct ApplyOrder: Decodable {
        let symbol: String
        let status: String
        let orderId: String?
    }
}
