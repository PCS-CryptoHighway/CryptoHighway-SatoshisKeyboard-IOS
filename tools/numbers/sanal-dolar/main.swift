//
//  sanal-dolar/main.swift — `sanal_dolar_vektor_guard.py` harness'ı.
//  `SKSanalDolar.swift` + `SymbolFormatting.swift` ile derlenir; uygulamaya
//  GİRMEZ. Girdi: argv[1] = vektör JSON yolu. Çıktı (stdout, JSON):
//  {"metin":[{p1x,en,tr,isaretliEn,isaretliTr}], "isaretli":[{p1x,en,tr}],
//   "pnl":[{p1x,en,tr}], "kisa":[{p1x,en,tr}], "ek":{…}}  (v2 · #506: isaretli + pnl tabloları)
//
import Foundation

func dolar(_ v: Any) -> Double {
    if let s = v as? String, s == "NaN" { return .nan }
    return ((v as? NSNumber)?.doubleValue ?? .nan) / 100
}

let veri = try! JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
var cikti: [String: Any] = [:]
cikti["metin"] = (veri["metin"] as! [[String: Any]]).map { r -> [String: Any] in
    let d = dolar(r["p1x"]!)
    return ["p1x": r["p1x"]!, "en": SKSanalDolar.metin(d, dil: .en), "tr": SKSanalDolar.metin(d, dil: .tr),
            "isaretliEn": SKSanalDolar.isaretli(d, dil: .en), "isaretliTr": SKSanalDolar.isaretli(d, dil: .tr)]
}
// v2 · #506: `isaretli` tablosu `SKSanalDolar.isaretli` (sıfırda `+`), `pnl` tablosu
// `SKSanalDolar.pnl` (cent'e sıfır yuvarlanan işaretsiz) ile koşar.
cikti["isaretli"] = ((veri["isaretli"] as? [[String: Any]]) ?? []).map { r -> [String: Any] in
    let d = dolar(r["p1x"]!)
    return ["p1x": r["p1x"]!, "en": SKSanalDolar.isaretli(d, dil: .en), "tr": SKSanalDolar.isaretli(d, dil: .tr)]
}
cikti["pnl"] = ((veri["pnl"] as? [[String: Any]]) ?? []).map { r -> [String: Any] in
    let d = dolar(r["p1x"]!)
    return ["p1x": r["p1x"]!, "en": SKSanalDolar.pnl(d, dil: .en), "tr": SKSanalDolar.pnl(d, dil: .tr)]
}
cikti["kisa"] = (veri["kisa"] as! [[String: Any]]).map { r -> [String: Any] in
    let d = dolar(r["p1x"]!)
    return ["p1x": r["p1x"]!, "en": SKSanalDolar.kisa(d, dil: .en), "tr": SKSanalDolar.kisa(d, dil: .tr)]
}
// Paylaşılan Double geçidi (71 çağıran): negatif kırpma hatası (KARAR 52 I1).
cikti["ek"] = [
    "formatToShortNumber(-999950)": formatToShortNumber(-999_950.0),
    "formatToShortNumber(-1250)": formatToShortNumber(-1_250.0),
    "formatToShortNumber(999999)": formatToShortNumber(999_999.0),
    "formatCostToShortNumber(999902601522)": formatCostToShortNumber(999_902_601_522),
    "SKParaDili(kod:tr-TR)": SKParaDili(kod: "tr-TR") == .tr ? "tr" : "en",
    "SKParaDili(kod:en)": SKParaDili(kod: "en") == .tr ? "tr" : "en",
    // Kural dosyası: -0 → `$0.00`/`$0,00`; cent'e sıfır yuvarlanan negatif işaret taşımaz;
    // cent yuvarlaması yarım sıfırdan uzağa (Server `Math.round(Math.abs(p1x))`).
    "metin(-0.0,en)": SKSanalDolar.metin(-0.0, dil: .en),
    "metin(-0.004,tr)": SKSanalDolar.metin(-0.004, dil: .tr),
    "isaretli(-0.004,en)": SKSanalDolar.isaretli(-0.004, dil: .en),
    "pnl(-0.004,en)": SKSanalDolar.pnl(-0.004, dil: .en),
    "pnl(-0.005,tr)": SKSanalDolar.pnl(-0.005, dil: .tr),
    "kisa(-0.0,tr)": SKSanalDolar.kisa(-0.0, dil: .tr),
    "metin(-0.005,en)": SKSanalDolar.metin(-0.005, dil: .en),
    "metin(0.005,tr)": SKSanalDolar.metin(0.005, dil: .tr),
]
let d = try! JSONSerialization.data(withJSONObject: cikti, options: [.sortedKeys])
print(String(data: d, encoding: .utf8)!)
