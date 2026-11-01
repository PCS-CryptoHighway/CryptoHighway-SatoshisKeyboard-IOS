// sk_ikiplan_karne_p06b_probe — `sk_ikiplan_karne_p06b_guard`ın derlediği sınav (I-P06b). Nöbet değildir.
// Girdi: argv[1] JSON { karne: [{dil, ucretOrani, karne}], fiyat: [[n, dil, hane]] } · argv[2..3] EN/TR Localizable.strings.
// Çıktı: JSON — saf katmanın (`SKIkiPlanKarneSunum`) ve `SKSayi.fiyat(_:dil:hane:)`ın gerçek cevabı (beklenen tablo nöbette).

import Foundation

@main
struct Probe {
    static func ham(_ v: Any) -> SKHamJSON {
        switch v {
        case let d as [String: Any]: return .nesne(d.mapValues(ham))
        case let a as [Any]: return .dizi(a.map(ham))
        case let s as String: return .metin(s)
        case let n as NSNumber where CFGetTypeID(n) == CFBooleanGetTypeID(): return .mantik(n.boolValue)
        case let n as NSNumber: return .sayi(n.doubleValue)
        default: return .yok
        }
    }

    static func dil(_ s: String) -> SKParaDili { s == "tr" ? .tr : .en }

    static func hucre(_ h: SKIkiPlanKarneSunum.Hucre) -> [String] { [h.metin, h.rol.rawValue] }

    static func satirlar(_ s: [SKIkiPlanKarneSunum.Satir]) -> [[String]] {
        s.map { [$0.etiket] + hucre($0.simdi) + hucre($0.parcali) }
    }

    static func main() throws {
        let g = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        var tablo: [String: [String: String]] = [:]
        for (d, i) in [("en", 2), ("tr", 3)] {
            tablo[d] = NSDictionary(contentsOfFile: CommandLine.arguments[i]) as? [String: String] ?? [:]
        }
        var c: [String: Any] = [:]
        c["karne"] = (g["karne"] as! [[String: Any]]).map { v -> Any in
            let d = v["dil"] as! String
            let t = tablo[d] ?? [:]
            let soz = SKIkiPlanKarneSunum.Sozluk(dil: dil(d), t: { t[$0] ?? "?" + $1 })
            guard case .nesne(let k) = ham(v["karne"]!),
                  let r = SKIkiPlanKarneSunum.karne(k, ucretOrani: v["ucretOrani"] as? Double, soz: soz) else { return NSNull() }
            return [
                "rozet": r.rozet, "ondeEtiketi": r.ondeEtiketi, "onde": r.onde.map(hucre) as Any? ?? NSNull(),
                "fark": r.fark, "alt": r.alt, "ust": satirlar(r.ust), "alt2": satirlar(r.alt2),
                "dipTepe": [r.dipTepeEtiketi, r.dipTepe], "secim": r.secim, "secimAnahtari": r.secimAnahtari as Any? ?? NSNull(),
            ] as [String: Any]
        }
        c["fiyat"] = (g["fiyat"] as! [[Any]]).map { v in
            SKSayi.fiyat((v[0] as! NSNumber).doubleValue, dil: dil(v[1] as! String), hane: (v[2] as! NSNumber).intValue)
        }
        let veri = try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys])
        FileHandle.standardOutput.write(veri)
    }
}
