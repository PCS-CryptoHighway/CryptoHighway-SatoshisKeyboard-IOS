//
//  pnl-renk/main.swift — `sk_pnl_renk_guard.py` harness'ı (TF 2009 K3).
//  `SKSanalDolar.swift` + `SKSayi.swift` + `SymbolFormatting.swift` + `BuyukHarf.swift` ile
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
    "yuzde(-0.001)": SKSanalDolar.yuzde(-0.001, dil: .en),
    "yuzde(-0.001,tr)": SKSanalDolar.yuzde(-0.001, dil: .tr),
    "yuzde(0)": SKSanalDolar.yuzde(0, dil: .en),
    "yuzde(-0.12)": SKSanalDolar.yuzde(-0.12, dil: .en),
    "yuzde(-0.12,tr)": SKSanalDolar.yuzde(-0.12, dil: .tr),
    "yuzde(0.12)": SKSanalDolar.yuzde(0.12, dil: .en),
    "yuzde(0.12,tr)": SKSanalDolar.yuzde(0.12, dil: .tr),
    "yuzdeYonu(-0.004)": SKSanalDolar.yuzdeYonu(-0.004),
    "yuzdeYonu(-0.006)": SKSanalDolar.yuzdeYonu(-0.006),
    // R4 · PnL çifti (dil-rol, TF 2009 K3 kalıntısı)
    "pnl(-0.004,tr)": SKSanalDolar.pnl(-0.004, dil: .tr),
    "pnl(0.004,en)": SKSanalDolar.pnl(0.004, dil: .en),
    "pnl(0.75,en)": SKSanalDolar.pnl(0.75, dil: .en),
    "pnl(-0.75,tr)": SKSanalDolar.pnl(-0.75, dil: .tr),
    "yuzde(pnlYuzdesi(-0.12,-0.004))": SKSanalDolar.yuzde(SKSanalDolar.pnlYuzdesi(-0.12, tutar: -0.004), dil: .en),
    "yuzde(pnlYuzdesi(-0.12,-0.004),tr)": SKSanalDolar.yuzde(SKSanalDolar.pnlYuzdesi(-0.12, tutar: -0.004), dil: .tr),
    "yuzde(pnlYuzdesi(-0.12,-0.01))": SKSanalDolar.yuzde(SKSanalDolar.pnlYuzdesi(-0.12, tutar: -0.01), dil: .en),
] as [String: Any]

// Tarama: metnin işareti ile yönün aynı şeyi söylediği her değerde ölçülür.
var g = SystemRandomNumberGenerator()
var paraUyusmaz = 0, yuzdeUyusmaz = 0, ciftUyusmaz = 0, sayi = 0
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
    // R4: PnL tutarı sıfırda işaretsiz, işaret = yon; yanındaki yüzde KENDİ değeri (KARAR 160 c · X262):
    // tutar sıfıra yuvarlansa da yüzde yüzdenin kendi biçimi (`yuzde(v*37)`).
    let pm = SKSanalDolar.pnl(v, dil: .tr)
    let pmBeklenen = pm.hasPrefix("-") ? -1 : (pm.hasPrefix("+") ? 1 : 0)
    let cy = SKSanalDolar.yuzde(SKSanalDolar.pnlYuzdesi(v * 37, tutar: v), dil: .tr)
    if pmBeklenen != y || cy != SKSanalDolar.yuzde(v * 37, dil: .tr) {
        ciftUyusmaz += 1; if ornek.count < 5 { ornek.append("cift \(v) → \(pm) \(cy) yon \(y)") }
    }
    let p = SKSanalDolar.yuzde(v, dil: i % 2 == 0 ? .en : .tr)
    let py = SKSanalDolar.yuzdeYonu(v)
    let yuzdeBeklenen = p.hasPrefix("-") ? -1 : (p.hasPrefix("+") ? 1 : 0)
    let yuzdeSifir = !p.contains(where: { "123456789".contains($0) })
    if yuzdeBeklenen != py || (yuzdeSifir && yuzdeBeklenen != 0) {
        yuzdeUyusmaz += 1; if ornek.count < 5 { ornek.append("yuzde \(v) → \(p) yon \(py)") }
    }
}
cikti["tarama"] = ["sayi": sayi, "paraUyusmaz": paraUyusmaz, "yuzdeUyusmaz": yuzdeUyusmaz, "ciftUyusmaz": ciftUyusmaz, "ornek": ornek] as [String: Any]
let d = try! JSONSerialization.data(withJSONObject: cikti, options: [.sortedKeys])
print(String(data: d, encoding: .utf8)!)
