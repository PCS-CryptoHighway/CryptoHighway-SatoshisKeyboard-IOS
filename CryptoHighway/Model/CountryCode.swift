//
//  CountryCode.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.09.2025.
//

import Foundation

struct CountryCode: Identifiable {
    let id = UUID()
    let code: String
    let flag: String   // flag için emoji string
}

 let countryCodes: [CountryCode] = [
    CountryCode(code: "+90", flag: "🇹🇷"),
    CountryCode(code: "+1",  flag: "🇺🇸"),
    CountryCode(code: "+44", flag: "🇬🇧"),
    CountryCode(code: "+49", flag: "🇩🇪")
]
