//
//  LanguageManager.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 23.12.2025.
//

import SwiftUI

extension Notification.Name {
    static let languageChanged = Notification.Name("languageChanged")
}

class LanguageManager {
    static var shared = LanguageManager()
    @AppStorage("app_language") var currentLanguage: String = "en"
    
    var locale: Locale {
        return Locale(identifier: currentLanguage)
    }

    func setLanguage(_ lang: String) {
        currentLanguage = lang
        UserDefaults.standard.set([lang], forKey: "AppleLanguages")
        UserDefaults.standard.synchronize()

        NotificationCenter.default.post(name: .languageChanged, object: nil)
    }
}
