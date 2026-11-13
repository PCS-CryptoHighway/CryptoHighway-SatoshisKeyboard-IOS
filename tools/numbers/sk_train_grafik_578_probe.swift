// sk_train_grafik_578_probe — `sk_train_grafik_578_guard`ın derlediği sınav (Blok 578 · X148 + X150). Nöbet değildir.
// Girdi (argv[1]): JSON { "birlestir": [{"yerel": [[Double×7]], "yeni": [[Double×7]], "n": Int}],
//                         "gorulen": [{"tik": [fiyat, an]|null, "mumlar": [[Double×7]], "simdi": Double}] }
// Çıktı: JSON — saf katmanın gerçek cevabı. Karşılaştırma nöbette (beklenen tablo elle).

import Foundation

@main
struct Probe {
    static func dizi(_ m: SKTrainGrafikSunum.Mum) -> [Double] { [m.acilis, m.open, m.high, m.low, m.close, m.hacim, m.kapanis] }
    static func mum(_ a: [Double]) -> SKTrainGrafikSunum.Mum {
        SKTrainGrafikSunum.Mum(acilis: a[0], open: a[1], high: a[2], low: a[3], close: a[4], hacim: a[5], kapanis: a[6])
    }

    static func main() throws {
        let g = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        var c: [String: Any] = [:]
        c["birlestir"] = (g["birlestir"] as! [[String: Any]]).map { v -> Any in
            let yerel = (v["yerel"] as! [[Double]]).map(mum), yeni = (v["yeni"] as! [[Double]]).map(mum)
            return SKTrainGrafikSunum.gecmisBirlestir(yerel: yerel, yeni: yeni, n: v["n"] as! Int).map(dizi)
        }
        c["gorulen"] = (g["gorulen"] as! [[String: Any]]).map { v -> Any in
            let tik = (v["tik"] as? [Double]).map { SKTrainGrafikSunum.Gozlem(fiyat: $0[0], an: $0[1]) }
            let s = SKTrainGrafikSunum.sonGorulen(tik: tik, mumlar: (v["mumlar"] as! [[Double]]).map(mum), simdi: v["simdi"] as! Double)
            return s.map { [$0.fiyat, $0.an] as Any } ?? NSNull()
        }
        let veri = try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys])
        FileHandle.standardOutput.write(veri)
    }
}
