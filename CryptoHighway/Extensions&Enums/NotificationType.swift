//
//  NotificationType.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 20.01.2026.
//

import Foundation

enum NotificationType: String, CaseIterable, Identifiable {
    case all = "All"
    case marketPlace = "MARKETPLACE"
    case trade = "TRADE"
    case social = "SOCIAL"
    case system = "SYSTEM"
    case marketing = "MARKETING"
    // IOS-SIGNAL (2026-10-02) — sunucunun altıncı konusu (`NotificationTopic.SIGNAL`,
    // görev/sinyal bildirimleri). Eksikken SIGNAL satırları `?? .system`e düşüp
    // SİSTEM ikonuyla çiziliyor, sekmesi de yoktu (KARAR-NOTU 2026-10-02 §2(b)).
    // Başlık bir nokta-anahtardır: cümle-anahtar tabanı (C4) büyümez.
    case signal = "SIGNAL"
    
    var id: String {
        self.rawValue
    }
    
    var title: String {
        switch self {
        case .all:  return "All"
        case .marketPlace: return "MarketPlace"
        case .trade: return "Trade"
        case .social: return "Social"
        case .system: return "System"
        case .marketing: return "Marketing"
        case .signal: return "notif.topic.signal"
        }
    }
    
    /// X260 (TF 2017 öncesi): bildirim satırının konu etiketi. Satır ham
    /// sunucu konusunu (`SYSTEM` · `TRADE`) basıyordu — TR ekranda İngilizce
    /// kalıyordu. Ayarlar › Bildirimler konu anahtarları, uygulama dilinde büyük
    /// harfle: EN `TRADE` aynen, TR `İŞLEM`. Tanınmayan konu ham kalır (kod).
    static func satirEtiketi(_ konu: String) -> String {
        guard let tur = NotificationType(rawValue: konu.buyukHarf(.kod)) else {
            return konu.buyukHarf(.kod)
        }
        // Anahtar çözümü açık yazılır (Ayarlar › Bildirimler konu satırlarının anahtarları);
        // ham `title` literali büyük harf bağlamına girmez (`tr_buyuk_ad` K2).
        let metin: String
        switch tur {
        case .all:         return konu.buyukHarf(.kod)   // sunucu konusu değil, yalnız sekme
        case .marketPlace: metin = AppLocale.t("settings.notif.topic.marketplace")
        case .trade:       metin = AppLocale.t("settings.notif.topic.trade")
        case .social:      metin = AppLocale.t("settings.notif.topic.social")
        case .system:      metin = AppLocale.t("settings.notif.topic.system")
        case .marketing:   metin = AppLocale.t("settings.notif.topic.marketing")
        case .signal:      metin = AppLocale.t("notif.topic.signal")
        }
        return metin.buyukHarf(.dil)
    }

    var iconName: String {
            switch self {
            case .all: return ""
            case .social: return "social-notification"
            case .trade: return "trade-notification"
            case .marketPlace: return "market-notification"
            case .system: return "system-notification"
            case .marketing: return "marketing"
            case .signal: return "signals"
            }
        }
}
