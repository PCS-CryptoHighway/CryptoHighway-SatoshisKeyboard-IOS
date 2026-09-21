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
                    "fmt": SKKlavyeMerdiveni.kaldiracYazisi(lev)] as [String: Any]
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
    ],
]

print(j(cikti))
