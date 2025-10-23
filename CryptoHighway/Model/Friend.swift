//
//  Friend.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.10.2025.
//

import Foundation

struct Friend: Decodable, Identifiable {
    let id: String
    let username: String
    let name: String?
    let avatarUrl: String
    let createdAt: String
}
