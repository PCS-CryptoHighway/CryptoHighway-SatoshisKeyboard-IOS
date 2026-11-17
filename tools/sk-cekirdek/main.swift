//
//  Sinav.swift — SK çekirdeğinin ÖLÇÜM HARNESS'İ (ürün kodu DEĞİL)
//
//  `swiftc` ile çekirdek dosyalarıyla birlikte derlenir, çalıştırılır ve
//  JSON basar. `tools/numbers/sk_cekirdek_guard.py` o JSON'u prototipin
//  ürettiği referansla karşılaştırır. Uygulama hedefine GİRMEZ: bu dosya
//  `tools/` altındadır, `CryptoHighway/` altında değil.
//
import Foundation

func j(_ v: Any) -> String {
    let d = try! JSONSerialization.data(withJSONObject: v, options: [.sortedKeys, .fragmentsAllowed])
    return String(data: d, encoding: .utf8)!
}

var cikti: [String: Any] = [:]

// ── (a) klavye düzeni ────────────────────────────────────────────────────
cikti["duzen"] = [
    "olcu": [
        "U": SKKlavyeDuzeni.birim,
        "GAP": SKKlavyeDuzeni.bosluk,
        "PAD": SKKlavyeDuzeni.kenar,
        "COLS": SKKlavyeDuzeni.sutun,
        "CHIN": SKKlavyeDuzeni.cene,
        "WIDTH": SKKlavyeDuzeni.genislik,
        "HEIGHT": SKKlavyeDuzeni.yukseklik,
        "KEYS_BOTTOM": SKKlavyeDuzeni.tuslarAlt,
        "dalgaKatsayisi": SKKlavyeDuzeni.dalgaKatsayisi,
        "flashMs": SKKlavyeDuzeni.parlamaSuresiMs,
    ],
    "satirSayisi": SKKlavyeDuzeni.satirlar.count,
    "tusSayisi": SKKlavyeDuzeni.tuslar.count,
    "satirlar": SKKlavyeDuzeni.satirlar.map { satir in
        satir.map { ["code": $0.kod, "label": $0.etiket, "w": $0.birim] as [String: Any] }
    },
    "yerlesim": SKKlavyeDuzeni.tuslar.map {
        ["code": $0.kod, "x": $0.x, "y": $0.y, "width": $0.genislik,
         "height": $0.yukseklik, "cx": $0.merkezX, "cy": $0.merkezY] as [String: Any]
    },
    "gecikmeler": [
        "Space": SKKlavyeDuzeni.dalgaGecikmeleriMs(kaynak: "Space"),
        "KeyQ": SKKlavyeDuzeni.dalgaGecikmeleriMs(kaynak: "KeyQ"),
        "Escape": SKKlavyeDuzeni.dalgaGecikmeleriMs(kaynak: "Escape"),
    ],
    "engraved": SKKlavyeDuzeni.kazima,
    "cracks": SKKlavyeDuzeni.catlaklar,
]

// ── (b) ses sentezi ──────────────────────────────────────────────────────
// Referans üreticiyle AYNI ölçüm koşulları: 48 kHz, tohum 1, TEK akış.
let kit = SKSesSentezi.kitiUret(sampleRate: 48_000, tohum: 1)
var sesler: [String: Any] = [:]
for ses in SKSesSentezi.sentezSirasi {
    let d = kit[ses]!
    var tepe: Double = 0
    var toplam: Double = 0
    for x in d { let m = abs(Double(x)); if m > tepe { tepe = m }; toplam += m }
    var her512: [Double] = []
    var i = 0
    while i < d.count { her512.append(Double(d[i])); i += 512 }
    sesler[ses.rawValue] = [
        "sampleRate": 48_000,
        "length": d.count,
        "peak": tepe,
        "ortalamaMutlak": toplam / Double(d.count),
        "ilk32": d.prefix(32).map { Double($0) },
        "son32": d.suffix(32).map { Double($0) },
        "her512": her512,
    ] as [String: Any]
}
cikti["ses"] = ["sampleRate": 48_000, "seed": 1, "sesler": sesler]

// ── (c) uyanış vuruşları ─────────────────────────────────────────────────
cikti["vuruslar"] = [
    "sayi": SKUyanisVuruslari.tablo.count,
    "siraSayisi": SKUyanisVuruslari.sira.count,
    "sira": SKUyanisVuruslari.sira.map { $0.rawValue },
    "beats": SKUyanisVuruslari.tablo.map {
        ["id": $0.rawValue, "saniye": $0.tabloSaniyesi!] as [String: Any]
    },
    "zamanlar": [
        "T_LINE1": SKUyanisZamanlari.satir1BaslamaMs,
        "T_LINE1_END": SKUyanisZamanlari.satir1BitisMs,
        "T_LINE2_END": SKUyanisZamanlari.satir2BitisMs,
        "T_PROMPT": SKUyanisZamanlari.istemMs,
        "WAKE_MS": SKUyanisZamanlari.uyanmaMs,
        "AI_DELAY_MS": SKUyanisZamanlari.aiGecikmesiMs,
        "OFFER_AFTER_AI_MS": SKUyanisZamanlari.teklifAiSonrasiMs,
        "RESULT_TO_BOARD_MS": SKUyanisZamanlari.sonuctanTabloyaMs,
        "BOARD_TO_CONNECT_MS": SKUyanisZamanlari.tablodanBaglantiyaMs,
        "TRANSFORM_MS": SKUyanisZamanlari.donusumMs,
        "IDENTITY_MS": SKUyanisZamanlari.kimlikMs,
    ],
]

// ── (d) kural vektörleri ─────────────────────────────────────────────────
let P = SKForgeParametreleri.prototipDemo
let BTC = SKPiyasa(id: "BTC", sembol: "BTCUSDT", acilisUcretiBps: 6, kapanisUcretiBps: 6,
                   etkiUsdPerBps: 2_500_000, odunçYuzdeSaatlik: 0.0012, kaymaBps: 1)

func adimSozlugu(_ k: SKKademe, _ arti: Int) -> [String: Any] {
    let n = SKForgeNesne(kademe: k, arti: arti)
    let a = SKForge.sonrakiAdim(n)
    let c = SKForge.adimBedeli(a, P)
    return [
        "tier": k.rawValue, "plus": arti, "type": a.tur.rawValue,
        "index": a.indeks as Any? ?? NSNull(),
        "toTier": a.nereye?.kademe.rawValue as Any? ?? NSNull(),
        "toPlus": a.nereye?.arti as Any? ?? NSNull(),
        "gold": c.gold, "usd": c.usd, "key": c.key,
        "chanceBps": SKForge.ihtimalBps(a, P, boost: false),
        "chanceBpsBoost": SKForge.ihtimalBps(a, P, boost: true),
    ]
}

func kotasyonSozlugu(_ yon: SKYon, _ marj: Double, _ kaldirac: Double, _ isaret: Double) -> [String: Any] {
    let q = SKPerpsKotasyon.kotasyon(piyasa: BTC, yon: yon, marj: marj,
                                     kaldirac: kaldirac, isaretFiyati: isaret)
    return [
        "side": yon.rawValue, "margin": marj, "leverage": kaldirac, "mark": isaret,
        "size": q.buyukluk, "qty": q.miktar, "entryPrice": q.girisFiyati,
        "openFee": q.acilisUcreti, "impactFee": q.etkiUcreti, "slippageUsd": q.kaymaUsd,
        "closeFee": q.kapanisUcreti, "borrowPerHour": q.saatlikOdunc,
        "collateral": q.teminat, "liqPrice": q.likidasyonFiyati, "openCosts": q.acilisMaliyetleri,
    ]
}

