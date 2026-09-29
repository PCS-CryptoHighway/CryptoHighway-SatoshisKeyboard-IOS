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
        "lsa.title": "FOCUS SESSION · ONE COIN, ONE CLOCK",
        "lsa.coin": "COIN",
        "lsa.length": "LENGTH",
        "lsa.minutes": "%d min",
        "lsa.stake": "Stake from your balance",
        "lsa.stake.value": "%@, back at the end with the result",
        "lsa.keyboard": "Keyboard",
        "lsa.battery": "Battery",
        "lsa.battery.value": "%@ gold · no H2O",
        "lsa.start": "LOCK ON %@ · %d MIN",
        "lsa.lockedOn": "LOCKED ON · %@",
        "lsa.session": "SESSION",
        "lsa.combo": "FOCUS COMBO",
        "lsa.combo.next": "%@x next",
        "lsa.points": "POINTS",
        "lsa.drop.next": "drop %d%% from ×2",
        "lsa.flat": "Flat · %@ on the whole %@ balance",
        "lsa.position": "%@ %@ at %@ · %@ · liq %@",
        "lsa.lockOn": "LOCK-ON",
        "lsa.lucky": "LUCKY STRIKE",
        "lsa.settling": "Time is up · the server is closing the session",
        "lsa.powers": "ITEM POWERS · ONCE PER SESSION",
        "lsa.power.empty": "Empty",
        "lsa.power.reflexOnly": "reflex only",
        "lsa.log.empty": "Profitable closes build the focus combo; a loss breaks it.",
        "lsa.log.win": "%@ · combo ×%d",
        "lsa.log.kept": "%@ · combo kept",
        "lsa.log.broken": "%@ · combo broken",
        "lsa.banner.locked": "LOCKED ON %@",
        "lsa.banner.timeUp": "TIME IS UP",
        "lsa.banner.win": "+%@ · FOCUS COMBO ×%d",
        "lsa.banner.broken": "%@ · COMBO BROKEN",
        "lsa.banner.kept": "%@ · STEADY SCOPE KEPT THE COMBO",
        "lsa.banner.reflexOnly": "%@ WORKS IN REFLEX RUNS",
        "lsa.result.over": "SESSION OVER · %@",
        "lsa.result.line": "%@ points · %d trades, %d won · best focus combo %d",
        "lsa.result.gold": "+%@ gold",
        "lsa.result.drops": "%d drops",
        "lsa.result.drop": "1 drop",
        "lsa.result.void": "Session void · no live price for 60 s · bankroll and battery returned",
        "lsa.result.again": "NEW SESSION",
        "lsa.error.offline": "Live price is offline · nothing started",
        "lsa.error.busy": "A session is already running",
        "lsa.error.battery": "Not enough gold for the battery",
        "lsa.error.funds": "A session needs a %@ stake",
        "lsa.error.ended": "The session has ended",
        "lsa.error.power": "This power was already used in this session",
        "lsa.error.open": "A position is already open in this session",
        "lsa.error.changed": "The watcher closed this position first",
        "lsa.error.account": "Create the account before playing",
        "lsa.error.closed": "NOT OPEN ON THIS SERVER",
        "lsa.error.network": "The server did not answer · nothing changed",
        "lsa.board.title": "TODAY'S LFK BOARD",
        "lsa.board.rank": "#%1$@ of %2$@ · best %3$@",
        "lsa.board.unranked": "not ranked yet of %1$@ · best %2$@",
        "lsa.board.leader": "leader %1$@ · cutoff in %2$@",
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
