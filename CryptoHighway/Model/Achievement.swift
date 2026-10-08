//
//  Achievement.swift
//  CryptoHighway
//
//  Client-side achievement system. No backend migration required —
//  computed from existing UserViewModel + SignalViewModel state. When a
//  user crosses a threshold the badge unlocks; first-unlock toast fires
//  via @AppStorage flag.
//
//  Plan §29 retention loop polish + user request: "achivements rozets
//  cerceveler oyun animasyonlari".
//

import SwiftUI

enum AchievementCategory: String, CaseIterable, Identifiable {
    case combat   = "Combat"
    case streak   = "Streak"
    case forge    = "Forge"
    case wealth   = "Wealth"
    case collector = "Collector"

    var id: String { rawValue }

    /// Ekranda görünen ad. `rawValue` KİMLİKTİR (filtre + kayıt) ve
    /// çevrilemez; gösterim ondan AYRI tutulur. [K]/[Ç]: Streak ve Forge
    /// kanonik feature adlarıdır → iki dilde de EN kalır.
    var displayName: String {
        switch self {
        case .combat:    return AppLocale.t("ach.cat.combat")
        case .streak:    return AppLocale.t("ach.cat.streak")
        case .forge:     return AppLocale.t("ach.cat.forge")
        case .wealth:    return AppLocale.t("ach.cat.wealth")
        case .collector: return AppLocale.t("ach.cat.collector")
        }
    }
    var color: String {
        switch self {
        case .combat:    return Color.brandRedHex
        case .streak:    return Color.tierAncientHex
        case .forge:     return Color.brandGoldHex
        case .wealth:    return Color.brandCyanHex
        case .collector: return Color.brandPurpleHex
        }
    }
    var icon: String {
        switch self {
        case .combat:    return "scope"
        case .streak:    return "flame.fill"
        case .forge:     return "sparkles"
        case .wealth:    return "diamond.fill"
        case .collector: return "shippingbox.fill"
        }
    }
}

struct Achievement: Identifiable, Equatable {
    let id: String
    let title: String
    let description: String
    let category: AchievementCategory
    let icon: String
    let threshold: Int
    /// `nil` = kaynağı (ilerleme · envanter · cüzdan) henüz OKUNMADI — 0 DEĞİL.
    /// Gösterim "—" basar (okunamaz rolü, `okunamaz_sifir_guard` O4).
    let progress: Int?
    let unlocked: Bool

    /// Sıralama/yakınlık hesabı içindir (gösterim değil): okunmamış ilerleme
    /// hiçbir eşiğe "yakın" sayılmaz.
    var progressPercentage: Double {
        guard threshold > 0 else { return unlocked ? 1.0 : 0.0 }
        guard let progress else { return 0 }
        return min(Double(progress) / Double(threshold), 1.0)
    }
}
