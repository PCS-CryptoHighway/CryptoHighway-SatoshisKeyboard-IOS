//
//  GameModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.01.2026.
//

import Foundation

struct GameModel: Decodable {
    let id: String
    let name: String
    let slug: String
    let description: String
    let status: String
    let icon: String
    let gameCode: String
    let createdAt: String
    let updatedAt: String
}
