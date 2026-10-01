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
        "lsa.end": "END SESSION",
        "lsa.end.retry": "TRY AGAIN",
        "lsa.ending": "Ending the session · closing at the live price",
        "lsa.end.offline": "No live %@ price to close the position · the session is still running",
        "lsa.end.network": "The server did not answer · the session is still running",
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
        "laser.void": "Run could not be verified",
        "laser.error.expired": "The run was open too long and was not counted",
        "laser.error.missing": "The server has no record of this run",
        "lfk.error.item": "This item is no longer in your inventory",
        "lfk.error.full": "All three slots are taken · unequip one first",
        "lfk.forge.closed": "+ and reforge open with the forge's verifiable dice",
        "laser.a11y.keyboard": "Laser keyboard · tap the lit key",
        "laser.again": "RUN AGAIN",
        "laser.banner.broken": "COMBO %d BROKEN",
        "laser.banner.combo": "COMBO %d",
        "laser.banner.gold": "DROP · %d GOLD",
        "laser.banner.item": "DROP · %@ · %@",
        "laser.banner.lockOn": "LOCK-ON WORKS IN FOCUS SESSIONS",
        "laser.banner.noDrop": "COMBO %1$d · NO DROP (%2$d%%)",
        "laser.banner.saved": "COOL HEAD · COMBO SAVED",
        "laser.hud.combo": "COMBO",
        "laser.hud.hits": "%1$d hits · %2$d missed",
        "laser.hud.nextDrop": "NEXT DROP ROLL",
        "laser.hud.nextDrop.done": "all 4 rolls done",
        "laser.hud.nextDrop.value": "combo %1$d · %2$d%%",
        "laser.hud.score": "SCORE",
        "laser.hud.time": "TIME",
        "laser.idle.title": "Hit the laser before it fades",
        "laser.over": "RUN OVER",
        "laser.pop.faded": "faded",
        "laser.pop.wrong": "wrong key",
        "laser.power.empty": "Empty slot",
        "laser.power.emptyHint": "Items drop from combos",
        "laser.powers": "ITEM POWERS · ONCE PER RUN",
        "laser.resend": "SEND AGAIN",
        "laser.unsent": "The run did not reach the server · nothing was counted yet",
        "laser.result.drop": "1 drop",
        "laser.result.drops": "%d drops",
        "laser.result.gold": "+%@ gold",
        "laser.result.line": "%1$@ points · best combo %2$d · %3$d hits, %4$d missed",
        "laser.sending": "Sending the run · the server replays it",
        "laser.start": "START · 45 SECONDS",
        "laser.toFocus": "FOCUS SESSION →",
        "lfk.equip": "EQUIP",
        "lfk.unequip": "UNEQUIP",
        "lfk.equipped": "EQUIPPED",
        "lfk.items": "YOUR LFK ITEMS · %d",
        "lfk.items.empty": "Build a combo: a drop rolls the first time a run's combo reaches 10, 20, 30 and 40, and your first reflex roll is a sure item.",
        "lfk.items.empty.title": "No items yet",
        "lfk.loadout": "LOADOUT · POWERS WORK ONLY IN LFK",
        "lfk.rarity.common": "Common",
        "lfk.rarity.rare": "Rare",
        "lfk.rarity.epic": "Epic",
        "lfk.rarity.relic": "Relic",
        "lfk.run.focus": "Focus %1$@ · %2$@",
        "lfk.run.laser": "Reflex · combo %d",
        "lfk.run.void": "Not counted · the run could not be verified",
        "lfk.runs": "YOUR RUNS",
        "lfk.runs.empty": "No runs yet",
        "lfk.sheet.active": "Active",
        "lfk.sheet.forge": "+ AND REFORGE",
        "lfk.sheet.form": "Form",
        "lfk.sheet.form.item": "In-game item",
        "lfk.sheet.form.nft": "Core NFT",
        "lfk.sheet.gold": "%@ gold",
        "lfk.sheet.mode": "Works in",
        "lfk.sheet.mode.reflex": "LASER",
        "lfk.sheet.mode.focus": "Focus session",
        "lfk.sheet.mode.both": "LASER and focus session",
        "lfk.sheet.passive": "Passive",
        "lfk.sheet.plus": "Next +",
        "lfk.sheet.plus.max": "At +10",
        "lfk.sheet.plus.value": "+%1$d · %2$@ gold · %3$d%%",
        "lfk.sheet.reforge": "Reforge",
        "lfk.sheet.secondary": "Secondary",
        "lfk.tab.focus": "FOCUS SESSION",
        "lfk.tab.reflex": "REFLEX",
        "laser.power.hint": "Fires once per run while the run is live",
        "lfk.unequip.hint": "Items change between runs, not during one",
        "laser.power.spent": "Used this run",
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
