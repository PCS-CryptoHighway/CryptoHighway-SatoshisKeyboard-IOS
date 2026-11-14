// sk_terminal_grafik_x161_probe — `sk_terminal_grafik_x161_guard`ın derlediği sınav (X161). Nöbet değildir.
// Derleme: Train'in TRAIN-GRAFIK-SAF bloğu + Terminal'in TERMINAL-GRAFIK-SAF bloğu + bu dosya (tek kural, iki kopya yok).
// Girdi (argv[1]): JSON { "dilimle": [{"noktalar": [[ms, fiyat]]}],
//                         "tik": [{"son": [Double×7]|null, "fiyat": Double, "simdi": Double}],
//                         "senaryo": [{"yerel": [[Double×7]], "yanit": [[ms, fiyat]], "tikler": [[fiyat, simdi]]}] }
// Çıktı: JSON — saf katmanın gerçek cevabı. Karşılaştırma nöbette (beklenen tablo elle).
// Senaryo = sarmalayıcının sırası: yanıt dilimlenir → dolu yanıt yerelle birleşir (boşsa yerel kalır) → sonraki tikler.

import Foundation

@main
struct Probe {
    static func dizi(_ m: SKTrainGrafikSunum.Mum) -> [Double] { [m.acilis, m.open, m.high, m.low, m.close, m.hacim, m.kapanis] }
    static func mum(_ a: [Double]) -> SKTrainGrafikSunum.Mum {
        SKTrainGrafikSunum.Mum(acilis: a[0], open: a[1], high: a[2], low: a[3], close: a[4], hacim: a[5], kapanis: a[6])
    }
    static func tikDizi(_ t: SKTrainGrafikSunum.Tik) -> [String: Any] {
        switch t {
        case .guncelle(let m): return ["tur": "guncelle", "mum": dizi(m)]
        case .yeniMum(let m): return ["tur": "yeniMum", "mum": dizi(m)]
        case .yok: return ["tur": "yok"]
        }
    }

    static func main() throws {
        let g = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        var c: [String: Any] = [:]
        c["dilimle"] = (g["dilimle"] as! [[String: Any]]).map { v -> Any in
            SKFiyatGrafikSunum.dilimle(v["noktalar"] as! [[Double]]).map(dizi)
        }
        // KARAR 159 (X231): `/market/klines` satırları → mumlar (Train süzgeci).
        c["mumlar"] = (g["mumlar"] as! [[String: Any]]).map { v -> Any in
            SKFiyatGrafikSunum.mumlar((v["satirlar"] as! [[Double]]).map {
                (acilisMs: $0[0], open: $0[1], high: $0[2], low: $0[3], close: $0[4], hacim: $0[5], kapanisMs: $0[6])
            }).map(dizi)
        }
        c["tik"] = (g["tik"] as! [[String: Any]]).map { v -> Any in
            tikDizi(SKFiyatGrafikSunum.tik(son: (v["son"] as? [Double]).map(mum), fiyat: v["fiyat"] as! Double,
                                           simdi: v["simdi"] as! Double))
        }
        c["senaryo"] = (g["senaryo"] as! [[String: Any]]).map { v -> Any in
            let yerel = (v["yerel"] as! [[Double]]).map(mum)
            let yeni = SKFiyatGrafikSunum.dilimle(v["yanit"] as! [[Double]])
            var m = yeni.isEmpty ? yerel : SKTrainGrafikSunum.gecmisBirlestir(yerel: yerel, yeni: yeni, n: SKFiyatGrafikSunum.pencere)
            for t in v["tikler"] as! [[Double]] {
                switch SKFiyatGrafikSunum.tik(son: m.last, fiyat: t[0], simdi: t[1]) {
                case .guncelle(let x): m[m.count - 1] = x
                case .yeniMum(let x):
                    m.append(x)
                    if m.count > SKFiyatGrafikSunum.pencere { m.removeFirst(m.count - SKFiyatGrafikSunum.pencere) }
                case .yok: break
                }
            }
            return m.map(dizi)
        }
        let veri = try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys])
        FileHandle.standardOutput.write(veri)
    }
}
