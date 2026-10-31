// sk_p01_sunum_547_probe — `sk_p01_sunum_547_guard`ın derlediği sınav (Brif 547). Nöbet değildir.
// Girdi (argv[1]): JSON { turIzi, izGorunumu, nabiz, nabizOpakligi, bilet, tus, gecen } (vakalar nöbette).
// Çıktı: JSON — saf katmanın (`SKP01Sunum`) gerçek cevabı. Karşılaştırma nöbette (beklenen tablo elle).

import Foundation

@main
struct Probe {
    static func yuvarla(_ x: Double) -> Double { (x * 10_000).rounded() / 10_000 }
    static func j(_ x: Double?) -> Any { x.map { yuvarla($0) as Any } ?? NSNull() }
    static func n(_ v: Any?) -> Double? { v as? Double }

    static func tus(_ t: SKP01Sunum.Tus) -> [Any] {
        switch t {
        case .baslat(let s): return ["baslat", s, t.basilir]
        case .acik(let s, let g): return ["acik", s, j(g), t.basilir]
        case .seferBitti: return ["seferBitti", t.basilir]
        case .cevrimdisi: return ["cevrimdisi", t.basilir]
        case .baglaniyor: return ["baglaniyor", t.basilir]
        case .kapali(let s): return ["kapali", s, t.basilir]
        }
    }

    static func main() throws {
        let veri = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
        let g = try JSONSerialization.jsonObject(with: veri) as! [String: Any]
        var c: [String: Any] = [:]
        c["turIzi"] = (g["turIzi"] as! [[Any]]).map { v in
            SKP01Sunum.turIzi(n: v[0] as! Int, kapananNetler: v[1] as! [Int], acikVar: v[2] as! Bool).map(\.rawValue)
        }
        c["izGorunumu"] = (g["izGorunumu"] as! [String]).map { a -> [Any] in
            let x = SKP01Sunum.izGorunumu(SKP01Sunum.Iz(rawValue: a)!)
            return [x.dolgu?.rawValue ?? NSNull(), yuvarla(x.dolguOpakligi), x.cerceve.rawValue]
        }
        c["nabiz"] = (g["nabiz"] as! [[Any]]).map { v in
            SKP01Sunum.nabizAcik(SKP01Sunum.Iz(rawValue: v[0] as! String)!, hareket: v[1] as! Bool)
        }
        c["nabizOpakligi"] = (g["nabizOpakligi"] as! [Double]).map { yuvarla(SKP01Sunum.nabizOpakligi(faz: $0)) }
        c["sabit"] = [yuvarla(SKP01Sunum.nabizPeriyodu), yuvarla(SKP01Sunum.nabizEnAz), yuvarla(SKP01Sunum.acikDolgu)]
        c["bilet"] = (g["bilet"] as! [[Any]]).map { v -> Any in
            guard let b = SKP01Sunum.bilet(giris: n(v[0]), tp: n(v[1]), sl: n(v[2]), fiyat: n(v[3])) else { return NSNull() }
            return [yuvarla(b.slPayi), yuvarla(b.giris), j(b.fiyat)]
        }
        c["tus"] = (g["tus"] as! [[String: Any]]).map { v in
            tus(SKP01Sunum.tus(seferAcik: v["acik"] as! Bool, bitenTur: v["biten"] as! Int, hedefTur: v["hedef"] as? Int,
                               acikTur: v["tur"] as! Bool, girisMs: n(v["girisMs"]),
                               onizleme: SKP01Sunum.Onizleme(rawValue: v["oniz"] as! String)!))
        }
        c["gecen"] = (g["gecen"] as! [[Double]]).map { SKP01Sunum.gecenSaniye(girisMs: $0[0], simdiMs: $0[1]) }
        let out = try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys])
        FileHandle.standardOutput.write(out)
    }
}
