//
//  AvatarData.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.12.2025.
//

import Foundation

struct AvatarData: Decodable, Identifiable, Equatable{
    let id: String
    let url: String
    let kind: String
}