/// İşaretleme vektörleri (I-c): kotasyondan kurulan pozisyon, üç fiyat, iki an.
func isaretSozlugu(_ yon: SKYon, _ marj: Double, _ kaldirac: Double, _ isaret: Double,
                   _ fiyat: Double, _ tutmaMs: Double, _ trailPct: Double?, _ capa: Double) -> [String: Any] {
    let q = SKPerpsKotasyon.kotasyon(piyasa: BTC, yon: yon, marj: marj, kaldirac: kaldirac, isaretFiyati: isaret)
    let p = SKAcikPozisyon(yon: yon, marj: marj, buyukluk: q.buyukluk, miktar: q.miktar, girisFiyati: q.girisFiyati,
                           teminat: q.teminat, acilisMs: 1_000, kapanisUcretiBps: BTC.kapanisUcretiBps,
                           odunçYuzdeSaatlik: BTC.odunçYuzdeSaatlik, kaymaBps: BTC.kaymaBps,
                           tp: nil, sl: nil, trailPct: trailPct, trailCapasi: capa)
    let m = SKPerpsKotasyon.isaretle(p, fiyat: fiyat, simdiMs: 1_000 + tutmaMs)
    return [
        "side": yon.rawValue, "margin": marj, "leverage": kaldirac, "mark": isaret, "price": fiyat, "heldMs": tutmaMs,
        "trailPct": trailPct as Any? ?? NSNull(), "anchor": capa,
        "exitPrice": m.cikisFiyati, "upnl": m.upnl, "borrow": m.odunc, "closeFee": m.kapanisUcreti,
        "equity": m.ozSermaye, "pnlNet": m.pnlNet, "pnlPct": m.pnlPct, "liqPrice": m.likidasyonFiyati,
        "nextAnchor": SKPerpsKotasyon.sonrakiTrailCapasi(p, fiyat: fiyat),
        "trailStop": SKPerpsKotasyon.trailDurusFiyati(p) as Any? ?? NSNull(),
    ]
}

let kaldiracVektorleri: [(SKKademe, Int)] = [
    (.standard, 0), (.standard, 3), (.standard, 10),
    (.paragon, 0), (.paragon, 30), (.paragon, 80),
    (.ancient, 1), (.ancient, 150),
    (.legendary, 250), (.ancientLegendary, 750), (.primal, 1250), (.pal, 0),
]
let bataryaVektorleri: [(SKMod, Double)] = [(.fun, 250), (.ranked, 250), (.fun, 1), (.ranked, 10.5)]
let adimVektorleri: [(SKKademe, Int)] = [
    (.standard, 0), (.standard, 9), (.standard, 10),
    (.paragon, 0), (.paragon, 4), (.paragon, 80),
    (.ancient, 0), (.primal, 1250), (.pal, 0),
]
let seviyeVektorleri: [(SKKademe, Int)] = [
    (.standard, 0), (.standard, 10), (.paragon, 0), (.paragon, 1), (.primal, 1250),
]

cikti["kurallar"] = [
    "merdiven": [
        "TOTAL_LEVELS": SKKlavyeMerdiveni.toplamSeviye,
        "KEYS_STEPS": SKKlavyeMerdiveni.keysBasamaklari,
        "tiers": SKKlavyeMerdiveni.bantlar.map {
            ["id": $0.id.rawValue, "name": $0.ad, "from": $0.baslangic,
             "to": $0.bitis, "levels": $0.seviye] as [String: Any]
        },
        "kaldiraclar": kaldiracVektorleri.map { (k, p) in
            let lev = SKKlavyeMerdiveni.kaldirac(k, p)
            return ["tier": k.rawValue, "plus": p, "leverage": lev,
                    "name": SKKlavyeMerdiveni.klavyeAdi(k, p),
                    "fmt": SKKlavyeMerdiveni.kaldiracYazisi(lev, dil: .en)] as [String: Any]
        },
        "bataryalar": bataryaVektorleri.map { (m, l) in
            let b = SKKlavyeMerdiveni.bataryaBedeli(m, kaldirac: l)
            return ["mode": m.prototipAdi, "leverage": l, "gold": b.gold, "h2o": b.h2o] as [String: Any]
        },
    ],
    "forge": [
        "TOTAL_STEPS": SKForge.toplamBasamak,
        "STANDARD_STEPS": SKForge.standardBasamaklari,
        "params": [
            "keysFirst": P.keysFirst, "keysRatio": P.keysRatio, "goldBase": P.goldBase,
            "usdBase": P.usdBase, "growth": P.growth,
            "chanceBps": Dictionary(uniqueKeysWithValues: P.chanceBps.map { ($0.key.rawValue, $0.value) }),
            "transformChanceBps": P.transformChanceBps,
        ],
        "KEY_PER_KEYS": SKForge.keyPerKeys,
        "keysForFullCurve": SKForge.tamEgriKeys(P),
        "adimlar": adimVektorleri.map { adimSozlugu($0.0, $0.1) },
        "globalLevel": seviyeVektorleri.map { (k, p) in
            let n = SKForgeNesne(kademe: k, arti: p)
            return ["tier": k.rawValue, "plus": p,
                    "level": SKForge.genelSeviye(n), "steps": SKForge.atilanBasamak(n)] as [String: Any]
        },
    ],
    "odul": [
        "LANE_POOL_KEYS": SKOdul.seritHavuzuKeys,
        "PAID_RANKS": SKOdul.odenenSira,
        "TOKEN_ACCOUNT_RENT_SOL": SKOdul.tokenHesabiKirasiSol,
        "harmonik": [1, 2, 10, 100].map { ["n": $0, "h": SKOdul.harmonik($0)] as [String: Any] },
        "seritOdulu": [0, 1, 2, 3, 50, 99, 100, 101].map {
            ["rank": $0, "reward": SKOdul.seritOdulu(sira: $0)] as [String: Any]
        },
        "toplam": (1...SKOdul.odenenSira).reduce(0.0) { $0 + SKOdul.seritOdulu(sira: $1) },
        "takimPayi": [[10.0, 5, 0, -3, 2], [0.0, 0, 0, 0, 0], [-1.0, -2]].map {
            ["girdi": $0, "pay": SKOdul.takimPayi($0)] as [String: Any]
        },
        "kira": [(200.0, 0.05), (150.0, 0.02)].map {
            ["solUsd": $0.0, "keysUsd": $0.1, "keys": SKOdul.kiraKeys(solUsd: $0.0, keysUsd: $0.1)] as [String: Any]
        },
    ],
    "perps": [
        "MAINTENANCE_RATE": SKPerpsKotasyon.bakimOrani,
        "market": [
            "id": BTC.id, "symbol": BTC.sembol, "name": "Bitcoin",
            "openFeeBps": BTC.acilisUcretiBps, "closeFeeBps": BTC.kapanisUcretiBps,
            "impactUsdPerBps": BTC.etkiUsdPerBps, "borrowPctPerHour": BTC.odunçYuzdeSaatlik,
            "slippageBps": BTC.kaymaBps,
        ],
        "kotasyonlar": [
            kotasyonSozlugu(.long, 1_000, 10, 100),
            kotasyonSozlugu(.short, 1_000, 10, 100),
            kotasyonSozlugu(.long, 1_000, 5, 100),
            kotasyonSozlugu(.long, 250, 250, 65_000),
            kotasyonSozlugu(.short, 40, 3, 2_500.5),
        ],
        "isaretler": [
            isaretSozlugu(.long, 1_000, 10, 100, 101.5, 3_600_000, nil, 100.01),
            isaretSozlugu(.long, 1_000, 10, 100, 98, 60_000, 2, 100.01),
            isaretSozlugu(.short, 1_000, 10, 100, 101.5, 3_600_000, 1.5, 99.99),
            isaretSozlugu(.short, 40, 3, 2_500.5, 2_400, 7_200_000, nil, 2_500.25),
            isaretSozlugu(.long, 250, 1, 65_000, 65_650, 2_820_000, 1, 65_100),
        ],
    ],
]


