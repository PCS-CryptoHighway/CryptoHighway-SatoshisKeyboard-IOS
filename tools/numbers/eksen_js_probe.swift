//
//  eksen_js_probe.swift — `eksen_js_guard.py` (N6 · K6 · I-K6-3) harness'ı.
//  TradingChart.swift'in `EKSEN-JS-SAF` bloğu (nöbet keser, `eksen_js_saf.swift`
//  adıyla) + `SKSayi.swift` + `SKSanalDolar.swift` + `SymbolFormatting.swift` +
//  `BuyukHarf.swift` ile derlenir; uygulamaya GİRMEZ.
//  Girdi argv[1] (JSON): {"fiyat": [bit16hex], "supurme": [[bit16hex, hane]]} —
//  `JSONSerialization` sayıyı kesin okumaz, değerler IEEE-754 bit deseniyle gelir.
//  Çıktı (stdout, JSON): Swift'in ÜRETTİĞİ biçimleyici metinleri (dil × hane
//  0…8), yerel, adım, fiyat satırlarının hanesi ve süpürmede `SKSayi.eksen`.
//
import Foundation

let veri = try! JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
func bit(_ v: Any?) -> Double { (v as? String).flatMap { UInt64($0, radix: 16) }.map(Double.init(bitPattern:)) ?? .nan }
let diller: [(String, SKParaDili)] = [("en", .en), ("tr", .tr)]

var cikti: [String: Any] = [:]
cikti["govde"] = SKEksenJS.govde
cikti["bicim"] = Dictionary(uniqueKeysWithValues: diller.map { ad, dil in (ad, (0...8).map { SKEksenJS.bicimleyici(hane: $0, dil: dil) }) })
// X102: gizleme kuralı — boşken bayt aynı; doluyken JS'te sınanır (nöbet `jsc`).
cikti["gizleBos"] = SKEksenJS.bicimleyici(hane: 2, dil: .en, gizle: .bos) == SKEksenJS.bicimleyici(hane: 2, dil: .en)
cikti["gizle"] = SKEksenJS.bicimleyici(hane: 2, dil: .en, gizle: SKEksenJS.gizle(merkezler: [76338.23, 75358.35, 74800], c: 75358.35, p2: 75600))
cikti["gizleOran"] = SKEksenJS.gizle(merkezler: [1], c: 100, p2: 101.23456).oran
cikti["yerel"] = Dictionary(uniqueKeysWithValues: diller.map { ($0.0, SKEksenJS.yerel($0.1)) })
cikti["adim"] = (0...8).map { SKEksenJS.enKucukAdim(hane: $0) }
cikti["haneBos"] = SKEksenJS.hane(sonKapanis: nil)
cikti["haneNan"] = SKEksenJS.hane(sonKapanis: .nan)
cikti["fiyatHane"] = ((veri["fiyat"] as? [String]) ?? []).map { SKEksenJS.hane(sonKapanis: bit($0)) }
cikti["swift"] = ((veri["supurme"] as? [[Any]]) ?? []).map { r -> [String] in
    let n = bit(r[0]), h = (r[1] as? NSNumber)?.intValue ?? -1
    return [SKSayi.eksen(n, dil: .en, hane: h), SKSayi.eksen(n, dil: .tr, hane: h)]
}
let d = try! JSONSerialization.data(withJSONObject: cikti, options: [.sortedKeys])
print(String(data: d, encoding: .utf8)!)
