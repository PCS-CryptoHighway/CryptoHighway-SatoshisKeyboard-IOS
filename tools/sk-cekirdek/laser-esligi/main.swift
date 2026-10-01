//
//  laser-esligi/main.swift — LASER motoru ↔ sunucu replay EŞLİK SINAVI (M4 · I5-a)
//
//  Swift motoru (`SK/Lfk/SKLaserMotoru.swift`) tohumlu SENTETİK oyuncularla
//  koşar ve her koşunun defterini + kendi önizlemesini JSON basar.
//  `esle.mjs` aynı defteri sunucunun `replayLaser`ına verir ve alan alan
//  karşılaştırır. Oyuncular KÖTÜ niyetli değil ama SINIRDA oynar: sönme
//  anının tam üstüne basar, aynı ms'ye iki basış düşürür, kademe sınırlarında
//  (15 s · 30 s) basar, gücü rastgele anda ateşler, Lock-on'u dener.
//  Kare hızı da rastgeledir (1–34 ms adım, ara sıra takılma 120 ms).
//
//  Bu dosya oyuna girmez (araç). Sentetik oyuncu yalnız SINAV girdisidir;
//  ekrana, sunucuya, sıralamaya hiçbir şey yazmaz.
//
import Foundation

struct Rng {
    var s: UInt64
    mutating func next() -> UInt64 {
        s &+= 0x9E37_79B9_7F4A_7C15
        var z = s
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
    mutating func u() -> Double { Double(next() >> 11) / Double(1 << 53) }
    mutating func int(_ n: Int) -> Int { Int(u() * Double(n)) }
}

struct EsyaJ: Encodable { let id, baseId, rarity: String; let plus: Int; let roll: Double; let affix: String; let affixRoll: Double }
struct DususJ: Encodable {
    let kind: String; let chance: Double; let gold: Int?
    let baseId: String?; let rarity: String?; let roll: Double?; let affix: String?; let affixRoll: Double?
}
struct OnizlemeJ: Encodable {
    let points, hits, misses, wrong, maxCombo, spawned: Int
    let avgReactionRatio, quality: Double
    let grade: String
    let runGold, pouchGold, gold: Double
    let drops: [DususJ]
}
struct KosuJ: Encodable {
    let seed, runId: String
    let forceFirstItem: Bool
    let loadout: [EsyaJ]
    let ledger: SKLaserDefter
    let local: OnizlemeJ
    let ornek: [String: Int]
}

func dususJ(_ d: SKLfkDusus) -> DususJ {
    switch d {
    case .yok(let s): return DususJ(kind: "none", chance: s, gold: nil, baseId: nil, rarity: nil, roll: nil, affix: nil, affixRoll: nil)
    case .gold(let g, let s): return DususJ(kind: "gold", chance: s, gold: g, baseId: nil, rarity: nil, roll: nil, affix: nil, affixRoll: nil)
    case .esya(let s, let t, let n, let z, let e, let ez):
        return DususJ(kind: "item", chance: s, gold: nil, baseId: t.rawValue, rarity: n.rawValue, roll: z, affix: e.rawValue, affixRoll: ez)
    }
}

let N = Int(CommandLine.arguments.dropFirst().first ?? "") ?? 240
let kosu = SKLaserSabitleri.kosuMs
var cikti: [KosuJ] = []

for k in 0..<N {
    var r = Rng(s: UInt64(k) &* 7919 &+ 17)
    let seed = "esl-\(k)-\(r.next() % 100_000)"
    let runId = "run-\(k)"
    // Donanım: dörtte biri boş; öbürleri 1–3 rastgele eşya (beş tabanın hepsi döner).
    var donanim: [SKLaserDonanim] = []
    if k % 4 != 0 {
        for j in 0..<(1 + r.int(3)) {
            let taban = SKLfkTaban.allCases[(k + j * 2 + r.int(2)) % SKLfkTaban.allCases.count]
            let e = SKLfkEsya(taban: taban, nadirlik: SKLfkNadirlik.allCases[r.int(4)], arti: r.int(11),
                              zar: r.u(), ek: SKLfkEk.allCases[r.int(4)], ekZar: r.u())
            donanim.append(SKLaserDonanim(id: "it-\(k)-\(j)", esya: e))
        }
    }
    let zorla = k % 3 == 0
    let m = SKLaserMotoru(hedefTohumu: SKHash.tohum("\(seed):\(runId)"), tohum: seed, kosuId: runId,
                          donanim: donanim, ilkEsyaZorla: zorla)
    // Oyuncu: tepki ortalaması 180–1100 ms, yanlış tuş olasılığı, sınır avcılığı.
    let tepkiTabani = k % 2 == 0 ? 160 + r.u() * 340 : 300 + r.u() * 900
    let yanlisOrani = r.u() * 0.003
    let sinirAvcisi = r.u() < 0.5
    var planli: [Int: Double] = [:]
    var gucAnlari: [(String, Double)] = donanim.map { ($0.id, r.u() * kosu * 0.9) }
    if k % 7 == 0, let d = donanim.first { gucAnlari.append((d.id, r.u() * kosu)) }  // ikinci ateş denemesi
    var ornek: [String: Int] = ["sinirBasisi": 0, "ayniMs": 0, "takilma": 0, "gecTeslim": 0]
    var t: Double = 0
    while t < kosu {
        let takilma = r.u() < 0.01
        if takilma { ornek["takilma"]! += 1 }
        t += takilma ? 120 : 1 + r.u() * 33
        if r.u() < 0.02 { t = (t / 1000).rounded(.down) * 1000 + 0 } // tam saniye anları
        if t >= kosu { break }
        m.ilerle(t)
        for (id, a) in gucAnlari where a <= t { m.gucAtes(id, t) }
        gucAnlari.removeAll { $0.1 <= t }
        for h in m.hedefler {
            if planli[h.indeks] == nil {
                let p = sinirAvcisi && r.u() < 0.03 ? h.omur : tepkiTabani * (0.6 + r.u() * 0.8)
                planli[h.indeks] = h.dogum + p
            }
        }
        // Sönme anının TAM üstüne basış (sunucu önce söndürür → yanlış tuş olmalı).
        if sinirAvcisi, let h = m.hedefler.first, r.u() < 0.002 {
            ornek["sinirBasisi"]! += 1
            m.bas(h.kod, h.sonme)
            if r.u() < 0.5 { ornek["ayniMs"]! += 1; m.bas(SKLfk.hedefKodlari[r.int(26)], h.sonme) }
            continue
        }
        for h in m.hedefler where (planli[h.indeks] ?? .infinity) <= t {
            // Geç teslim: dokunuşun damgası motorun işlediği andan ÖNCE olabilir.
            if r.u() < 0.05 { ornek["gecTeslim"]! += 1; m.bas(h.kod, max(0, t - r.u() * 150)) } else { m.bas(h.kod, t) }
        }
        if r.u() < yanlisOrani {
            let lit = Set(m.hedefler.map(\.kod))
            if let kod = SKLfk.hedefKodlari.filter({ !lit.contains($0) }).randomElement(using: &r) { m.bas(kod, t) }
        }
    }
    m.bitir()
    let o = m.onizleme
    cikti.append(KosuJ(
        seed: seed, runId: runId, forceFirstItem: zorla,
        loadout: donanim.map { EsyaJ(id: $0.id, baseId: $0.esya.taban.rawValue, rarity: $0.esya.nadirlik.rawValue,
                                     plus: $0.esya.arti, roll: $0.esya.zar, affix: $0.esya.ek.rawValue,
                                     affixRoll: $0.esya.ekZar) },
        ledger: m.defter,
        local: OnizlemeJ(points: o.puan, hits: o.isabet, misses: o.sonen, wrong: o.yanlis, maxCombo: o.enIyiKombo,
                         spawned: o.dogan, avgReactionRatio: o.ortTepkiOrani, quality: o.kalite, grade: o.not.rawValue,
                         runGold: o.kosuGold, pouchGold: o.keseGold, gold: o.gold, drops: o.dususler.map(dususJ)),
        ornek: ornek))
}

extension Rng: RandomNumberGenerator {}

let enc = JSONEncoder()
enc.outputFormatting = [.sortedKeys]
FileHandle.standardOutput.write(try enc.encode(cikti))