// ── (B) kalan saf çekirdekler ────────────────────────────────────────────
func havuz(_ u: Double, _ d: Double) -> SKArcadeHavuzu { SKArcadeHavuzu(up: u, down: d) }

func turSozlugu(_ m: String, _ ms: Int, _ now: Int) -> [String: Any] {
    let a = SKArcade.yuruyenTur(piyasa: m, turMs: ms, simdi: now)
    let b = SKArcade.sonrakiTur(piyasa: m, turMs: ms, simdi: now)
    func d(_ t: SKArcadeTuru) -> [String: Any] {
        ["id": t.id, "openAt": t.acilisAn, "lockAt": t.kilitAn, "closeAt": t.kapanisAn]
    }
    return ["market": m, "roundMs": ms, "now": now, "running": d(a), "next": d(b)]
}

func uzlasSozlugu(_ u: Double, _ d: Double, _ s: SKArcadeTaraf, _ stake: Double,
                  _ lock: Double, _ close: Double) -> [String: Any] {
    let r = SKArcade.uzlas(sonHavuz: havuz(u, d), taraf: s, miktar: stake,
                           kilitFiyati: lock, kapanisFiyati: close)
    return ["u": u, "d": d, "side": s.rawValue, "stake": stake, "lock": lock, "close": close,
            "outcome": r.sonuc.rawValue,
            "winningSide": r.kazananTaraf?.rawValue as Any? ?? NSNull(),
            "payout": r.odeme, "profit": r.kar, "jackpot": r.ikramiye]
}

func eloSozlugu(_ e: Double, _ r: Double, _ o: SKDuelloSonucu) -> [String: Any] {
    ["elo": e, "rakip": r, "outcome": o.rawValue,
     "expected": SKLig.beklenenSkor(elo: e, rakipElo: r),
     "delta": SKLig.eloFarki(elo: e, rakipElo: r, sonuc: o),
     "points": SKLig.duelloPuani(sonuc: o, elo: e, rakipElo: r)]
}

// merge-fall senaryosu: referans üreticiyle AYNI hamleler
var mfHucreler = SKMergeFall.bosHucreler()
var mfId = 1
func mfKoy(_ col: Int, _ tier: Int) {
    let row = SKMergeFall.inisSatiri(mfHucreler, sutun: col)
    if row >= 0 { mfHucreler[SKMergeFall.hucreIndeksi(sutun: col, satir: row)] = SKMfTas(id: mfId, kademe: tier); mfId += 1 }
}
mfKoy(0, 0); mfKoy(0, 0); mfKoy(1, 1)
let mfDus = SKMergeFall.tusDusur(mfHucreler, sutun: 1, tas: SKMfTas(id: 99, kademe: 1))

// Komşu sırasını ayırt eden senaryo (gerekçe referans üreticide).
var mf2 = SKMergeFall.bosHucreler()
var mf2Id = 1
func mf2Koy(_ col: Int, _ tier: Int) {
    let row = SKMergeFall.inisSatiri(mf2, sutun: col)
    if row >= 0 { mf2[SKMergeFall.hucreIndeksi(sutun: col, satir: row)] = SKMfTas(id: mf2Id, kademe: tier); mf2Id += 1 }
}
mf2Koy(0, 0); mf2Koy(0, 0); mf2Koy(1, 0)
let mfDus2 = SKMergeFall.tusDusur(mf2, sutun: 1, tas: SKMfTas(id: 98, kademe: 0))

// işlem kaydı vektörü
let islem = SKKapanmisIslem(
    id: "t1", marketId: "BTC", side: "long", leverage: 10, margin: 1000, size: 10000,
    entryPrice: 100.01, exitPrice: 101.5, openedAt: 1, closedAt: 2, reason: "manual",
    payout: 1148.5, pnlNet: 148.5, mode: "play", waived: false, pnlPct: 14.85,
    maliyetToplami: 13.124)
let islemSir = SKIslemKaydi.oturumSirri(dunyaTohumu: "world-1", adres: "addr-1")
let islemImza = SKIslemKaydi.imzala(islem, sir: islemSir)
let islemKimlik = SKIslemKaydi.oturumAnahtariId(sir: islemSir)

// (e) KOMUT AYRIŞTIRICI — bağlam ve vektörler `referans-uret.mjs` ile birebir.
let ajanBaglam = SKAjanBaglam(kaldirac: 2, klavyeAdi: nil, kademe: .paragon, mod: .fun, sembol: "BTC",
                              fiyatlar: ["BTC": 84_000, "ETH": 2_700, "SOL": 200, "JUP": 0.5],
                              bakiye: nil, pozisyonlar: [], izlenen: ["SOL"], kosulSayisi: 0,
                              dil: .en)   // prototip EN (X404)
let ajanKomutVektorleri = [
    "", "help", "?", "what can you do", "trade for me", "autopilot please",
    "swap 2 sol to usdc on jupiter", "buy 10 h2o", "buy 3 sol real",
    "guide", "what next", "close", "close now", "tp 82000", "tp", "sl 80000", "trail 1%", "trail 0",
    "craft", "play", "switch to craft", "go to play mode",
    "clear alerts", "alert sol above 100 then long", "tell me when btc < 80k", "alert eth breaks 3000",
    "alert above 100", "alerts", "conditions",
    "unwatch", "unwatch sol", "stop watching eth", "watch eth", "watch all", "watch", "watching",
    "brief sol", "how is btc looking", "analyze", "what is the trend",
    "long sol 250", "short btc", "buy eth 100", "sell jup", "sol", "long", "long sol 250 10x", "bitcoin",
    "my position", "pnl", "quests", "trial", "gold", "balance", "how much h2o",
    "open forge", "arcade", "take me to the wallet", "show leaderboards", "join royale", "terminal",
    "what is leverage", "explain batteries", "liquidation", "what is h2o", "keys",
    "gm", "hello there", "who are you", "satoshi", "thanks", "asdf qwerty zxcv",
]

/// `AgentAction` JSON'u ile aynı şekil; `nil` alanlar (JS `undefined`) yazılmaz.
func ajanEylemSozlugu(_ e: SKAjanEylem?) -> Any {
    guard let e else { return NSNull() }
    switch e {
    case .onDoldur(let sembol, let yon, let marj):
        var d: [String: Any] = ["type": "prefill"]
        if let sembol { d["marketId"] = sembol }
        if let yon { d["side"] = yon.rawValue }
        if let marj { d["margin"] = marj }
        return d
    case .tetikler(let tp, let sl, let trail):
        var d: [String: Any] = ["type": "triggers"]
        if let tp { d["tp"] = tp }
        if let sl { d["sl"] = sl }
        if let trail { d["trailPct"] = trail }
        return d
    case .kapat: return ["type": "close"]
    case .mod(let m): return ["type": "mode", "to": m.prototipAdi]
    case .git(let r): return ["type": "navigate", "to": r.rawValue]
    case .izle(let l): return ["type": "watch", "markets": l]
    case .izlemeyiBirak(let l): return ["type": "unwatch", "markets": l]
    case .kosul(let k):
        return ["type": "condition",
                "condition": ["market": k.sembol, "op": k.yon.rawValue, "price": k.fiyat,
                              "then": k.sonra.map { $0.rawValue as Any } ?? NSNull()]]
    case .kosullariTemizle: return ["type": "clear-conditions"]
    case .okuma(let s): return ["type": "analyze", "marketId": s]
    case .gercekTakas(let t):
        return ["type": "realtx", "tx": ["from": t.from.rawValue, "to": t.to.rawValue,
                                         "amount": t.miktar, "amountIn": t.miktarTarafi.rawValue]]
    }
}

