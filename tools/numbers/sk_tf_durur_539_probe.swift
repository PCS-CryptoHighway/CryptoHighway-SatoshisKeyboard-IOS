// sk_tf_durur_539_probe — `sk_tf_durur_539_guard`ın derlediği sınav (Blok 539). Nöbet değildir.
// Girdi (argv[1]): JSON { "sayac": [[bitenTur, süren (0/1), hedefTur|null]], "karne": [[[kapanan sira], sira, hedefTur|null]],
//                         "cikis": [String],
//                         "olcu": [{"metin": String, "punto": Double, "aralik": Double, "aile": "sfMono"|"inter", "font": String?}] }
// Çıktı: JSON — saf katmanın gerçek cevabı + CoreText genişlikleri. Karşılaştırma nöbette (beklenen tablo elle).

import AppKit
import CoreText
import Foundation

@main
struct Probe {
    static func main() throws {
        let girdi = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        var cikti: [String: Any] = [:]
        cikti["sayac"] = (girdi["sayac"] as! [[Any]]).map { s -> Int in
            SKTrainRolSunum.turSirasi(bitenTur: s[0] as! Int, sureVar: (s[1] as! Int) != 0, hedefTur: s[2] as? Int)
        }
        // X275: karne numarası şeritle aynı kuraldan (VOID sıra harcamaz).
        cikti["karne"] = (girdi["karne"] as? [[Any]] ?? []).map { k -> Int in
            SKTrainRolSunum.karneTurNo(kapananSiralar: k[0] as! [Int], sira: k[1] as! Int, hedefTur: k[2] as? Int)
        }
        cikti["cikis"] = (girdi["cikis"] as! [String]).map { SKDefterSunum.seviyeRolu(cikis: $0)?.rawValue ?? "-" }
        cikti["seviye"] = Dictionary(uniqueKeysWithValues: SKTrainRolSunum.Seviye.allCases.map { ($0.rawValue, SKTrainRolSunum.seviyeRolu($0).rawValue) })
        var olculer: [Double] = []
        for o in girdi["olcu"] as! [[String: Any]] {
            let punto = o["punto"] as! Double
            let font: CTFont
            if o["aile"] as! String == "inter" {
                let url = URL(fileURLWithPath: o["font"] as! String) as CFURL
                guard let d = (CTFontManagerCreateFontDescriptorsFromURL(url) as? [CTFontDescriptor])?.first else {
                    print("{\"hata\":\"inter yok\"}"); exit(2)
                }
                font = CTFontCreateWithFontDescriptor(d, punto, nil)
            } else {
                font = NSFont.monospacedSystemFont(ofSize: punto, weight: .bold) as CTFont
            }
            let metin = NSAttributedString(string: o["metin"] as! String, attributes: [.font: font, .kern: o["aralik"] as! Double])
            olculer.append(CTLineGetTypographicBounds(CTLineCreateWithAttributedString(metin), nil, nil, nil))
        }
        cikti["olcu"] = olculer
        print(String(data: try JSONSerialization.data(withJSONObject: cikti, options: [.sortedKeys]), encoding: .utf8)!)
    }
}
