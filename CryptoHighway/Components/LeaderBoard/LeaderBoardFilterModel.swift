import Foundation

enum LBPeriod: String, CaseIterable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly" // UI'da Monthly gösterelim

    var query: String {
        switch self {
        case .daily:   return "period==DAILY"
        case .weekly:  return "period==WEEKLY"
        case .monthly: return "period==MONTHLY"
        }
    }
}

enum LBModule: String, CaseIterable {
    // UI başlıkları
    case cryptoMarket = "CryptoMarket"
    case mineRift     = "MineRift"
    case fightArena   = "FightArena"
    case mergeFall    = "Merge Fall"
    case market       = "Market"

    /// Backend slug
    var slug: String {
        switch self {
        case .cryptoMarket: return "crypto-market"
        case .mineRift:     return "minerift"
        case .fightArena:   return "fightarena"
        case .mergeFall:    return "mergefall"
        case .market:       return "market"
        }
    }
}