func ajanSozlugu(_ metin: String) -> [String: Any] {
    guard let i = SKAjanKomut.takasAyristir(metin, dil: .en) else { return ["metin": metin, "istek": NSNull()] }
    return ["metin": metin, "istek": ["from": i.from.rawValue, "to": i.to.rawValue,
                                      "amount": i.miktar, "amountIn": i.miktarTarafi.rawValue]]
}

let denemeEvreleri = [0, 1, 10 * 60_000, 20 * 60_000, 30 * 60_000 - 1_000, 30 * 60_000, 40 * 60_000]

/// Tip denetleyicisi için ayrı ifade (tek büyük sözlük literali zaman aşımına düştü, I-d).
let ajanKapsamSozlugu: [String: Any] = Dictionary(uniqueKeysWithValues: SKAjan.kapsamlar.map { (k, v) in
    (k.rawValue, ["watches": v.izleme, "conditions": v.kosul, "deep": v.derin, "crossMarket": v.caprazPiyasa] as [String: Any])
})
let ajanKomutSozlukleri: [[String: Any]] = ajanKomutVektorleri.map { t in
    ["metin": t, "eylem": ajanEylemSozlugu(SKAjan.komut(t, ajanBaglam).eylem)]
}
let ajanBolumu: [String: Any] = [
        "vektorler": ["swap 2 sol to usdc", "swap $1,250.5 usdc for keys", "buy 3 sol",
                      "buy 10 h2o with usdc", "sell 5 keys", "sell 2 sol for jup",
                      "swap 0 sol to usdc", "swap 2 sol to sol", "swap 2 xyz to usdc",
                      "merhaba"].map { ajanSozlugu($0) },
        "maliyet": ["slippageBps": SKAjanKomut.Maliyet.kaymaBps,
                    "networkFeeSol": SKAjanKomut.Maliyet.agUcretiSol,
                    "impact": Dictionary(uniqueKeysWithValues:
                        SKAjanKomut.Maliyet.etkiYuzdeUsdBasina.map { ($0.key.rawValue, $0.value) })],
        "kapsam": ajanKapsamSozlugu,
        "komutlar": ajanKomutSozlukleri,
    ]

