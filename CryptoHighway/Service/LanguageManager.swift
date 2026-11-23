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
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("-sk_dil_olc") { dilOlcumu() }
        #endif
    }

    #if DEBUG
    /// Ölçüm (#478, yalnız DEBUG): `-sk_dil_olc` ile açılıştan 6 sn sonra dil
    /// GERÇEK yoldan (`setLanguage`) çevrilir, 12 sn sonra geri alınır. Her
    /// adımda `UygulamaDili.kod` ve bir `AppLocale.t` çevirisi yazmadan hemen
    /// önce ve hemen sonra okunur — önbellek bayat kalırsa «sonra» eski dili
    /// gösterir. Kareler dışarıdan (simctl) aynı anlarda alınır.
    private func dilOlcumu() {
        for an in [6.0, 12.0] {
            DispatchQueue.main.asyncAfter(deadline: .now() + an) { [weak self] in
                guard let self else { return }
                let once = UygulamaDili.kod
                let hedef = once == "tr" ? "en" : "tr"
                let onceMetin = AppLocale.t("page.language")
                self.setLanguage(hedef)
                print("[dil478] t=\(Int(an)) sn \(once)→\(hedef) · kod sonra=\(UygulamaDili.kod) · page.language «\(onceMetin)» → «\(AppLocale.t("page.language"))»")
                fflush(stdout)
            }
        }
    }
    #endif
    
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
