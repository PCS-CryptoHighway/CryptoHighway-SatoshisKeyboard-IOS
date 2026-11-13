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
enum SKYol: String, CaseIterable, Hashable {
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
    /// TRUE MIND — ayrı ekran DEĞİL: Activity'nin `TrueMindCard` çıpası
    /// (M1-E · E-2, mimari notu §9 D8: "bir ad = bir anlam"; TME de bu ad).
    case trueMind
    /// DAILY QUESTS — ayrı ekran DEĞİL: Activity'nin `QuestStripView` çıpası
    /// (D-a 2026-10-08; M0 "DAILY OPS = CH quests + SK görevleri tek liste").
    /// Şerit sunucu kapalıyken kendini gizler; çıpa yoksa kaydırma yapılmaz.
    case dailyQuests
    case signal
    case lfa
    case lfaPlay
    case lfaEquipment
    case lfaLaser
    case dojoHome
    case packs
    case skPacks

    // ── RAYDA OLMAYAN, ÇEKMECEDE OLAN CH YÜZEYLERİ ───────────────────────
    //
    // Plan §0.3: *"Kural: eksiltme yasak. Resmi CH'de ve local SK'da olan her
    // şey oyunda vardır ve side navigatörden tek tek erişilir; çekmece not
    // defteridir. Rayda olmayan her şey çekmecede."*
    //
    // Aşağıdakilerin hepsi BUGÜN var olan ekranlardır ve hiçbir raya
    // girmiyorlar. Argüman isteyen rotalar (`coinDetail(symbol:)`,
    // `clashMatch(id:)`, `directMessage(peerId:)`, `liveEventDetail(code:)`,
    // `historyDetail(params:)`) burada YOK ve bu bir eksiltme değil: bir
    // çekmece satırı bir KAPIDIR, hangi coin'e/maça/kişiye gidileceğini
    // taşıyamaz. Onların kapısı listeleridir (Pro · Clash · DM · Live
    // Events · History) ve o listeler bu listede.
    case profile
    case accountInfo
    case trade
    case friends
    case worldChat
    case dmInbox
    case market
    case history
    case pnlAnalysis
    case dayLedger
    case recordHall
    case kazanimDolabi
    case kazanimSicili
    case kanitKozmetikleri
    case rewards
    case userStats
    case showcaseManagement
    case stanceChamber
    case myOrders
    case terminalCaravan
    case subscriptionStatus
    case purchaseSubscriptions
    case purchaseGold
    case notificationsSettings
    case graphicsSettings
    case chooseLanguage
    case privacyPolicy
    case termsOfUse
    /// X151 — açık kaynak lisansları (yasal alan; Terms/Privacy'nin yanında).
    case openSourceLicenses
    case updatePassword
    /// h.53 — CH `Onboarding` sayfaları (eşik yayındayken eşikte çıkmaz).
    case onboarding

    // ── M3 YÜZEYLERİ (M3-MIMARI-NOTU §2 · I4-K kabuk sözleşmesi) ──────────
    //
    // Dokuz çip (Fun rayı 3 · Legend rayı 3 · çekmece 3) bugün BOŞ KÖKE
    // gider: `SK/Ekranlar/<Ad>Koku.swift` — başlık, ⓘ ve dürüst OFFLINE hâl;
    // servis yok, sahte satır yok. Ekranı I4-A/B/C/D doldurur, yol değişmez.
    // LEGEND onuncu kök ama `SKYol` değil: rayının ilk çipidir (`.kok`),
    // `SKDunyaKoku` onu doğrudan çizer.
    case arcade
    case events
    case manipulation
    case tokenLaunch
    case council
    case vote
    case hallOfChampions
    case transparency
    case inviteGift

    // ── M4 YÜZEYLERİ (M4-MIMARI-NOTU §2.5 · I5-0 yol sözleşmesi) ──────────
    //
    // Yedi giriş (Ranked rayı PVP · LSA · Workshop rayı LASER · Pro rayı
    // BTC FALL · çekmece LFK · PVP ROYALE · MERGE FALL) bugün BOŞ KÖKE gider:
    // `SK/Ekranlar/<Ad>Koku.swift` — başlık, ⓘ ve dürüst OFFLINE hâl; servis
    // yok, sahte satır yok. Ekranı I5-a/b/c/d/e doldurur, yol değişmez.
    // PVP ile PVP ROYALE Arena'dır ve M4'ündür (M4 §1.2 G1).
    case lfk
    case laser
    case lsa
    case mergeFall
    case arenaDuel
    case arenaRoyale
    case btcFall

    // ── KABUK 2 YÜZEYLERİ (denetim EKSİLTME 2026-10-01 · I4-K2) ───────────
    //
    // Altı SK sayfası. Dördü rayın çipi ve DÜNYA İÇİNDE açılır (`SKRayKoku`):
    // Signal › SIGNAL BOARD · ALERTS, SK·AI › LIVE FLOW · TOKEN REPORT. Biri
    // dünyanın KÖKÜ (`skEnvanter` — Keyboard › Workshop, `SKDunyaKoku` çizer;
    // `.signal`/`.lfa` emsali), biri çekmece satırı (`skBoards` — MORE · SK ›
    // BOARDS). Envanter, Boards ve Alerts bugün dürüst iskelet; doldurulacak
    // dilim yalnız bu yorumda yaşar (I3-c · M3-Boards · SK·AI uyarıları).
    case skEnvanter
    case skBoards
    case skUyarilar
    case skAkis
    case skJeton
    case skSinyalTahtasi
    /// SK › STREAK (M0 `streak` rotası; sk-streak-anatomi 2026-10-08): SK
    /// dünyasında üst çubuk 🔥 ve çekmece STREAK buraya gelir. CH'nin
    /// `StreakHubView`u (M0 `ch-streak`) Pro rayı STREAK çipinde AYNEN kalır —
    /// iki ekran, iki kapı. Nöbet: `sk_streak_kapisi_guard`.
    case skStreak