cikti["cekirdekler"] = [
    "arcade": [
        "turlar": [turSozlugu("BTC", 60_000, 1_700_000_123_456), turSozlugu("SOL", 900_000, 1_700_000_123_456)],
        "odemeKati": [(100.0, 300.0, SKArcadeTaraf.up), (100, 300, .down), (0, 300, .up)].map {
            ["u": $0.0, "d": $0.1, "side": $0.2.rawValue,
             "kat": SKArcade.odemeKati(havuz($0.0, $0.1), taraf: $0.2)] as [String: Any]
        },
        "katilim": [(100.0, 300.0, SKArcadeTaraf.up, 50.0), (100, 300, .down, 50)].map { v -> [String: Any] in
            let r = SKArcade.katilimla(havuz(v.0, v.1), taraf: v.2, miktar: v.3)
            return ["u": v.0, "d": v.1, "side": v.2.rawValue, "stake": v.3, "up": r.up, "down": r.down]
        },
        "uzlasmalar": [
            uzlasSozlugu(1_000, 3_000, .up, 100, 100, 101),
            uzlasSozlugu(1_000, 3_000, .down, 100, 100, 101),
            uzlasSozlugu(1_000, 3_000, .up, 100, 100, 100),
            uzlasSozlugu(300, 5_700, .up, 100, 100, 101),
        ],
        "ikramiye": [SKArcadeTaraf.up, .down].map { s -> [String: Any] in
            let r = SKArcade.ikramiyeHavuzu(havuz(400, 600), taraf: s)
            return ["side": s.rawValue, "up": r.up, "down": r.down]
        },
        "seriler": [
            [SKArcadeTurSonucu.up, .up, .down, .down, .down], [.up], [.down, .up], [],
        ].map { r -> [String: Any] in
            let s = SKArcade.seri(r)
            return ["girdi": r.map { $0.rawValue },
                    "seri": s.map { ["side": $0.taraf.rawValue, "count": $0.sayi] as [String: Any] } as Any? ?? NSNull()]
        },
    ],
    "lig": [
        "sabitler": [
            "balance": SKArenaSabitleri.bakiye, "eloStart": SKArenaSabitleri.eloBaslangic,
            "eloK": SKArenaSabitleri.eloK, "drawBandPct": SKArenaSabitleri.beraberlikBandiYuzde,
            "royalePlayers": SKArenaSabitleri.royaleOyuncu, "royaleEveryMs": SKArenaSabitleri.royaleHerMs,
            "royaleLobbyMs": SKArenaSabitleri.royaleLobiMs, "eliminationMs": SKArenaSabitleri.elemeMs,
            "fastEliminationMs": SKArenaSabitleri.hizliElemeMs,
        ],
        "basamaklar": SKLig.basamaklar.map { ["id": $0.id, "name": $0.ad, "from": $0.esik] as [String: Any] },
        "ligler": [0, 1_099, 1_100, 1_299, 1_500, 1_899, 1_900, 2_400].map {
            ["elo": $0, "lig": SKLig.lig(elo: $0).id] as [String: Any]
        },
        "elolar": [eloSozlugu(1_200, 1_200, .kazanc), eloSozlugu(1_200, 1_200, .kayip),
                   eloSozlugu(1_200, 1_200, .beraberlik), eloSozlugu(1_000, 1_600, .kazanc),
                   eloSozlugu(1_600, 1_000, .kazanc), eloSozlugu(1_500, 1_450, .kayip)],
        "duelloSonuclari": [(5.0, 3.0), (3, 5), (5, 5.005), (-2, -2.02)].map {
            ["sen": $0.0, "onlar": $0.1,
             "sonuc": SKLig.duelloSonucu(senYuzde: $0.0, onlarYuzde: $0.1).rawValue] as [String: Any]
        },
        "royalePuanlari": [1, 2, 3, 4, 10, 11, 20].map {
            ["sira": $0, "puan": SKLig.royalePuani(sira: $0)] as [String: Any]
        },
        "royaleKozmetik": [1, 2, 3, 4].map {
            ["sira": $0, "rarity": SKLig.royaleKozmetigi(sira: $0) as Any? ?? NSNull()] as [String: Any]
        },
    ],
    "mergefall": [
        "sabitler": ["cols": SKMergeFall.sutun, "rows": SKMergeFall.satir,
                     "spawnBps": SKMergeFall.dogusBps, "softDropMs": SKMergeFall.yumusakDususMs,
                     "goldPerPoints": SKMergeFall.puanBasinaGold, "goldCap": SKMergeFall.goldTavani,
                     "palTier": SKMergeFall.palKademesi],
        "dogus": [(UInt32(1), 0), (1, 1), (1, 2), (7, 3), (99, 17)].map {
            ["seed": Int($0.0), "index": $0.1,
             "tier": SKMergeFall.dogusKademesi(tohum: $0.0, indeks: $0.1)] as [String: Any]
        },
        "kademePuani": [0, 1, 2, 3, 6].map { ["tier": $0, "puan": SKMergeFall.kademePuani($0)] as [String: Any] },
        "zincir": [0, 1, 2, 3, 5].map { ["zincir": $0, "carpan": SKMergeFall.zincirCarpani($0)] as [String: Any] },
        "dusus": [0, 0.02, 0.1, 0.3, 5].map {
            ["vol": $0, "ms": SKMergeFall.dususMsSatirBasina(volatiliteYuzde: $0)] as [String: Any]
        },
        "aralik": [
            "simdi": 1_000_000,
            "yuzde": SKMergeFall.aralikYuzdesi(
                [(t: 1_000_000 - 90_000, fiyat: 50), (t: 1_000_000 - 30_000, fiyat: 100),
                 (t: 1_000_000 - 10_000, fiyat: 110), (t: 1_000_000, fiyat: 105)], simdi: 1_000_000),
        ],
        "dusmeSansi": [0, 1, 2, 3, 4, 5, 6].map {
            ["tier": $0, "sans": SKMergeFall.dusmeSansi(kademe: $0)] as [String: Any]
        },
        "gold": [0, 399, 400, 4_000, 999_999].map { ["skor": $0, "gold": SKMergeFall.gold(skor: $0)] as [String: Any] },
        "senaryo": [
            "yerlesti": mfDus.yerlesti,
            "olaylar": mfDus.olaylar.map {
                ["col": $0.sutun, "row": $0.satir, "fromTier": $0.kademeden,
                 "toTier": $0.kademeye, "chain": $0.zincir, "points": $0.puan] as [String: Any]
            },
            "dolu": mfDus.hucreler.compactMap { $0 }.count,
        ],
        "senaryoKomsu": [
            "yerlesti": mfDus2.yerlesti,
            "olaylar": mfDus2.olaylar.map {
                ["col": $0.sutun, "row": $0.satir, "fromTier": $0.kademeden,
                 "toTier": $0.kademeye, "chain": $0.zincir, "points": $0.puan] as [String: Any]
            },
            "tahta": mfDus2.hucreler.map { $0?.kademe ?? -1 },
        ],
        "hash": [(UInt32(1), 0), (1, 1), (2_166_136_261, 5)].map {
            ["seed": Int($0.0), "index": $0.1, "birim": SKHash.birim($0.0, $0.1)] as [String: Any]
        },
        "tohum": ["a", "sk", "merge-fall"].map {
            ["metin": $0, "tohum": Int(SKHash.tohum($0))] as [String: Any]
        },
    ],
    "kesim": [
        "gunMs": SKKesimTakvimi.gunMs,
        "anahtarlar": [0, 1_700_000_000_000, 1_764_547_200_000, 1_767_225_600_000].map {
            ["ms": $0, "gun": SKKesimTakvimi.gunAnahtari($0), "gunBasi": SKKesimTakvimi.utcGunBasi($0),
             "hafta": SKKesimTakvimi.haftaAnahtari($0), "ay": SKKesimTakvimi.ayAnahtari($0),
             "sonraki": SKKesimTakvimi.sonrakiKesim(pencereBasi: $0)] as [String: Any]
        },
        "kapanis": [1_767_225_600_000, 1_767_312_000_000, 1_766_620_800_000, 1_700_000_000_000].map {
            ["ms": $0, "hafta": SKKesimTakvimi.haftaKapaniyorMu(kesimAn: $0),
             "ay": SKKesimTakvimi.ayKapaniyorMu(kesimAn: $0)] as [String: Any]
        },
    ],
    "seri": [
        "gold": [0, 1, 2, 5, 26, 100].map { ["gun": $0, "gold": SKSeriGold.gold(gun: $0)] as [String: Any] },
        "taslar": SKSeriGold.kilometreTaslari.map {
            ["gun": $0.gun, "kozmetik": $0.kozmetikId, "rozet": $0.rozetId] as [String: Any]
        },
        "sonraki": [0, 7, 8, 30, 100, 101].map {
            ["gun": $0, "sonraki": SKSeriGold.sonrakiTas(gun: $0)?.gun as Any? ?? NSNull()] as [String: Any]
        },
    ],
    "zar": [
        "taahhut": ["server-seed-1", "abc"].map {
            ["tohum": $0, "hash": SKZar.taahhut(sunucuTohumu: $0).hash] as [String: Any]
        },
        "atislar": [("server-seed-1", "client-1", 0), ("server-seed-1", "client-1", 1),
                    ("server-seed-1", "client-2", 0), ("abc", "x", 42)].map {
            ["sunucu": $0.0, "oyuncu": $0.1, "nonce": $0.2,
             "bps": SKZar.atisBps(sunucuTohumu: $0.0, oyuncuTohumu: $0.1, nonce: $0.2)] as [String: Any]
        },
        "dogrulama": {
            let s = "server-seed-1", c = "client-1", n = 3
            let bps = SKZar.atisBps(sunucuTohumu: s, oyuncuTohumu: c, nonce: n)
            let h = SKZar.taahhut(sunucuTohumu: s).hash
            return [
                ["ad": "dogru", "ok": SKZar.atisDogru(sunucuTohumu: s, hash: h, oyuncuTohumu: c, nonce: n, bps: bps)],
                ["ad": "bozuk-bps", "ok": SKZar.atisDogru(sunucuTohumu: s, hash: h, oyuncuTohumu: c, nonce: n, bps: bps + 1)],
                ["ad": "bozuk-hash", "ok": SKZar.atisDogru(sunucuTohumu: s, hash: "deadbeef", oyuncuTohumu: c, nonce: n, bps: bps)],
            ] as [[String: Any]]
        }(),
    ],
    "islem": [
        "kanonik": SKIslemKaydi.kanonik(islem),
        "sir": islemSir, "anahtarId": islemKimlik, "imza": islemImza,
        "dogrulama": [
            ["ad": "dogru", "ok": SKIslemKaydi.dogrula(islem, oturumAnahtariId: islemKimlik, imza: islemImza, sir: islemSir)],
            ["ad": "baska-sir", "ok": SKIslemKaydi.dogrula(
                islem, oturumAnahtariId: islemKimlik, imza: islemImza,
                sir: SKIslemKaydi.oturumSirri(dunyaTohumu: "world-2", adres: "addr-1"))],
            ["ad": "degistirilmis", "ok": SKIslemKaydi.dogrula(
                SKKapanmisIslem(id: islem.id, marketId: islem.marketId, side: islem.side,
                                leverage: islem.leverage, margin: islem.margin, size: islem.size,
                                entryPrice: islem.entryPrice, exitPrice: islem.exitPrice,
                                openedAt: islem.openedAt, closedAt: islem.closedAt, reason: islem.reason,
                                payout: islem.payout, pnlNet: 999, mode: islem.mode,
                                waived: islem.waived, pnlPct: islem.pnlPct,
                                maliyetToplami: islem.maliyetToplami),
                oturumAnahtariId: islemKimlik, imza: islemImza, sir: islemSir)],
        ] as [[String: Any]],
    ],
    "ajan": ajanBolumu,
    "deneme": [
        "sureMs": SKDeneme.sureMs,
        "acilimlar": SKDeneme.acilimlar.map {
            ["tier": $0.kademe.rawValue, "plus": $0.arti, "atMs": $0.anMs] as [String: Any]
        },
        "id": [SKKademe.paragon, .ancient].map {
            ["tier": $0.rawValue, "id": SKDeneme.denemeId($0)] as [String: Any]
        },
        "evreler": denemeEvreleri.map { ms -> [String: Any] in
            let f = SKDeneme.evre(baslangicMs: 0, simdiMs: ms)!
            return ["gecen": ms, "elapsed": f.gecenMs, "remaining": f.kalanMs,
                    "acilan": f.acilanlar.count,
                    "sonraki": f.sonraki?.kademe.rawValue as Any? ?? NSNull(),
                    "ending": f.bitiyor, "ended": f.bitti]
        },
        "yol": SKDeneme.yol.map {
            ["id": $0.id, "fromMin": $0.baslangicDk, "toMin": $0.bitisDk,
             "route": $0.rota as Any? ?? NSNull(), "module": $0.modul,
             "replay": $0.tekrar?.rawValue as Any? ?? NSNull()] as [String: Any]
        },
        "gorunen": SKDeneme.gorunenYol(kurulu: [
            "arcade": true, "forge": true, "packs": true, "terminal": true, "craft": true,
            "boards": true, "legend": true, "mergeFall": true, "duel": true, "lfa": true,
            "manipulation": true, "royale": true,
        ]).map { $0.id },
    ],
]

