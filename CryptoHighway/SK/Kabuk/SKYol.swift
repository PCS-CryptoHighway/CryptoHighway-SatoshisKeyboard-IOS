//
//  SKYol.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Ray çiplerinin GİDECEĞİ yer. `SKDunya` saf veri kalsın diye varış noktası
//  bir enum'dur; router çağrısı tek bir `switch`te toplanır.
//
//  ═══ NEDEN AYRI DOSYA ═════════════════════════════════════════════════════
//  `SKDunya` nöbet tarafından METİN olarak okunuyor. Router çağrıları oraya
//  gömülseydi nöbet ya Swift ayrıştırmak zorunda kalır ya da körleşirdi.
//  Burada tek sorumluluk var: adı bilinen bir yere gitmek.
//

import Foundation

/// Bugün GERÇEKTEN var olan CH ekranları. Listeye bir şey eklemek, o ekranın
/// yazılmış olması demektir — yazılmamış ekran `SKCipHedefi.henuzYok`tur.
enum SKYol: Hashable {
    case activity
    case itemTerminal
    case quantumForge
    case inventory
    case leaderboards
    case wallet
    case streakHub
    case dailyChallenge
    case achievements
    case highwayPass
    case liveEvents
    case vip
    case orders
    case clash
    case fightArena
    case rift
    case sefer
    case hunt
    /// Plan §0.3 rayındaki `HONEST PART`. M0 taslağı bunu `ch-ledgers` diye
    /// işaretliyor (defterlerin tamamı); bugünkü tek kapı `ProvingLedgerView`
    /// — öteki defterler (Gün Defteri · Kayıt Salonu · Kazanım Sicili)
    /// çekmecede listelenir, kaybolmaz.
    case honestPart
    case games
    case tutorials
    case settings
    case notifications
    case signal
    case lfa
    case lfaPlay
    case lfaEquipment
    case lfaLaser
    case dojoHome
    case packs

    @MainActor
    func yurut(_ router: MainFlowRouter) {
        switch self {
        case .activity:       router.skPushActivity()
        case .itemTerminal:   router.navigateToTerminal(.item)
        case .quantumForge:   router.pushQuantumForge()
        case .inventory:      router.pushInventory()
        case .leaderboards:   router.pushLeaderBoard(context: .cryptoMarket)
        case .wallet:         router.pushWallet()
        case .streakHub:      router.pushStreakHub()
        case .dailyChallenge: router.pushDailyChallenge()
        case .achievements:   router.pushAchievements()
        case .highwayPass:    router.pushHighwayPass()
        case .liveEvents:     router.pushLiveEvents()
        case .vip:            router.pushVipStatus()
        case .orders:         router.pushOrderHub()
        case .clash:          router.pushClashLobby()
        case .fightArena:     router.pushFightArenaGate()
        case .rift:           router.pushRift()
        case .sefer:          router.pushSefer()
        case .hunt:           router.pushHuntLedger()
        case .honestPart:     router.pushProvingLedger()
        case .games:          router.pushGamesHub()
        case .tutorials:      router.pushTutorials()
        case .settings:       router.pushSettings()
        case .notifications:  router.pushNotificationsScreen()
        case .signal:         router.pushSignal()
        case .lfa:            router.pushLFA()
        case .lfaPlay:        router.pushLFAPlay()
        case .lfaEquipment:   router.pushLFACoreSettings()
        case .lfaLaser:       router.pushLFALaser()
        case .dojoHome:       router.pushDojoHome()
        case .packs:          router.pushPurchase(tab: .packs)
        }
    }
}
