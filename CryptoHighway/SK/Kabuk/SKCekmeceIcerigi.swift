//
//  SKCekmeceIcerigi.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Çekmecenin (side navigatör) İÇERİĞİ — saf veri.
//
//  ═══ KURAL ════════════════════════════════════════════════════════════════
//  Plan §0.3: *"eksiltme yasak … çekmece not defteridir. Rayda olmayan her şey
//  çekmecede."* Bu dosya o cümlenin ÖLÇÜLEBİLİR hâlidir:
//  `sk_cekmece_kapsami_guard` her `SKYol` durumunun ya bir RAYDA ya da bu
//  listelerde geçtiğini sayar. Yeni bir CH ekranı `SKYol`a girip hiçbir yere
//  bağlanmazsa nöbet kırmızı yanar — "unuttum" sessiz kalamaz.
//
//  ⚠ ÇEKMECE RAYLARI TEKRAR YAZMAZ, RAYLARDAN OKUR. Dokuz rayın 61 çipi
//    `SKDunya.ray(_:)`ten gelir; burada yalnız rayda OLMAYAN satırlar durur.
//

import Foundation

struct SKCekmeceSatiri: Identifiable, Hashable {
    let ad: String
    let hedef: SKCipHedefi
    var id: String { ad }
    var dilAnahtari: String { "sk.cekmece." + SKDilAnahtari.slug(ad) }
}

struct SKCekmeceBolumu: Identifiable {
    let baslik: String
    let satirlar: [SKCekmeceSatiri]
    var id: String { baslik }
    var dilAnahtari: String { "sk.bolum." + SKDilAnahtari.slug(baslik) }
}

enum SKCekmeceIcerigi {

    /// SK'nin rayda olmayan yüzeyleri (M0 taslağı `chrome.js` SEMBOL
    /// `MORE_SK` + §0.3'ün *"Raydan çıkanlar çekmecede: LFK (bütün sayfa),
    /// TOKEN LAUNCH, PVP ROYALE, …"* cümlesi). M3'ün üçü (TOKEN LAUNCH ·
    /// INVITE & GIFT · TRANSPARENCY) boş köke bağlı (I4-K); M4'ün üçü (LFK ·
    /// PVP ROYALE · MERGE FALL) boş köke bağlı (I5-0); M2'nin dördü (BOARDS ·
    /// STREAK & QUESTS · SK WALLET · SK INVENTORY) mevcut ekranın ikinci kapısı (M2 D2,
    /// I3-k) — ikinci ekran doğmaz. Ötekiler henüz yok.
    static let skFazlasi: [SKCekmeceSatiri] = [
        .init(ad: "LFK",             hedef: .yol(.lfk)),
        .init(ad: "TOKEN LAUNCH",    hedef: .yol(.tokenLaunch)),
        .init(ad: "PVP ROYALE",      hedef: .yol(.arenaRoyale)),
        .init(ad: "MERGE FALL",      hedef: .yol(.mergeFall)),
        .init(ad: "BOARDS",          hedef: .yol(.leaderboards)),
        .init(ad: "STREAK & QUESTS", hedef: .yol(.streakHub)),
        .init(ad: "INVITE & GIFT",   hedef: .yol(.inviteGift)),
        .init(ad: "TRANSPARENCY",    hedef: .yol(.transparency)),
        .init(ad: "SK WALLET",       hedef: .yol(.wallet)),
        .init(ad: "SK INVENTORY",    hedef: .yol(.inventory)),
    ]

    /// Bugün var olan ve HİÇBİR RAYDA olmayan CH yüzeyleri. Sıra bir
    /// hiyerarşidir: önce oyuncunun kendisi, sonra sosyal, sonra defterler,
    /// sonra para, en sonda sistem.
    static let bolumler: [SKCekmeceBolumu] = [
        .init(baslik: "ME · ACCOUNT", satirlar: [
            .init(ad: "PROFILE",        hedef: .yol(.profile)),
            .init(ad: "ACCOUNT",        hedef: .yol(.accountInfo)),
            .init(ad: "STATS",          hedef: .yol(.userStats)),
            .init(ad: "SHOWCASE",       hedef: .yol(.showcaseManagement)),
            .init(ad: "STANCE CHAMBER", hedef: .yol(.stanceChamber)),
            .init(ad: "REWARDS",        hedef: .yol(.rewards)),
        ]),
        .init(baslik: "SOCIAL", satirlar: [
            .init(ad: "FRIENDS",     hedef: .yol(.friends)),
            .init(ad: "WORLD CHAT",  hedef: .yol(.worldChat)),
            .init(ad: "MESSAGES",    hedef: .yol(.dmInbox)),
        ]),
        .init(baslik: "MARKET · TRADE", satirlar: [
            .init(ad: "MARKET",    hedef: .yol(.market)),
            .init(ad: "TRADE",     hedef: .yol(.trade)),
            .init(ad: "CARAVAN",   hedef: .yol(.terminalCaravan)),
            .init(ad: "MY ORDERS", hedef: .yol(.myOrders)),
            .init(ad: "HISTORY",   hedef: .yol(.history)),
            .init(ad: "PNL",       hedef: .yol(.pnlAnalysis)),
        ]),
        // "HONEST PART" Pro rayında; defterlerin GERİ KALANI burada — M0
        // taslağının `ch-ledgers` kümesi tek bir çipe sığmıyordu.
        .init(baslik: "LEDGERS", satirlar: [
            .init(ad: "DAY LEDGER",   hedef: .yol(.dayLedger)),
            .init(ad: "RECORD HALL",  hedef: .yol(.recordHall)),
            .init(ad: "LOCKER",       hedef: .yol(.kazanimDolabi)),
            .init(ad: "SICIL",        hedef: .yol(.kazanimSicili)),
            .init(ad: "PROOF SKINS",  hedef: .yol(.kanitKozmetikleri)),
        ]),
        .init(baslik: "STORE", satirlar: [
            .init(ad: "SUBSCRIPTIONS", hedef: .yol(.purchaseSubscriptions)),
            .init(ad: "GOLD",          hedef: .yol(.purchaseGold)),
            .init(ad: "PACKS",         hedef: .yol(.packs)),
            .init(ad: "MEMBERSHIP",    hedef: .yol(.subscriptionStatus)),
        ]),
        .init(baslik: "LOOK · SETTINGS", satirlar: [
            .init(ad: "SETTINGS",      hedef: .yol(.settings)),
            .init(ad: "GRAPHICS",      hedef: .yol(.graphicsSettings)),
            .init(ad: "NOTIFICATIONS", hedef: .yol(.notificationsSettings)),
            .init(ad: "LANGUAGE",      hedef: .yol(.chooseLanguage)),
            .init(ad: "PASSWORD",      hedef: .yol(.updatePassword)),
            .init(ad: "PRIVACY",       hedef: .yol(.privacyPolicy)),
            .init(ad: "TERMS",         hedef: .yol(.termsOfUse)),
            .init(ad: "ONBOARDING",    hedef: .yol(.onboarding)),
        ]),
    ]

    /// Çekmecede ADI GEÇEN her hedef — nöbetin saydığı küme.
    static var kapsananYollar: Set<SKYol> {
        var k = Set<SKYol>()
        for b in bolumler {
            for s in b.satirlar {
                if case .yol(let y) = s.hedef { k.insert(y) }
            }
        }
        for d in SKDunya.allCases {
            for secenek in d.pil.secenekler {
                for cip in d.ray(secenek.anahtar) {
                    if case .yol(let y) = cip.hedef { k.insert(y) }
                }
            }
        }
        return k
    }
}