// ── (B) parçacıklar ──────────────────────────────────────────────────────
// Referans üreticiyle AYNI sıra ve AYNI tohum: köz 6 · kıvılcım 4 ·
// tuş 3 · buhar 3. Akış tek üreteçten gider (ses kitindeki aynı sözleşme).
var parcaRng = SKMulberry32(tohum: 7)
var parcalar: [SKParcacik] = []
for (tur, x, y, sayi, guc) in [(SKParcacikTuru.ember, 100.0, 200.0, 6, 1.5),
                               (.spark, 10, 20, 4, 1),
                               (.keycap, 0, 0, 3, 2),
                               (.steam, 5, 5, 3, 1)] {
    parcalar += SKParcacikFizigi.uret(tur: tur, x: x, y: y, sayi: sayi, guc: guc,
                                      mevcut: parcalar.count, gurultu: &parcaRng)
}
cikti["parcacik"] = [
    "seed": 7,
    "enFazla": SKParcacikFizigi.enFazla,
    "karakterler": SKParcacikFizigi.tusKarakterleri,
    "fizik": [
        "dtTavani": SKParcacikFizigi.dtTavani,
        "kareCarpani": SKParcacikFizigi.kareCarpani,
        "yercekimi": SKParcacikFizigi.yercekimi,
        "kozTitremesi": SKParcacikFizigi.kozTitremesi,
    ],
    "dogus": parcalar.map {
        ["kind": $0.tur.rawValue, "x": $0.x, "y": $0.y, "vx": $0.vx, "vy": $0.vy,
         "life": $0.omur, "size": $0.boy, "rot": $0.aci, "vr": $0.aciHizi,
         "char": $0.karakter] as [String: Any]
    },
    // (M1-C4) çizim yarısı — `SKParcacikBoyasi.prototip`
    "boya": { () -> [String: Any] in
        let b = SKParcacikBoyasi.prototip
        return ["kozSicak": b.kozSicak, "kozSoguk": b.kozSoguk, "kozGolge": b.kozGolge,
                "kozEsik": b.kozEsik, "kozBulanik": b.kozBulanik,
                "kozOpaklikTaban": b.kozOpaklikTaban, "kozOpaklikOynak": b.kozOpaklikOynak,
                "kivilcim": b.kivilcim, "kivilcimGolge": b.kivilcimGolge,
                "kivilcimBulanik": b.kivilcimBulanik, "kivilcimIz": b.kivilcimIz,
                "tusOpaklikCarpani": b.tusOpaklikCarpani, "tusZemin": b.tusZemin,
                "tusKenar": b.tusKenar, "tusKenarKalinlik": b.tusKenarKalinlik,
                "tusKose": b.tusKose, "tusHarf": b.tusHarf, "tusHarfOrani": b.tusHarfOrani,
                "buharOpaklik": b.buharOpaklik, "buhar": b.buhar,
                "buharTaban": b.buharTaban, "buharCarpan": b.buharCarpan]
    }(),
]

// ── (M1-C3) klavye malzemesi ───────────────────────────────────────────────
func gorunumJSON(_ g: SKKlavyeGorunumu) -> [String: Any] {
    ["caseTop": g.kasaUst, "caseBottom": g.kasaAlt, "caseEdge": g.kasaKenar,
     "cap": g.kapak, "capEdge": g.kapakKenar, "dish": g.canak, "legend": g.harf,
     "glow": g.parlama, "glowBase": g.parlamaTabani]
}
let uy = SKKlavyeMalzemesi.uyanik
let fl = SKKlavyeMalzemesi.flas
cikti["malzeme"] = [
    "isi": ["glowPos": SKKlavyeMalzemesi.isiParlamaArtisi, "glowNeg": SKKlavyeMalzemesi.isiParlamaAzalisi,
            "emberThreshold": SKKlavyeMalzemesi.kozEsigi, "emberGain": SKKlavyeMalzemesi.kozCarpani,
            "ember": SKKlavyeMalzemesi.koz],
    "tier": Dictionary(uniqueKeysWithValues: SKKlavyeKademesi.allCases.map {
        ($0.rawValue, gorunumJSON(SKKlavyeMalzemesi.gorunum($0)))
    }),
    "tierOrder": SKKlavyeKademesi.allCases.map { $0.rawValue },
    "legend": gorunumJSON(SKKlavyeMalzemesi.efsane),
    "uyanik": ["capEdge": uy.kapakKenar, "dish": uy.canak, "legend": uy.harf,
               "paragonCaseEdge": uy.paragonKasaKenar,
               "standardGlow": uy.standardParlama, "paragonGlow": uy.paragonParlama],
    "flas": ["cap": fl.kapak, "capEdge": fl.kapakKenar, "dish": fl.canak, "legend": fl.harf,
             "layer": fl.katman, "layerOpacity": fl.katmanOpaklik],
    "sureler": ["capMs": SKKlavyeMalzemesi.kapakGecisMs, "caseMs": SKKlavyeMalzemesi.kasaGecisMs,
                "glowMs": SKKlavyeMalzemesi.parlamaGecisMs,
                "flashLayerMs": SKKlavyeMalzemesi.flasKatmaniMs,
                "pressPx": SKKlavyeMalzemesi.basisCokmesi],
    // (M2 · I3-i) doku — `KeyboardArt.tsx` + `keyboard.css` + `app.css`
    "doku": {
        let d = SKKlavyeDokuVerisi.self
        let kareler = { (k: [SKKareNoktasi]) in k.map { [$0.oran, $0.deger] } }
        return [
            "kazima": d.kazima, "catlaklar": d.catlaklar,
            "parlamaBulanik": d.parlamaBulanik, "yumusakBulanik": d.yumusakBulanik,
            "asinma": ["adim": d.asinmaAdimi, "aci": d.asinmaAcisi, "renk": d.asinma,
                       "kalinlik": d.asinmaKalinlik, "opaklik": d.asinmaOpaklik],
            "dikis": ["tasma": d.dikisTasma, "kose": d.dikisKose, "renk": d.dikis],
            "catlak": ["pariltiKalinlik": d.catlakPariltiKalinlik, "cekirdek": d.catlakCekirdek,
                       "cekirdekKalinlik": d.catlakCekirdekKalinlik],
            "kazimaYazi": ["punto": d.kazimaPunto, "aralikEm": d.kazimaAralikEm],
            "kazimaParilti": d.kazimaParilti, "kazimaPariltiAL": d.kazimaPariltiAL,
            "kalpAtisiMs": d.kalpAtisiMs, "korTitremesiMs": d.korTitremesiMs,
            "kalpAtisi": kareler(d.kalpAtisi), "korTitremesi": kareler(d.korTitremesi),
            "sizinti": ["ms": d.korSizintisiMs, "guc": d.korSizintisiGucu],
        ] as [String: Any]
    }(),
] as [String: Any]

