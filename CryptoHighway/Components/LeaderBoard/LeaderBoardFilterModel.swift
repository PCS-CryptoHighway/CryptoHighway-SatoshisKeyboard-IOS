import Foundation

enum LBPeriod: String, CaseIterable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"  // UI'da Monthly gösterelim

    var query: String {
        switch self {
        case .daily: return "periodType==DAILY"
        case .weekly: return "periodType==WEEKLY"
        case .monthly: return "periodType==MONTHLY"  // FIX (audit HIGH): 'periodT' typo → backend boş/yanlış sonuç döndürüyordu
        }
    }
}

enum LBModule: String, CaseIterable {
    // 2026-05-04 — User talebi: 6 leaderboard modülü dropdown'da görünür.
    // 2026-08-11 GÜNCELLEME: `streak` ARTIK STUB DEĞİL. O slug MIND LEAGUE'e
    // (TmeState) gidiyordu ve TME kapalı olduğu için oyuncu "Streak" seçince
    // BOŞ liste görüyordu; gerçek seri defteri ise başka bir uçta yaşıyordu.
    // Backend'de slug gerçek tahtaya bağlandı (canlı seri, bot/misafir hariç),
    // Mind League kendi adını aldı ('mindleague').
    // Hâlâ stub olanlar: dailyChallenge / achievements / wallet — Apple
    // Guideline 2.1 OK (400 yok, empty state).
    case lfa            = "Laser Focus Again"
    case market         = "Crypto Market"
    case streak         = "Streak"
    case dailyChallenge = "Daily Challenge"
    case achievements   = "Achievements"
    case wallet         = "Wallet"
    /// T7 — MIND LEAGUE (TRUE MIND). Sunucu tarafı 2026-08-11'de hazırdı
    /// (`leaderboard.service.ts` `case 'mindleague'` → `TmeState.mindScore`)
    /// ama iOS'ta modül YOKTU: tahta vardı, kapısı yoktu.
    /// ⚠ Ad [K] — "Mind League" kanonik, çevrilmez.
    case mindLeague     = "Mind League"

    /// Backend slug — `/leaderboards/{slug}` endpoint path parametre.
    var slug: String {
        switch self {
        case .lfa:            return "lfa"
        case .market:         return "market"
        case .streak:         return "streak"
        case .dailyChallenge: return "dailychallenge"
        case .achievements:   return "achievements"
        case .wallet:         return "wallet"
        case .mindLeague:     return "mindleague"
        }
    }
}
