// sk_train_grafik_544_probe — `sk_train_grafik_544_guard`ın derlediği sınav (Blok 544). Nöbet değildir.
// Girdi (argv[1]): JSON { "saniye": [String], "aralik": [String|null], "mum": [[Double×7]],
//                         "tik": [{"son": [Double×7]|null, "fiyat", "simdi", "aralik"}], "konum": [[y1, y2, h]],
//                         "renk": [Bool] }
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
        c["saniye"] = (g["saniye"] as! [String]).map { SKTrainGrafikSunum.aralikSaniye($0).map { $0 as Any } ?? NSNull() }
        c["aralik"] = (g["aralik"] as! [Any]).map { SKTrainGrafikSunum.aralik($0 as? String).map { $0 as Any } ?? NSNull() }
        c["mum"] = (g["mum"] as! [[Double]]).map { a -> Any in
            SKTrainGrafikSunum.mum(acilisMs: a[0], open: a[1], high: a[2], low: a[3], close: a[4], hacim: a[5], kapanisMs: a[6])
                .map { dizi($0) as Any } ?? NSNull()
        }
        c["tik"] = (g["tik"] as! [[String: Any]]).map { t -> Any in
            let son = (t["son"] as? [Double]).map(mum)
            switch SKTrainGrafikSunum.tik(son: son, fiyat: t["fiyat"] as! Double, simdi: t["simdi"] as! Double,
                                          aralikSn: t["aralik"] as! Double) {
            case .guncelle(let m): return ["guncelle", dizi(m)] as [Any]
            case .yeniMum(let m): return ["yeni", dizi(m)] as [Any]
            case .yok: return ["yok"]
            }
        }
        c["konum"] = (g["konum"] as! [[Double]]).map { k -> Any in
            let ham = SKTrainGrafikSunum.konum(k[0], k[1])
            guard let kes = SKTrainGrafikSunum.kirp(ham, yukseklik: k[2]) else { return [ham.y, ham.yukseklik, NSNull()] as [Any] }
            return [ham.y, ham.yukseklik, [kes.y, kes.yukseklik]] as [Any]
        }
        c["renk"] = (g["renk"] as! [Bool]).map { r -> [String] in
            let x = SKTrainGrafikSunum.renkler(cevrimdisi: r, veri: "V", zarar: "Z", soluk: "S")
            return [x.yukselen, x.dusen]
        }
        let veri = try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys])
        FileHandle.standardOutput.write(veri)
    }
}