// Besleme tazeliği (denetim D, 2026-09-25) — prototip `sim/prices.ts`.
let beslemeYaslari = [0, 2_000, 14_999, 15_000, 15_001, 17_000, 60_000]
cikti["besleme"] = [
    "STALE_MS": SKBeslemeTazeligi.bayatlikMs,
    "CHECK_MS": SKBeslemeTazeligi.denetimMs,
    "yaslar": beslemeYaslari,
    "bayat": beslemeYaslari.map { SKBeslemeTazeligi.bayat(yasMs: $0) },
] as [String: Any]

// ── (M4 · I5-0) LFK — `SKLfk` (prototip `sim/lfa.ts`) ─────────────────────
// Referans üreticinin `lfa()` bölümüyle AYNI girdiler, AYNI anahtarlar.
func lfkEsya(_ t: SKLfkTaban, _ n: SKLfkNadirlik, _ p: Int, _ z: Double,
             _ e: SKLfkEk = .gold, _ ez: Double = 0) -> SKLfkEsya {
    SKLfkEsya(taban: t, nadirlik: n, arti: p, zar: z, ek: e, ekZar: ez)
}
func lfkDusus(_ d: SKLfkDusus) -> [String: Any] {
    switch d {
    case .yok(let s): return ["kind": "none", "chance": s]
    case .gold(let g, let s): return ["kind": "gold", "gold": g, "chance": s]
    case .esya(let s, let t, let n, let z, let e, let ez):
        return ["kind": "item", "chance": s, "baseId": t.rawValue, "rarity": n.rawValue,
                "roll": z, "affix": e.rawValue, "affixRoll": ez]
    }
}
func lfkEtki(_ e: SKLfkEtkiler) -> [String: Any] {
    ["lifePct": e.omurYuzde, "windowMs": e.pencereMs, "dropPct": e.dusmeYuzde, "drainPct": e.erimeYuzde,
     "pointsPct": e.puanYuzde, "goldPct": e.goldYuzde, "keepLossPct": e.kayipKorumaYuzde]
}
let lfkTohumlari: [UInt32] = [SKHash.tohum("m7"), 12_345]
let lfkKombolari: [Double] = [-1, 0, 1, 10, 39, 40, 41, 90]
let lfkDonanimlari: [[SKLfkEsya]] = [
    [lfkEsya(.lens, .common, 0, 0.5, .gold, 0.5), lfkEsya(.diode, .rare, 3, 0.2, .window, 1),
     lfkEsya(.sigil, .epic, 10, 1, .drop, 0.3), lfkEsya(.heatsink, .relic, 7, 0.9, .points, 0.7)],
    [lfkEsya(.scope, .common, 0, 0, .gold, 0), lfkEsya(.scope, .relic, 10, 1, .window, 0.25)]
        + Array(repeating: lfkEsya(.heatsink, .relic, 10, 1), count: 5),
]
let lfkNotlari: [SKLfkNot] = [.S, .A, .B, .C]
cikti["lfa"] = [
    "sabitler": [
        "reflex": ["runMs": SKLaserSabitleri.kosuMs, "lifeStartMs": SKLaserSabitleri.omurBaslangicMs,
                   "lifeEndMs": SKLaserSabitleri.omurBitisMs, "gapMs": SKLaserSabitleri.aralikMs,
                   "windowStartMs": SKLaserSabitleri.pencereBaslangicMs,
                   "windowStepMs": SKLaserSabitleri.pencereAdimMs,
                   "windowMaxMs": SKLaserSabitleri.pencereTavaniMs,
                   "missPenaltyMs": SKLaserSabitleri.iskaCezasiMs, "comboCap": SKLaserSabitleri.komboTavani,
                   "dropEvery": SKLaserSabitleri.dusmeAraligi, "maxRolls": SKLaserSabitleri.enCokZar],
        "focus": ["stake": SKLsaSabitleri.stake, "durationsMs": SKLsaSabitleri.surelerMs,
                  "winPoints": SKLsaSabitleri.kazancPuani, "pnlPointsPerPct": SKLsaSabitleri.pnlYuzdeBasinaPuan],
        "maxPlus": SKLfk.artiTavani,
        "rarities": SKLfkNadirlik.allCases.map { $0.rawValue },
        "rarityPower": SKLfkNadirlik.allCases.map { $0.guc },
        "bases": SKLfkTaban.allCases.map {
            ["id": $0.rawValue, "mode": $0.mod.rawValue, "unit": $0.pasif.birim.rawValue, "min": $0.pasif.min,
             "max": $0.pasif.max, "active": $0.aktif.id, "durationMs": $0.aktif.sureMs] as [String: Any]
        },
        "affixes": SKLfkEk.allCases.map {
            ["id": $0.rawValue, "unit": $0.aralik.birim.rawValue, "min": $0.aralik.min, "max": $0.aralik.max] as [String: Any]
        },
        "gradeGold": lfkNotlari.map { $0.gold },
    ] as [String: Any],
    "hedefKodlari": SKLfk.hedefKodlari,
    "hedefler": lfkTohumlari.flatMap { s in (0..<10).map { i -> [String: Any] in
        let bos = SKLfk.hedefKodu(tohum: s, indeks: i, kacin: [])
        return ["seed": s, "index": i, "bos": bos, "kacinan": SKLfk.hedefKodu(tohum: s, indeks: i, kacin: [bos])]
    } },
    "omur": [0.0, 11_250, 22_500, 45_000, 90_000].flatMap { e in [0.0, 10].map { b in
        ["gecen": e, "bonus": b, "ms": SKLfk.hedefOmruMs(gecenMs: e, bonusYuzde: b)] as [String: Any]
    } },
    "enCokHedef": [0.0, 14_999, 15_000, 29_999, 30_000, 44_999].map {
        ["gecen": $0, "sayi": SKLfk.enCokHedef(gecenMs: $0)] as [String: Any]
    },
    "kombo": lfkKombolari.map { c in
        ["kombo": c, "carpan": SKLfk.komboCarpani(c), "pencere": SKLfk.komboPenceresiMs(c),
         "pencereBonus": SKLfk.komboPenceresiMs(c, bonusMs: 100), "dusme": SKLfk.dusmeSansi(kombo: c),
         "dusmeBonus": SKLfk.dusmeSansi(kombo: c, bonusYuzde: 50),
         "agirlik": SKLfk.nadirlikAgirliklari(kombo: c)] as [String: Any]
    },
    "vurus": [[0.0, 0, 1_000, 0], [10, 500, 1_000, 0], [40, 999, 1_000, 20], [5, 1_500, 1_000, 0], [3, 250, 700, 7.5]]
        .map { v in
            ["kombo": v[0], "tepki": v[1], "omur": v[2], "bonus": v[3],
             "puan": SKLfk.vurusPuani(kombo: v[0], tepkiMs: v[1], omurMs: v[2], bonusYuzde: v[3])] as [String: Any]
        },
    "nadirlikSec": [0.0, 20, 40].flatMap { c in [0.0, 0.5, 0.7, 0.9, 0.99].map { u in
        ["kombo": c, "u": u, "nadirlik": SKLfk.nadirlikSec(kombo: c, u: u).rawValue] as [String: Any]
    } },
    "pasif": SKLfkTaban.allCases.flatMap { t in [SKLfkNadirlik.common, .relic].flatMap { n in
        [0, 10].flatMap { p in [0.0, 0.5, 1].map { z in
            ["base": t.rawValue, "rarity": n.rawValue, "plus": p, "roll": z,
             "deger": SKLfk.pasifDeger(lfkEsya(t, n, p, z))] as [String: Any]
        } }
    } },
    "ek": SKLfkEk.allCases.flatMap { e in [0.0, 0.37, 1].flatMap { z in [0, 5].map { p in
        ["affix": e.rawValue, "affixRoll": z, "plus": p, "deger": SKLfk.ekDegeri(ek: e, ekZar: z, arti: p)] as [String: Any]
    } } },
    "arti": (0..<12).map { ["plus": $0, "sansBps": SKLfk.artiSansiBps($0), "bedel": SKLfk.artiBedeliGold($0)] as [String: Any] },
    "reforgeBedeli": SKLfkNadirlik.allCases.map {
        ["rarity": $0.rawValue, "gold": SKLfk.yenidenDovmeBedeliGold($0)] as [String: Any]
    },
    "reforge": [(0, 0), (2_499, 9_999), (2_500, 5_000), (9_999, 1_234)].map { a, r in
        let x = SKLfk.ekYenidenDov(ekBps: a, zarBps: r)
        return ["affixBps": a, "rollBps": r, "affix": x.ek.rawValue, "affixRoll": x.ekZar] as [String: Any]
    },
    "donanim": lfkDonanimlari.map { lfkEtki(SKLfk.donanimEtkileri($0)) },
    "dusus": [0.0, 30].flatMap { c in (0..<12).map { i in
        lfkDusus(SKLfk.dususAt(tohum: "s", kosuId: "r1", indeks: i, kombo: c, bonusYuzde: 0))
    } } + [
        lfkDusus(SKLfk.dususAt(tohum: "s", kosuId: "r2", indeks: 0, kombo: 5, bonusYuzde: 20, zorla: .item)),
        lfkDusus(SKLfk.dususAt(tohum: "s", kosuId: "r2", indeks: 1, kombo: 0, bonusYuzde: 0, zorla: .relic)),
    ],
    "odakDusmeKombosu": [0, 1, 7].map { SKLfk.odakDusmeKombosu($0) },
    "not": [0.0, 0.49, 0.5, 0.69, 0.7, 0.849, 0.85, 1].map {
        ["kalite": $0, "not": SKLfk.not(kalite: $0).rawValue] as [String: Any]
    },
    "laserKalitesi": [
        SKLfk.laserKalitesi(enIyiKombo: 5, isabet: 10, iska: 10, yanlis: 5, ortTepkiOrani: 0.8),
        SKLfk.laserKalitesi(enIyiKombo: 40, isabet: 50, iska: 0, yanlis: 0, ortTepkiOrani: 0.1),
        SKLfk.laserKalitesi(enIyiKombo: 0, isabet: 0, iska: 0, yanlis: 0, ortTepkiOrani: 0.5),
    ],
    "lsaKalitesi": [
        SKLfk.lsaKalitesi(enIyiKombo: 6, kazanc: 8, islem: 10, pnlYuzde: 2),
        SKLfk.lsaKalitesi(enIyiKombo: 2, kazanc: 1, islem: 3, pnlYuzde: -1),
        SKLfk.lsaKalitesi(enIyiKombo: 0, kazanc: 0, islem: 0, pnlYuzde: 0.7),
    ],
    "kosuGold": lfkNotlari.flatMap { g in [0.0, 12.5].map { p in
        ["not": g.rawValue, "goldYuzde": p, "gold": SKLfk.kosuGold(not: g, goldYuzde: p)] as [String: Any]
    } },
    "lsaKapanisi": [
        SKLfk.lsaKapanisi(kombo: 2, pnlNet: 5, oncekiBakiye: 1_000, kayipKorumaYuzde: 0, kilitli: false, puanYuzde: 0),
        SKLfk.lsaKapanisi(kombo: 2, pnlNet: 5, oncekiBakiye: 1_000, kayipKorumaYuzde: 0, kilitli: true, puanYuzde: 7),
        SKLfk.lsaKapanisi(kombo: 4, pnlNet: -5, oncekiBakiye: 1_000, kayipKorumaYuzde: 1, kilitli: false, puanYuzde: 0),
        SKLfk.lsaKapanisi(kombo: 4, pnlNet: -20, oncekiBakiye: 1_000, kayipKorumaYuzde: 1, kilitli: false, puanYuzde: 0),
        SKLfk.lsaKapanisi(kombo: 3, pnlNet: 0, oncekiBakiye: 0, kayipKorumaYuzde: 0, kilitli: false, puanYuzde: 0),
    ].map { ["win": $0.kazanc, "broke": $0.kirildi, "comboAfter": $0.komboSonra, "points": $0.puan] as [String: Any] },
    "lsaBitisPuani": [(-3.0, 0.0), (1.5, 0), (0.123, 8)].map { SKLfk.lsaBitisPuani(pnlYuzde: $0.0, puanYuzde: $0.1) },
] as [String: Any]

