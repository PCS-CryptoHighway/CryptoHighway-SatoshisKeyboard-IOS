// gold_bakiye_bicimi_guard G7 harness — TrueScale'in dilli çıktısı (K6 · I-K6-8).
// Girdi yok; her satır `ad<TAB>EN<TAB>TR<TAB>dilsiz` basar. Dilsiz sütun
// deprecated imzanın çıktısıdır: EN ile BAYT BAYT aynı olmalı (eski çıktı korunur).
import Foundation

@available(*, deprecated)
func satirlar() -> [(String, String, String, String)] {
    var r: [(String, String, String, String)] = []
    func ekle(_ ad: String, _ f: (SKParaDili) -> String, _ eski: String) {
        r.append((ad, f(.en), f(.tr), eski))
    }
    ekle("exact 1234567", { TrueScale.exact(1234567, dil: $0) }, TrueScale.exact(1234567))
    ekle("exact -5200", { TrueScale.exact(-5200, dil: $0) }, TrueScale.exact(-5200))
    ekle("exact 999", { TrueScale.exact(999, dil: $0) }, TrueScale.exact(999))
    ekle("exact 0", { TrueScale.exact(0, dil: $0) }, TrueScale.exact(0))
    ekle("money 12340.509", { TrueScale.exactMoney(12340.509, dil: $0) }, TrueScale.exactMoney(12340.509))
    ekle("money -0.005", { TrueScale.exactMoney(-0.005, dil: $0) }, TrueScale.exactMoney(-0.005))
    ekle("money inf", { TrueScale.exactMoney(Double.infinity, dil: $0) }, TrueScale.exactMoney(Double.infinity))
    ekle("money dec", { TrueScale.exactMoney(Decimal(string: "4067990958340273.457")!, dil: $0) },
         TrueScale.exactMoney(Decimal(string: "4067990958340273.457")!))
    ekle("money str", { TrueScale.exactMoney("12.340000000000002", dil: $0) }, TrueScale.exactMoney("12.340000000000002"))
    ekle("money nil", { TrueScale.exactMoney(nil as String?, dil: $0) }, TrueScale.exactMoney(nil as String?))
    ekle("amount 1240.5", { TrueScale.exactAmount(1240.5, dil: $0) }, TrueScale.exactAmount(1240.5))
    ekle("amount 1240.509", { TrueScale.exactAmount(1240.509, dil: $0) }, TrueScale.exactAmount(1240.509))
    ekle("amount str 5200", { TrueScale.exactAmount("5200", dil: $0) }, TrueScale.exactAmount("5200"))
    ekle("amount str abc", { TrueScale.exactAmount("abc", dil: $0) }, TrueScale.exactAmount("abc"))
    return r
}

for (ad, en, tr, eski) in satirlar() { print([ad, en, tr, eski].joined(separator: "\t")) }
