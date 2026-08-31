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

// MARK: - 🥇 ÖDÜL ÖNİZLEMESİ EŞLEMESİ (2026-08-31)

extension LBPeriod {
    /// Sunucunun ödül konfigürasyonundaki periyot adı.
    ///
    /// ⚠ `queryFragment`ten TÜRETİLMEZ, ayrı yazılır: o dize bir SORGU
    /// parçası (`periodType==DAILY`), bu ise bir DEĞER. İkisini tek yerden
    /// üretmek bir gün birini kırar ([[glossary_naming]]: her şeyin TEK adı,
    /// ama aynı ad iki farklı işi yapamaz).
    var rewardPeriodType: String {
        switch self {
        case .daily:   return "DAILY"
        case .weekly:  return "WEEKLY"
        case .monthly: return "MONTHLY"
        }
    }
}

extension LBModule {
    /// Ödül konfigürasyonundaki tahta kimliği.
    ///
    /// 🔴 VE BU `slug` İLE AYNI DEĞİL — ölçüldü: ödül konfigürasyonu yalnız
    /// BEŞ tahta için var (`minerift · fightarena · mergefall · market · lfa`).
    /// `streak` · `dailychallenge` · `achievements` · `wallet` · `mindleague`
    /// tahtalarının ödülü **YOK** ve olmadığı söylenmelidir.
    ///
    /// ⚠ `nil` DÖNMÜYOR, boş dize de dönmüyor: sunucu `active:false` +
    /// boş liste ile cevap veriyor ve ekran şeridi çizmiyor. Uydurma bir
    /// tahta adı göndermek, "ödül yok" cevabını "yanlış soru" hâline
    /// getirirdi.
    var rewardBoardId: String { slug }
}