    // ── TRAIN YÜZEYLERİ (IOS-TRAIN-ISTEMCI-PLAN §1 · TI-0) ────────────────
    //
    // Train › Lessons rayının dört çipi DÜNYA İÇİNDE açılır (`SKRayKoku`):
    // LESSONS · PATHS · MASTERCLASS (PATHS ekranının `ustalik` çıpası, K-6) ·
    // PROGRESS. Kapı `SK_TRAIN_ENABLED` (`SKCipKapisi.train`). Ders oynatıcısı
    // argüman taşır (`skTrainDers(id:)`) — çip değil kart kapısıdır, burada yok.
    case trainDersler
    case trainYollar
    case trainUstalik
    case trainIlerleme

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
        case .trueMind:
            SKKabukDurumu.ortak.activityCipasi = SKRayKoku.trueMindCipasi
            router.skPushActivity()
        case .dailyQuests:
            SKKabukDurumu.ortak.activityCipasi = SKRayKoku.dailyQuestsCipasi
            router.skPushActivity()
        case .signal:         router.pushSignal()
        case .lfa:            router.pushLFA()
        case .lfaPlay:        router.pushLFAPlay()
        case .lfaEquipment:   router.pushLFACoreSettings()
        case .lfaLaser:       router.pushLFALaser()
        case .dojoHome:       router.pushDojoHome()
        case .packs:          router.pushPurchase(tab: .packs)
        case .skPacks:        router.pushSKPaketler()

        case .profile:              router.pushProfile(context: .terminal)
        case .accountInfo:          router.pushAccountInfo()
        case .trade:                router.pushTrade()
        case .friends:              router.pushFriends()
        case .worldChat:            router.pushWorldChat()
        case .dmInbox:              router.pushDmInbox()
        case .market:               router.pushMarket()
        case .history:              router.pushHistoryView()
        case .pnlAnalysis:          router.pushPnlAnalysisView()
        case .dayLedger:            router.pushDayLedger()
        case .recordHall:           router.pushRecordHall()
        case .kazanimDolabi:        router.pushKazanimDolabi()
        case .kazanimSicili:        router.pushKazanimSicili()
        case .kanitKozmetikleri:    router.pushKanitKozmetikleri()
        case .rewards:              router.pushRewards()
        case .userStats:            router.pushUserStats()
        case .showcaseManagement:   router.pushShowcaseManagement()
        case .stanceChamber:        router.pushStanceChamber()
        case .myOrders:             router.pushMyOrders()
        case .terminalCaravan:      router.pushTerminalCaravan()
        case .subscriptionStatus:   router.pushSubscriptionStatus()
        case .purchaseSubscriptions: router.pushPurchase()
        case .purchaseGold:         router.pushPurchase(tab: .gold)
        case .notificationsSettings: router.pushNotificationsSettings()
        case .graphicsSettings:     router.pushGraphicsSettings()
        case .chooseLanguage:       router.pushChooseLanguage()
        case .privacyPolicy:        router.pushPrivacyPolicy()
        case .termsOfUse:           router.pushTermsOfUse()
        case .openSourceLicenses:   router.pushOpenSourceLicenses()
        case .updatePassword:       router.pushUpdatePassword()
        case .onboarding:           router.pushOnboarding()

        case .arcade:               router.pushSkArcade()
        case .events:               router.pushSkEvents()
        case .manipulation:         router.pushSkManipulation()
        case .tokenLaunch:          router.pushSkTokenLaunch()
        case .council:              router.pushSkCouncil()
        case .vote:                 router.pushSkVote()
        case .hallOfChampions:      router.pushSkHallOfChampions()
        case .transparency:         router.pushSkTransparency()
        case .inviteGift:           router.pushSkInviteGift()

        case .lfk:                  router.pushSkLfk()
        case .laser:                router.pushSkLaser()
        case .lsa:                  router.pushSkLsa()
        case .mergeFall:            router.pushSkMergeFall()
        case .arenaDuel:            router.pushSkArenaDuel()
        case .arenaRoyale:          router.pushSkArenaRoyale()
        case .btcFall:              router.pushSkBtcFall()

        case .skEnvanter:           router.pushSkEnvanter()
        case .skBoards:             router.pushSkBoards()
        case .skUyarilar:           router.pushSkUyarilar()
        case .skAkis:               router.pushSkAkis()
        case .skJeton:              router.pushSkJeton()
        case .skStreak:             router.pushSkStreak()
        case .skSinyalTahtasi:      router.pushSkSinyalTahtasi()

        case .trainDersler:         router.pushSkTrainDersler()
        case .trainYollar:          router.pushSkTrainYollar()
        case .trainUstalik:         router.pushSkTrainYollar(cipa: SKYollar.ustalikCipasi)
        case .trainIlerleme:        router.pushSkTrainIlerleme()
        }
    }
}
