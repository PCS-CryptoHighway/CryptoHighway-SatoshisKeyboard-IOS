//
//  VektorKaydi.swift — vektörlerin çağırdığı PROTOTİP ADLARI → Swift çekirdekleri (M4 · I5-0)
//
//  Her satır bir adaptördür: JS değerini (`JD`) Swift çekirdeğinin tipine
//  çevirir, çekirdeği çağırır, sonucu prototipin döndürdüğü BİÇİMDE geri
//  verir (alan adları dahil — `toEqual` alan alan karşılaştırır).
//
//  ⚠ BİLEREK YOK (Swift KURAL FARKI, `sk_cekirdek_guard` › SWIFT_FARKLARI):
//    `lfaBoard` `mergeFallBoard` `arenaBoard` `leagueLadder` `duelOpponent`
//    `royaleBots` `botPnlPct` — sahte oyuncu üretir (KARAR "kurgusal oyuncu
//    yok"; `sk_bot_yok_guard`) · `buildCutoffRecord` — prototipin store
//    katmanı · `store.*` — prototipin tarayıcı deposu. Bunları buraya bot ya
//    da sahte depo yazarak eklemek yasaktır; fark gerçek karşılığı (sunucu
//    uçları, M3 board.reader) yazılınca kapanır.
//
import Foundation

private func esyaOku(_ x: JD) -> SKLfkEsya {
    SKLfkEsya(taban: SKLfkTaban(rawValue: x["baseId"].metin ?? "") ?? .lens,
              nadirlik: SKLfkNadirlik(rawValue: x["rarity"].metin ?? "") ?? .common,
              arti: Int(x["plus"].sayi.isNaN ? 0 : x["plus"].sayi),
              zar: x["roll"].sayi,
              ek: SKLfkEk(rawValue: x["affix"].metin ?? "") ?? .gold,
              ekZar: x["affixRoll"].sayi)
}

private func sayiYa(_ a: [JD], _ i: Int, _ varsayilan: Double) -> Double {
    guard i < a.count else { return varsayilan }
    if case .tanimsiz = a[i] { return varsayilan }
    return a[i].sayi
}

private func hucrelerOku(_ x: JD) -> [SKMfTas?] {
    x.diziler.map { h in
        guard let o = h.nesneDegeri else { return nil }
        return SKMfTas(id: Int(o["id"]?.sayi ?? 0), kademe: Int(o["tier"]?.sayi ?? 0))
    }
}

private func hucrelerYaz(_ h: [SKMfTas?]) -> JD {
    .d(h.map { t in t.map { .n([("id", .s($0.id)), ("tier", .s($0.kademe))]) } ?? .bos })
}

private func sonuc(_ x: Double) -> SKDuelloSonucu { SKDuelloSonucu(rawValue: x) ?? .kayip }

/// Prototipin `MODULE_BUILT`ı (hepsi kurulu; mevcut `deneme` bölümüyle aynı küme).
private let kuruluModuller: [String: Bool] = [
    "arcade": true, "forge": true, "packs": true, "terminal": true, "craft": true,
    "boards": true, "legend": true, "mergeFall": true, "duel": true, "lfa": true,
    "manipulation": true, "royale": true,
]

