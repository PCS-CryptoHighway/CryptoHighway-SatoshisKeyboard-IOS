import Foundation
// sk_yuzde_tek probe — varsayılan: tek biçimleyici (fikstürü üretir). ONCE: 1db707b2 kopyalarının gövdesi AYNEN (tarihçe:
// sk-yuzde-isaret'te yalnız TR negatif 10 satır `%-1,20` → `-%1,20` ayrışır, bilerek). Satır: kopya|dil|girdi|metin
let girdiler: [Double] = [0, 0.2, 0.059, 1.6, 12.345, 98.9252, -1.2, -0.004, 0.005, 2.5, 41, 1234.5, 0.00009, .nan, .infinity]
func satir(_ k: String, _ d: SKParaDili, _ p: Double, _ m: String) { print("\(k)|\(d == .tr ? "tr" : "en")|\(p)|\(m)") }
@main enum A { static func main() {
  for d in [SKParaDili.en, .tr] { for p in girdiler {
    #if ONCE
    func ozgun(_ g: String) -> String { d == .tr ? "%" + g : g + "%" }
    satir("p08karne.h2", d, p, ozgun(SKSayi.sayi(p, hane: 2, dil: d)))
    satir("kb", d, p, ozgun(SKSayi.sayi(p, hane: 2, dil: d)))
    satir("p07.h3", d, p, ozgun(SKSayi.sayi(p, hane: 3, dil: d)))
    satir("cumle.h1", d, p, ozgun(SKSayi.sayi(p, hane: 1, dil: d)))
    satir("p03.h2", d, p, { guard p.isFinite else { return "—" }; return ozgun(SKSayi.sayi(p.magnitude, hane: 2, dil: d)) }())
    satir("p05.h0", d, p, ozgun(SKSayi.yuzdeGovde(p, dil: d, hane: 0)))
    satir("sinyal", d, p, ozgun(SKSayi.sayi(p, hane: 0...1, dil: d)))
    satir("tpsl", d, p, ozgun(SKSayi.sayi(p, hane: p < 0.01 ? 4 : 2, dil: d)))
    satir("defter", d, p, ozgun(SKSayi.sayi(p, hane: 0, dil: d)))
    #else
    satir("p08karne.h2", d, p, SKSayi.yuzdeIsaretsiz(p, dil: d, hane: 2))
    satir("kb", d, p, SKSayi.yuzdeIsaretsiz(p, dil: d))
    satir("p07.h3", d, p, SKSayi.yuzdeIsaretsiz(p, dil: d, hane: 3))
    satir("cumle.h1", d, p, SKSayi.yuzdeIsaretsiz(p, dil: d, hane: 1))
    satir("p03.h2", d, p, { guard p.isFinite else { return "—" }; return SKSayi.yuzdeIsaretsiz(p.magnitude, dil: d, hane: 2) }())
    satir("p05.h0", d, p, SKSayi.yuzdeIsaretsiz(p, dil: d, hane: 0))
    satir("sinyal", d, p, SKSayi.yuzdeIsaretsiz(p, dil: d, hane: 0...1))
    satir("tpsl", d, p, SKSayi.yuzdeIsaretsiz(p, dil: d, hane: p < 0.01 ? 4 : 2))
    satir("defter", d, p, SKSayi.yuzdeYeri(SKSayi.sayi(p, hane: 0, dil: d), dil: d))
    #endif
  } }
} }
