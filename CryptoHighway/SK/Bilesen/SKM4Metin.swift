//
//  SKM4Metin.swift
//  CryptoHighway · Satoshi's Keyboard · M4 dize tablolarının METİN KAPISI (I5-0)
//
//  Dört tablo, dört kapı: `SKLfk` · `SKMergeFall` · `SKArena` · `SKBtcFall`
//  (`Localization/{en,tr}.lproj/<tablo>.strings`). Emsal `KeyNetworkMetin`:
//  kendi tablosu, kendi EN yedeği.
//
//  ⚠ `AppLocale.t` BU TABLOLARI OKUMAZ — yalnız `Localizable`a bakar ve
//    bulamayınca ham anahtarı ekrana basar. Çekirdek (`SK/Cekirdek`) metin
//    taşımaz: `SKLfkTaban.lens` → `SKLfkMetin.t("lfk.base.lens.name")`.
//

import Foundation

enum SKM4Metin {
    static func coz(_ key: String, tablo: String, yedek: [String: String]) -> String {
        let varsayilan = yedek[key] ?? key
        let cozulen = AppLocale.bundle(for: AppLocale.code)
            .localizedString(forKey: key, value: varsayilan, table: tablo)
        return cozulen.isEmpty ? varsayilan : cozulen
    }
}

/// `SKLfk.strings` — LFK.
enum SKLfkMetin {
    static let tablo = "SKLfk"

    /// EN KANONİK GÖVDE — `en.lproj/SKLfk.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "lfk.base.lens.name": "Focus Lens",
        "lfk.base.lens.passive": "targets burn longer",
        "lfk.base.lens.active": "Slow Glow",
        "lfk.base.lens.active.describe": "For 6 seconds new targets burn twice as long.",
        "lfk.base.diode.name": "Laser Diode",
        "lfk.base.diode.passive": "combo window",
        "lfk.base.diode.active": "Overcharge",
        "lfk.base.diode.active.describe": "The next 8 hits add 2 to the combo.",
        "lfk.base.sigil.name": "Keycap Sigil",
        "lfk.base.sigil.passive": "drop chance",
        "lfk.base.sigil.active": "Lucky Strike",
        "lfk.base.sigil.active.describe": "The next drop roll has double the chance.",
        "lfk.base.heatsink.name": "Heat Sink",
        "lfk.base.heatsink.passive": "slower combo drain",
        "lfk.base.heatsink.active": "Cool Head",
        "lfk.base.heatsink.active.describe": "The next broken combo is saved.",
        "lfk.base.scope.name": "Steady Scope",
        "lfk.base.scope.passive": "a losing close this small keeps the focus combo",
        "lfk.base.scope.active": "Lock-on",
        "lfk.base.scope.active.describe": "For 30 seconds profitable closes add 2 to the combo.",
        "lfk.affix.gold": "run gold",
        "lfk.affix.points": "points",
        "lfk.affix.drop": "drop chance",
        "lfk.affix.window": "combo window",
    ]

    static func t(_ key: String) -> String { SKM4Metin.coz(key, tablo: tablo, yedek: enYedek) }
}

/// `SKMergeFall.strings` — SK MERGE FALL.
enum SKMergeFallMetin {
    static let tablo = "SKMergeFall"

