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

    init() {
        if UserDefaults.standard.string(forKey: "app_language") == nil {
            // İlk açılış default'u: cihazın DİLİ VEYA BÖLGESİ Türkiye ise Türkçe
            // (kullanıcı isteği: "indirildiği ülkeye göre"). İstanbul'dan inen,
            // telefon dili İngilizce olsa bile region=TR → Türkçe. Diğer her
            // durumda İngilizce (global default). Sadece dil koduna bakmak
            // İngilizce-telefonlu Türk kullanıcıları İngilizce başlatıyordu.
            let deviceLang = Locale.current.language.languageCode?.identifier
            let deviceRegion = Locale.current.region?.identifier
            let lang = (deviceLang == "tr" || deviceRegion == "TR") ? "tr" : "en"
            UserDefaults.standard.set(lang, forKey: "app_language")
            UserDefaults.standard.set([lang], forKey: "AppleLanguages")
            UserDefaults.standard.synchronize()
        }
    }
    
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
