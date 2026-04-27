import Foundation

enum LBPeriod: String, CaseIterable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"  // UI'da Monthly gösterelim

    var query: String {
        switch self {
        case .daily: return "periodType==DAILY"
        case .weekly: return "periodType==WEEKLY"
        case .monthly: return "periodT==MONTHLY"
        }
    }
}

enum LBModule: String, CaseIterable {
    // UI başlıkları
    case cryptoMarket = "CryptoMarket"
    case mineRift = "MineRift"
    case fightArena = "FightArena"
    case mergeFall = "Merge Fall"
    case market = "Market"
    case wallet = "Wallet"
    case lfa = "Laser Focus Again"

    /// Backend slug
    var slug: String {
        switch self {
        case .cryptoMarket: return "crypto-market"
        case .mineRift: return "minerift"
        case .fightArena: return "fightarena"
        case .mergeFall: return "mergefall"
        case .market: return "market"
        case .wallet: return "wallet"
        case .lfa: return "lfa"
        }
    }
}
