//
//  sayi/main.swift — `sk_sayi_vektor_guard.py` harness'ı (K6 · I-K6-1).
//  `SKSayi.swift` + `SKSanalDolar.swift` + `SKKlavyeMerdiveni.swift` +
//  `SKStrikeBicim.swift` + `SymbolFormatting.swift` + `BuyukHarf.swift` ile
//  derlenir; uygulamaya GİRMEZ. Girdi: argv[1] = nöbetin hazırladığı JSON
//  (vektör tablosu; her `n` IEEE-754 bit deseni, 16 hex — `JSONSerialization`
//  sayıyı kesin okumaz: 0.049999999999999996 → 0.05 ölçüldü). Çıktı (stdout,
//  JSON): her bölüm satırı için {en, tr} + sarmalayıcılar + ek + süpürme.
//
import Foundation

let veri = try! JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
func satirlar(_ k: String) -> [[String: Any]] { veri[k] as? [[String: Any]] ?? [] }
func bit(_ v: Any?) -> Double { (v as? String).flatMap { UInt64($0, radix: 16) }.map(Double.init(bitPattern:)) ?? .nan }
func d(_ r: [String: Any], _ k: String) -> Double { bit(r[k]) }
func i(_ r: [String: Any], _ k: String) -> Int { (r[k] as? NSNumber)?.intValue ?? -1 }
func ikiDil(_ f: (SKParaDili) -> String) -> [String: String] { ["en": f(.en), "tr": f(.tr)] }

var cikti: [String: Any] = [:]
// N1 — sayı · fiyat · yüzde · dize · eksen
cikti["sayi"] = satirlar("sayi").map { r in ikiDil { SKSayi.sayi(d(r, "n"), hane: i(r, "min")...i(r, "max"), dil: $0) } }
cikti["fiyat"] = satirlar("fiyat").map { r in ikiDil { SKSayi.fiyatSayisi(d(r, "n"), dil: $0) } }
cikti["yuzde"] = satirlar("yuzde").map { r in ikiDil { SKSayi.yuzde(d(r, "n"), dil: $0) } }
cikti["dize"] = satirlar("dize").map { r in ikiDil { SKSayi.dize(r["s"] as! String, dil: $0) } }
cikti["eksen"] = satirlar("eksen").map { r in ikiDil { SKSayi.eksen(d(r, "n"), dil: $0, hane: i(r, "hane")) } }
// N2 — kaldıraç · çarpan
cikti["kaldirac"] = satirlar("kaldirac").map { r in ikiDil { SKSayi.kaldirac(d(r, "n"), dil: $0, hane: i(r, "hane")) } }
cikti["carpan"] = satirlar("carpan").map { r in ikiDil { SKSayi.carpan(d(r, "n"), dil: $0, hane: i(r, "min")...i(r, "max")) } }
// Sarmalayıcılar (eski adlar `SKSayi`ye devreder; aynı girdi → aynı çıktı)
cikti["sar"] = [
    "SKSanalDolar.fiyat": satirlar("fiyat").map { r in ikiDil { SKSanalDolar.fiyat(d(r, "n"), dil: $0) } },
    "SKSanalDolar.yuzde": satirlar("yuzde").map { r in ikiDil { SKSanalDolar.yuzde(d(r, "n"), dil: $0) } },
    "SKStrikeBicim.yuzde": satirlar("yuzde").map { r in ikiDil { SKStrikeBicim.yuzde(d(r, "n"), dil: $0) } },
    "SKKlavyeMerdiveni.kaldiracYazisi": satirlar("kaldirac").filter { i($0, "hane") == 1 }
        .map { r in ikiDil { SKKlavyeMerdiveni.kaldiracYazisi(d(r, "n"), dil: $0) } },
    "SKStrikeBicim.kaldirac": satirlar("kaldirac").filter { i($0, "hane") == 1 }
        .map { r in ikiDil { SKStrikeBicim.kaldirac(d(r, "n"), dil: $0) } },
]
// Tabloda olmayan kural satırları (nöbetin EK iddiaları)
cikti["ek"] = [
    "fiyat(-5,tr)": SKSayi.fiyat(-5, dil: .tr),
    "fiyat(-0.000000001,en)": SKSayi.fiyat(-0.000000001, dil: .en),
    "fiyat(nan,en)": SKSayi.fiyat(.nan, dil: .en),
    "yuzdeGovde(2.345,tr)": SKSayi.yuzdeGovde(2.345, dil: .tr),
    "yuzde(-0.004,tr)": SKSayi.yuzde(-0.004, dil: .tr),
    "yuzde(6.3,0...2,tr)": SKSayi.yuzde(6.3, dil: .tr, hane: 0...2),
    "bps(10,en)": SKSayi.bps(10, dil: .en),
    "bps(10,tr)": SKSayi.bps(10, dil: .tr),
    "bps(100,tr)": SKSayi.bps(100, dil: .tr),
    "bps(150,0...1,en)": SKSayi.bps(150, dil: .en, hane: 0...1),
    "sayi(0.3,0...8,gruplamasiz,tr)": SKSayi.sayi(0.1 + 0.2, hane: 0...8, dil: .tr, gruplama: false),
    "sayi(12345.5,0...2,gruplamasiz,en)": SKSayi.sayi(12345.5, hane: 0...2, dil: .en, gruplama: false),
    "sayi(0.999,2,en)": SKSayi.sayi(0.999, hane: 2, dil: .en),
    "sayi(9.995,2,en)": SKSayi.sayi(9.995, hane: 2, dil: .en),
    "sayi(1e19,0,en)": SKSayi.sayi(1e19, hane: 0, dil: .en),
    "sayi(0.5,0,en)": SKSayi.sayi(0.5, hane: 0, dil: .en),
    "sayi(inf,2,tr)": SKSayi.sayi(.infinity, hane: 2, dil: .tr),
    "kaldirac(nan,tr)": SKSayi.kaldirac(.nan, dil: .tr),
    "dize(007.50,tr)": SKSayi.dize("007.50", dil: .tr),
    "dize(1.2.3,tr)": SKSayi.dize("1.2.3", dil: .tr),
    "yuzdeYonu(-0.004)": String(SKSayi.yuzdeYonu(-0.004)),
    "yuzdeYonu(-0.005)": String(SKSayi.yuzdeYonu(-0.005)),
]
// S — süpürme: "supurme" = [[n bit, min, max], …] → EN `sayi` (nöbet Python `Decimal(float)` kesin değeriyle kıyaslar)
if let s = veri["supurme"] as? [[Any]] {
    cikti["supurme"] = s.map { SKSayi.sayi(bit($0[0]), hane: ($0[1] as! NSNumber).intValue...($0[2] as! NSNumber).intValue, dil: .en) }
}
let veriCikti = try! JSONSerialization.data(withJSONObject: cikti, options: [.sortedKeys])
print(String(data: veriCikti, encoding: .utf8)!)
