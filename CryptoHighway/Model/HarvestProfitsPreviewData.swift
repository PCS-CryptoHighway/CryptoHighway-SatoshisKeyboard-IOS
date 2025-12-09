//
//  HarvestProfitPreviewData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.12.2025.
//

import Foundation

struct HarvestProfitsPreviewData: Decodable {
    let harvested: Int
    let totalProfitUsd: String
    let fee: PreviewFeeData
    
    struct PreviewFeeData: Decodable {
        let GOLD: Int
        let PCS: Int
    }
}
