//
//  pnl-renk/main.swift — `sk_pnl_renk_guard.py` harness'ı (TF 2009 K3).
//  `SKSanalDolar.swift` + `SymbolFormatting.swift` + `BuyukHarf.swift` ile
//  derlenir; uygulamaya GİRMEZ. Çıktı (stdout, JSON): sabit vektörler +
//  rastgele taramada metin işareti ↔ yön uyuşmazlık sayısı.
//
import Foundation

var cikti: [String: Any] = [:]
cikti["sabit"] = [
    "yon(-0.004)": SKSanalDolar.yon(-0.004),
    "yon(-0.005)": SKSanalDolar.yon(-0.005),
    "yon(0.004)": SKSanalDolar.yon(0.004),
    "yon(0.006)": SKSanalDolar.yon(0.006),
    "yon(-0.0)": SKSanalDolar.yon(-0.0),
    "isaretli(-0.004,tr)": SKSanalDolar.isaretli(-0.004, dil: .tr),
    "yuzde(-0.001)": SKSanalDolar.yuzde(-0.001),
    "yuzde(0)": SKSanalDolar.yuzde(0),
    "yuzde(-0.12)": SKSanalDolar.yuzde(-0.12),
    "yuzde(0.12)": SKSanalDolar.yuzde(0.12),
    "yuzdeYonu(-0.004)": SKSanalDolar.yuzdeYonu(-0.004),
    "yuzdeYonu(-0.006)": SKSanalDolar.yuzdeYonu(-0.006),
] as [String: Any]

// Tarama: metnin işareti ile yönün aynı şeyi söylediği her değerde ölçülür.
var g = SystemRandomNumberGenerator()
var paraUyusmaz = 0, yuzdeUyusmaz = 0, sayi = 0
var ornek: [String] = []
for i in 0..<40_000 {
    let olcek = [0.01, 0.1, 1, 100, 10_000][i % 5]
    let v = Double.random(in: -olcek...olcek, using: &g)
    sayi += 1
    let m = SKSanalDolar.isaretli(v, dil: .en)
    let y = SKSanalDolar.yon(v)
    let sifirMetin = !m.contains(where: { "123456789".contains($0) })
    let paraBeklenen = sifirMetin ? 0 : (m.hasPrefix("-") ? -1 : 1)
    if paraBeklenen != y { paraUyusmaz += 1; if ornek.count < 5 { ornek.append("para \(v) → \(m) yon \(y)") } }
    let p = SKSanalDolar.yuzde(v)
    let py = SKSanalDolar.yuzdeYonu(v)
    let yuzdeBeklenen = p.hasPrefix("-") ? -1 : (p.hasPrefix("+") ? 1 : 0)
    let yuzdeSifir = !p.contains(where: { "123456789".contains($0) })
    if yuzdeBeklenen != py || (yuzdeSifir && yuzdeBeklenen != 0) {
        yuzdeUyusmaz += 1; if ornek.count < 5 { ornek.append("yuzde \(v) → \(p) yon \(py)") }
    }
}
cikti["tarama"] = ["sayi": sayi, "paraUyusmaz": paraUyusmaz, "yuzdeUyusmaz": yuzdeUyusmaz, "ornek": ornek] as [String: Any]
let d = try! JSONSerialization.data(withJSONObject: cikti, options: [.sortedKeys])
print(String(data: d, encoding: .utf8)!)