let skVektorKaydi = SKVektorKayit(
    fn: [
        // ── ortak ─────────────────────────────────────────────────────────
        "seedHash": { a in .sayi(Double(SKHash.tohum(a[0].metin ?? ""))) },
        "visiblePath": { _ in
            .d(SKDeneme.gorunenYol(kurulu: kuruluModuller).map { s in
                var alan: [(String, JD)] = [("id", .metin(s.id)), ("fromMin", .sayi(s.baslangicDk)),
                                            ("toMin", .sayi(s.bitisDk)), ("route", .ya(s.rota)),
                                            ("module", .metin(s.modul))]
                if let t = s.tekrar { alan.append(("replay", .metin(t.rawValue))) }
                return .n(alan)
            })
        },

        // ── LFK (lfa.ts) ──────────────────────────────────────────────────
        "targetCode": { a in
            .metin(SKLfk.hedefKodu(tohum: UInt32(a[0].sayi), indeks: Int(a[1].sayi),
                                   kacin: a[2].diziler.compactMap { $0.metin }))
        },
        "targetLifeMs": { a in .sayi(SKLfk.hedefOmruMs(gecenMs: a[0].sayi, bonusYuzde: sayiYa(a, 1, 0))) },
        "maxTargetsAt": { a in .s(SKLfk.enCokHedef(gecenMs: a[0].sayi)) },
        "comboMultiplier": { a in .sayi(SKLfk.komboCarpani(a[0].sayi)) },
        "comboWindowMs": { a in .sayi(SKLfk.komboPenceresiMs(a[0].sayi, bonusMs: sayiYa(a, 1, 0))) },
        "hitPoints": { a in
            .s(SKLfk.vurusPuani(kombo: a[0].sayi, tepkiMs: a[1].sayi, omurMs: a[2].sayi, bonusYuzde: sayiYa(a, 3, 0)))
        },
        "dropChance": { a in .sayi(SKLfk.dusmeSansi(kombo: a[0].sayi, bonusYuzde: sayiYa(a, 1, 0))) },
        "rarityWeights": { a in .d(SKLfk.nadirlikAgirliklari(kombo: a[0].sayi).map { .s($0) }) },
        "pickRarity": { a in .metin(SKLfk.nadirlikSec(kombo: a[0].sayi, u: a[1].sayi).rawValue) },
        "passiveValue": { a in .sayi(SKLfk.pasifDeger(esyaOku(a[0]))) },
        "affixValue": { a in
            let e = esyaOku(a[0])
            return .sayi(SKLfk.ekDegeri(ek: e.ek, ekZar: e.ekZar, arti: e.arti))
        },
        "plusChanceBps": { a in .s(SKLfk.artiSansiBps(Int(a[0].sayi))) },
        "plusCostGold": { a in .s(SKLfk.artiBedeliGold(Int(a[0].sayi))) },
        "reforgeCostGold": { a in .s(SKLfk.yenidenDovmeBedeliGold(SKLfkNadirlik(rawValue: a[0].metin ?? "") ?? .common)) },
        "reforgeAffix": { a in
            let r = SKLfk.ekYenidenDov(ekBps: Int(a[0].sayi), zarBps: Int(a[1].sayi))
            return .n([("affix", .metin(r.ek.rawValue)), ("affixRoll", .sayi(r.ekZar))])
        },
        "loadoutEffects": { a in
            let e = SKLfk.donanimEtkileri(a[0].diziler.map(esyaOku))
            return .n([("lifePct", .sayi(e.omurYuzde)), ("windowMs", .sayi(e.pencereMs)),
                       ("dropPct", .sayi(e.dusmeYuzde)), ("drainPct", .sayi(e.erimeYuzde)),
                       ("pointsPct", .sayi(e.puanYuzde)), ("goldPct", .sayi(e.goldYuzde)),
                       ("keepLossPct", .sayi(e.kayipKorumaYuzde))])
        },
        "rollDrop": { a in
            let x = a[0]
            let zorla = x["force"].metin.flatMap(SKLfkZorlama.init(rawValue:))
            switch SKLfk.dususAt(tohum: x["seed"].metin ?? "", kosuId: x["runId"].metin ?? "",
                                 indeks: Int(x["index"].sayi), kombo: x["combo"].sayi,
                                 bonusYuzde: x["bonusPct"].sayi, zorla: zorla) {
            case .yok(let s): return .n([("kind", .metin("none")), ("chance", .sayi(s))])
            case .gold(let g, let s): return .n([("kind", .metin("gold")), ("gold", .s(g)), ("chance", .sayi(s))])
            case .esya(let s, let t, let n, let z, let e, let ez):
                return .n([("kind", .metin("item")), ("chance", .sayi(s)), ("baseId", .metin(t.rawValue)),
                           ("rarity", .metin(n.rawValue)), ("roll", .sayi(z)), ("affix", .metin(e.rawValue)),
                           ("affixRoll", .sayi(ez))])
            }
        },
        "focusDropCombo": { a in .s(SKLfk.odakDusmeKombosu(Int(a[0].sayi))) },
        "gradeOf": { a in .metin(SKLfk.not(kalite: a[0].sayi).rawValue) },
        "reflexQuality": { a in
            let r = a[0]
            return .sayi(SKLfk.laserKalitesi(enIyiKombo: r["maxCombo"].sayi, isabet: r["hits"].sayi,
                                             iska: r["misses"].sayi, yanlis: r["wrong"].sayi,
                                             ortTepkiOrani: r["avgReactionRatio"].sayi))
        },
        "focusQuality": { a in
            let r = a[0]
            return .sayi(SKLfk.lsaKalitesi(enIyiKombo: r["maxCombo"].sayi, kazanc: r["wins"].sayi,
                                           islem: r["trades"].sayi, pnlYuzde: r["pnlPct"].sayi))
        },
        "runGold": { a in
            .sayi(SKLfk.kosuGold(not: SKLfkNot(rawValue: a[0].metin ?? "") ?? .C, goldYuzde: a[1].sayi))
        },
        "focusClose": { a in
            let x = a[0]
            let r = SKLfk.lsaKapanisi(kombo: Int(x["combo"].sayi), pnlNet: x["pnlNet"].sayi,
                                      oncekiBakiye: x["balanceBefore"].sayi, kayipKorumaYuzde: x["keepLossPct"].sayi,
                                      kilitli: x["lockOn"].dogru, puanYuzde: x["pointsPct"].sayi)
            return .n([("win", .mantik(r.kazanc)), ("broke", .mantik(r.kirildi)),
                       ("comboAfter", .s(r.komboSonra)), ("points", .s(r.puan))])
        },
        "focusEndPoints": { a in .s(SKLfk.lsaBitisPuani(pnlYuzde: a[0].sayi, puanYuzde: a[1].sayi)) },

        // ── SK MERGE FALL (merge-fall.ts) ─────────────────────────────────
        "cellIndex": { a in .s(SKMergeFall.hucreIndeksi(sutun: Int(a[0].sayi), satir: Int(a[1].sayi))) },
        "emptyCells": { _ in hucrelerYaz(SKMergeFall.bosHucreler()) },
        "landingRow": { a in .s(SKMergeFall.inisSatiri(hucrelerOku(a[0]), sutun: Int(a[1].sayi))) },
        "dropKeycap": { a in
            let t = a[2]
            let r = SKMergeFall.tusDusur(hucrelerOku(a[0]), sutun: Int(a[1].sayi),
                                         tas: SKMfTas(id: Int(t["id"].sayi), kademe: Int(t["tier"].sayi)))
            return .n([("cells", hucrelerYaz(r.hucreler)),
                       ("events", .d(r.olaylar.map { e in
                           .n([("col", .s(e.sutun)), ("row", .s(e.satir)), ("fromTier", .s(e.kademeden)),
                               ("toTier", .s(e.kademeye)), ("chain", .s(e.zincir)), ("points", .s(e.puan))])
                       })),
                       ("placed", .mantik(r.yerlesti))])
        },
        "spawnTier": { a in .s(SKMergeFall.dogusKademesi(tohum: UInt32(a[0].sayi), indeks: Int(a[1].sayi))) },
        "tierPoints": { a in .s(SKMergeFall.kademePuani(Int(a[0].sayi))) },
        "chainMultiplier": { a in .sayi(SKMergeFall.zincirCarpani(Int(a[0].sayi))) },
        "rangePct": { a in
            .sayi(SKMergeFall.aralikYuzdesi(a[0].diziler.map { (t: Int($0["t"].sayi), fiyat: $0["price"].sayi) },
                                            simdi: Int(a[1].sayi)))
        },
        "fallMsPerRow": { a in .s(SKMergeFall.dususMsSatirBasina(volatiliteYuzde: a[0].sayi)) },
        "mfDropChance": { a in .sayi(SKMergeFall.dusmeSansi(kademe: Int(a[0].sayi))) },
        "mfDropRoll": { a in
            let x = a[0]
            guard let r = SKMergeFall.kozmetikZari(tohum: x["seed"].metin ?? "", oyunId: x["gameId"].metin ?? "",
                                                   indeks: Int(x["index"].sayi), kademe: Int(x["tier"].sayi),
                                                   garanti: x["guaranteed"].dogru) else { return .bos }
            return .n([("rarity", .metin(r.nadirlik)), ("pickBps", .s(r.secimBps))])
        },
        "mfGold": { a in .s(SKMergeFall.gold(skor: Int(a[0].sayi))) },

        // ── ARENA (arena.ts; rakip üreticileri YOK) ───────────────────────
        "expectedScore": { a in .sayi(SKLig.beklenenSkor(elo: a[0].sayi, rakipElo: a[1].sayi)) },
        "eloDelta": { a in
            .s(SKLig.eloFarki(elo: a[0].sayi, rakipElo: a[1].sayi, sonuc: sonuc(a[2].sayi),
                              k: sayiYa(a, 3, SKArenaSabitleri.eloK)))
        },
        "duelOutcome": { a in .sayi(SKLig.duelloSonucu(senYuzde: a[0].sayi, onlarYuzde: a[1].sayi).rawValue) },
        "duelPoints": { a in .s(SKLig.duelloPuani(sonuc: sonuc(a[0].sayi), elo: a[1].sayi, rakipElo: a[2].sayi)) },
        "duelGold": { a in .s(SKLig.duelloGold(sonuc(a[0].sayi))) },
        "leagueOf": { a in
            let l = SKLig.lig(elo: Int(a[0].sayi))
            return .n([("id", .metin(l.id)), ("name", .metin(l.ad)), ("from", .s(l.esik))])
        },
        "royaleSchedule": { a in
            let t = SKLig.royaleTakvimi(simdiMs: a[0].sayi)
            return .n([("startsAt", .sayi(t.baslar)), ("lobbyOpensAt", .sayi(t.lobiAcilir)), ("market", .metin(t.piyasa))])
        },
        "royaleMarket": { a in .metin(SKLig.royalePiyasasi(baslarMs: a[0].sayi)) },
        "nextOut": { a in
            .ya(SKLig.siradakiElenen(a[0].diziler.map { (id: $0["id"].metin ?? "", pnlYuzde: $0["pnlPct"].sayi,
                                                            elendi: $0["out"].dogru) }))
        },
        "placeForOut": { a in
            .s(SKLig.elenenSirasi(simdiyeDekElenen: Int(a[0].sayi),
                                  oyuncu: Int(sayiYa(a, 1, Double(SKArenaSabitleri.royaleOyuncu)))))
        },
        "royaleGold": { a in .s(SKLig.royaleGold(sira: Int(a[0].sayi))) },
        "royaleCosmetic": { a in .ya(SKLig.royaleKozmetigi(sira: Int(a[0].sayi))) },
        "royalePoints": { a in .s(SKLig.royalePuani(sira: Int(a[0].sayi))) },
        "fmtOrdinal": { a in .metin(SKLig.siraAdi(Int(a[0].sayi))) },
    ],
    sabit: [
        "REFLEX": .n([
            ("runMs", .sayi(SKLaserSabitleri.kosuMs)), ("lifeStartMs", .sayi(SKLaserSabitleri.omurBaslangicMs)),
            ("lifeEndMs", .sayi(SKLaserSabitleri.omurBitisMs)), ("gapMs", .sayi(SKLaserSabitleri.aralikMs)),
            ("windowStartMs", .sayi(SKLaserSabitleri.pencereBaslangicMs)),
            ("windowStepMs", .sayi(SKLaserSabitleri.pencereAdimMs)),
            ("windowMaxMs", .sayi(SKLaserSabitleri.pencereTavaniMs)),
            ("missPenaltyMs", .sayi(SKLaserSabitleri.iskaCezasiMs)),
            ("comboCap", .sayi(SKLaserSabitleri.komboTavani)), ("dropEvery", .s(SKLaserSabitleri.dusmeAraligi)),
            ("maxRolls", .s(SKLaserSabitleri.enCokZar)),
        ]),
        "MF": .n([
            ("cols", .s(SKMergeFall.sutun)), ("rows", .s(SKMergeFall.satir)),
            ("spawnBps", .d(SKMergeFall.dogusBps.map { .s($0) })), ("softDropMs", .s(SKMergeFall.yumusakDususMs)),
            ("goldPerPoints", .s(SKMergeFall.puanBasinaGold)), ("goldCap", .s(SKMergeFall.goldTavani)),
            ("spikePct", .sayi(SKMergeFall.sivriYuzde)),
        ]),
        "PAL_TIER": .s(SKMergeFall.palKademesi),
        "ARENA": .n([
            ("balance", .sayi(SKArenaSabitleri.bakiye)),
            ("duelDurationsMs", .d(SKArenaSabitleri.duelloSureleriMs.map { .s($0) })),
            ("eloStart", .s(SKArenaSabitleri.eloBaslangic)), ("eloK", .sayi(SKArenaSabitleri.eloK)),
            ("drawBandPct", .sayi(SKArenaSabitleri.beraberlikBandiYuzde)),
            ("royalePlayers", .s(SKArenaSabitleri.royaleOyuncu)), ("royaleEveryMs", .s(SKArenaSabitleri.royaleHerMs)),
            ("royaleLobbyMs", .s(SKArenaSabitleri.royaleLobiMs)), ("eliminationMs", .s(SKArenaSabitleri.elemeMs)),
            ("fastEliminationMs", .s(SKArenaSabitleri.hizliElemeMs)),
            ("royaleMarkets", .d(SKLig.royalePiyasalari.map { .metin($0) })),
        ]),
    ])