// ── (M4 · I5-0) BTC FALL — `SKBtcFallKurali` (sunucu `btc-fall.rules.ts`) ──
let btcTohumlari = ["s", "game-42"]
cikti["btcfall"] = [
    "kademeler": SKBtcFallKurali.kademeler.map { ["tier": $0.kademe, "art": $0.art] as [String: Any] },
    "sabitler": [
        "maxTier": SKBtcFallKurali.tepeKademe, "dropWeights": SKBtcFallKurali.dusmeAgirliklari,
        "openingCount": SKBtcFallKurali.acilisSayisi, "openingWeights": SKBtcFallKurali.acilisAgirliklari,
        "openingStepMs": SKBtcFallKurali.acilisAdimMs, "dropIntervalMs": SKBtcFallKurali.dusmeAraligiMs,
        "dangerGraceMs": SKBtcFallKurali.tehlikeBeklemeMs, "dangerMs": SKBtcFallKurali.tehlikeMs,
        "powerCooldownMs": SKBtcFallKurali.gucBeklemeMs, "powers": SKBtcFallGucu.allCases.map { $0.rawValue },
    ] as [String: Any],
    "kademePuani": (-1...11).map { ["tier": $0, "puan": SKBtcFallKurali.kademePuani($0)] as [String: Any] },
    "birlesmePuani": (0...10).map { ["tier": $0, "puan": SKBtcFallKurali.birlesmePuani($0)] as [String: Any] },
    "gucPuani": SKBtcFallGucu.allCases.flatMap { p in [1, 5, 8, 9].flatMap { t in [0.0, 1, 3].map { n in
        ["guc": p.rawValue, "tier": t, "adet": n, "puan": SKBtcFallKurali.gucPuani(p, kademe: t, adet: n)] as [String: Any]
    } } },
    "dusme": btcTohumlari.flatMap { s in (0..<30).map { SKBtcFallKurali.dusmeKademesi(tohum: s, indeks: $0) } },
    "acilis": btcTohumlari.flatMap { s in (0..<12).map { SKBtcFallKurali.acilisKademesi(tohum: s, indeks: $0) } },
] as [String: Any]

// ── (M4 · I5-0) KURAL VEKTÖRLERİ — sunucunun JSON'u, Swift yorumuyla ───────
cikti["vektorler"] = vektorBolumu(skVektorKaydi)

print(j(cikti))
