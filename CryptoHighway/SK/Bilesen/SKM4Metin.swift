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
        "btcfall.play.title": "BTC FALL",
        "btcfall.hub.enter": "ENTER",
        "btcfall.hud.score": "SCORE",
        "btcfall.hud.next": "NEXT",
        "btcfall.hud.best": "BEST HERE",
        "btcfall.hud.counts": "%d merges · %d drops",
        "btcfall.hud.tier": "TIER %d",
        "btcfall.ladder.title": "THE LADDER",
        "btcfall.ladder.points": "Points for the coin that is born · T9 is the top and never merges.",
        "btcfall.powers.stock": "stock %d",
        "btcfall.powers.pick1": "Tap a coin · tap the power again to cancel",
        "btcfall.powers.pick2": "Tap two coins · tap the power again to cancel",
        "btcfall.start": "START",
        "btcfall.start.hint": "Drag to aim, let go to drop.",
        "btcfall.start.wait": "Getting a seed from the game server",
        "btcfall.start.ready": "The server counts the score",
        "btcfall.leave": "END RUN",
        "btcfall.leave.title": "End this run now?",
        "btcfall.leave.later": "Leaving the screen keeps the run for later.",
        "btcfall.leave.yes": "END AND SEND",
        "btcfall.leave.no": "KEEP PLAYING",
        "btcfall.over.title": "RUN OVER",
        "btcfall.over.sensor": "The box stayed full past the line.",
        "btcfall.over.out": "A coin spilled over the edge.",
        "btcfall.over.quit": "You ended the run.",
        "btcfall.over.stats": "%d merges · %d drops · %d powers",
        "btcfall.over.again": "PLAY AGAIN",
        "btcfall.verify.wait": "The game server is checking the moves",
        "btcfall.verify.wait.short": "CHECKING",
        "btcfall.verify.ok": "VERIFIED",
        "btcfall.verify.void": "NOT COUNTED",
        "btcfall.verify.unsent": "NOT SENT",
        "btcfall.verify.retry": "SEND AGAIN",
        "btcfall.verify.paid": "Paid %@",
        "btcfall.verify.preview": "The screen counted %@",
        "btcfall.verify.already": "This run was already finished on the server.",
        "btcfall.verify.format": "The move list could not be read; the run is still open on the server.",
        "btcfall.void.ledger": "The move list could not have happened.",
        "btcfall.void.power": "A power was used too early or beyond your stock.",
        "btcfall.void.clock": "The move times do not fit the server's clock.",
        "btcfall.void.late": "It reached the server more than 10 minutes after the last move.",
        "btcfall.a11y.box": "BTC Fall box",
        "btcfall.a11y.hint": "Swipe up or down to aim, double-tap to drop.",
        "btcfall.powers.none": "none left",
        "btcfall.powers.wait": "cooling down",
        "btcfall.powers.idle": "stock %d",
        "btcfall.powers.busy": "another power is open",
        "btcfall.powers.unknown": "stock —",
    ]

    static func t(_ key: String) -> String { SKM4Metin.coz(key, tablo: tablo, yedek: enYedek) }
}