    /// EN KANONİK GÖVDE — `en.lproj/SKMergeFall.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "mf.rarity.common": "Common",
        "mf.rarity.rare": "Rare",
        "mf.rarity.epic": "Epic",
        "mf.rarity.relic": "Relic",
        "mf.play.title": "MERGE FALL · PLAY",
        "mf.board.title": "TODAY'S MERGE FALL BOARD",
        "mf.board.unranked": "not ranked yet",
        "mf.board.of": "of %@",
        "mf.board.best": "· best %@",
        "mf.board.leader": "leader %@ · %@",
        "mf.games.title": "YOUR GAMES",
        "mf.games.empty": "No games yet.",
        "mf.games.open": "Open",
        "mf.games.gold": "+%dg",
        "mf.hud.score": "SCORE",
        "mf.hud.highest": "HIGHEST",
        "mf.hud.next": "NEXT",
        "mf.hud.merges": "%d merges",
        "mf.speed.range": "BTC 1-min range",
        "mf.speed.row": "a row every",
        "mf.feed.connecting": "CONNECTING",
        "mf.idle.title": "Two of a tier touch,",
        "mf.idle.title2": "one of the next stays",
        "mf.idle.hint": "Tap a column to drop the keycap. The box overflowing ends the game.",
        "mf.start": "START",
        "mf.start.wait": "Starting…",
        "mf.start.market": "No live BTC price. The game waits for it.",
        "mf.start.ready": "The calmer BTC is, the slower they fall.",
        "mf.over.title": "THE BOX OVERFLOWED",
        "mf.over.stats": "%d merges · best chain ×%d · +%d gold",
        "mf.again": "PLAY AGAIN",
        "mf.verify.wait": "Counting on the server…",
        "mf.verify.ok": "VERIFIED",
        "mf.verify.preview": "the screen counted %@",
        "mf.verify.void": "NOT COUNTED",
        "mf.verify.unsent": "NOT SENT",
        "mf.verify.retry": "SEND AGAIN",
        "mf.void.slow": "The game ran longer than the market allows.",
        "mf.void.abandoned": "A newer game replaced this one.",
        "mf.void.ledger": "The move log broke the rules.",
        "mf.drop.title": "COSMETIC DROP",
        "mf.drop.pending": "Drop recorded · reaches your inventory later",
        "mf.pal.born": "A keycap is born. +%@ and more for the chain.",
        "mf.paused.offline": "Paused · waiting for live BTC",
        "mf.banner.chain": "CHAIN ×%d · +%@",
        "mf.ladder.title": "THE LADDER",
        "mf.ladder.foot": "points for making the tier · cosmetic drop chance",
        "mf.well.a11y": "Merge Fall box",
        "mf.well.a11y.column": "Column %d",
    ]

    static func t(_ key: String) -> String { SKM4Metin.coz(key, tablo: tablo, yedek: enYedek) }
}

/// `SKArena.strings` — ARENA.
enum SKArenaMetin {
    static let tablo = "SKArena"

    /// EN KANONİK GÖVDE — `en.lproj/SKArena.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "arena.league.copper": "Copper",
        "arena.league.iron": "Iron",
        "arena.league.steel": "Steel",
        "arena.league.titanium": "Titanium",
        "arena.league.obsidian": "Obsidian",
        "arena.league.genesis": "Genesis",
    ]

    static func t(_ key: String) -> String { SKM4Metin.coz(key, tablo: tablo, yedek: enYedek) }
}

/// `SKBtcFall.strings` — BTC FALL.
enum SKBtcFallMetin {
    static let tablo = "SKBtcFall"

    /// EN KANONİK GÖVDE — `en.lproj/SKBtcFall.strings` ile BİREBİR aynıdır.
    static let enYedek: [String: String] = [
        "btcfall.power.token_burn": "TOKEN BURN",
        "btcfall.power.token_burn.describe": "Removes the coin you pick.",
        "btcfall.power.pump_it": "PUMP IT",
        "btcfall.power.pump_it.describe": "Lifts the coin you pick one tier.",
        "btcfall.power.p2p_swap": "P2P SWAP",
        "btcfall.power.p2p_swap.describe": "Swaps the places of two coins.",
        "btcfall.power.dust_sweep": "DUST SWEEP",
        "btcfall.power.dust_sweep.describe": "Clears every coin of the lowest tier in the box.",
    ]

    static func t(_ key: String) -> String { SKM4Metin.coz(key, tablo: tablo, yedek: enYedek) }
}
