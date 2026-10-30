// sk_train_rol_535a_probe — `sk_train_rol_535a_guard`ın derlediği sınav (Blok 535-a). Nöbet değildir.
// Girdi (argv[1]): JSON { "geriSayim": [Double?], "kabul": [[Bool, Int, Int]], "cizgiler": [{faz, giris, tp, sl, birak, isaret, baslangic}],
//                         "olcu": [{"metin": String, "punto": Double, "aralik": Double, "aile": "sfMono"|"inter", "font": String?}] }
// Çıktı: JSON — saf katmanın gerçek cevabı + CoreText genişlikleri. Karşılaştırma nöbette (beklenen tablo elle).

import AppKit
import CoreText
import Foundation

@main
struct Probe {
    static func main() throws {
        let girdi = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        typealias R = SKTrainRolSunum
        var cikti: [String: Any] = [:]
        cikti["seviye"] = Dictionary(uniqueKeysWithValues: R.Seviye.allCases.map { ($0.rawValue, R.seviyeRolu($0).rawValue) })
        cikti["esik"] = R.geriSayimEsigi
        cikti["geriSayim"] = (girdi["geriSayim"] as! [Any]).map { v -> String in
            R.geriSayimRolu(kalan: v as? Double).rawValue
        }
        cikti["bolge"] = ["tuttu": R.bolgeSonucRolu(tuttu: true).rawValue, "geriDondu": R.bolgeSonucRolu(tuttu: false).rawValue]
        cikti["basis"] = R.basisSesi.rawValue
        cikti["kabul"] = (girdi["kabul"] as! [[Any]]).map { s -> String in
            R.kabulSesi(kabul: s[0] as! Bool, oncekiDolum: s[1] as! Int, sonrakiDolum: s[2] as! Int,
                        bolgeKilidi: s[3] as! Bool)?.rawValue ?? "-"
        }
        cikti["seritte"] = ["sefer": R.seritte(.sefer), "okuma": R.seritte(.okuma), "karar": R.seritte(.karar)]
        cikti["cizgiler"] = (girdi["cizgiler"] as! [[String: Any]]).map { c -> [[String: Any]] in
            R.tpSlCizgileri(faz: c["faz"] as? String, giris: c["giris"] as? Double, tp: c["tp"] as? Double,
                            sl: c["sl"] as? Double, birak: c["birak"] as? Double, isaret: c["isaret"] as? Double,
                            baslangic: c["baslangic"] as? Double)
                .map { ["id": $0.id, "fiyat": $0.fiyat, "rol": $0.rol.rawValue, "stil": $0.stil.rawValue, "baslik": $0.baslik.rawValue] }
        }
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
            let metin = NSAttributedString(string: o["metin"] as! String,
                                           attributes: [.font: font, .kern: o["aralik"] as! Double])
            let satir = CTLineCreateWithAttributedString(metin)
            olculer.append(CTLineGetTypographicBounds(satir, nil, nil, nil))
        }
        cikti["olcu"] = olculer
        let veri = try JSONSerialization.data(withJSONObject: cikti, options: [.sortedKeys])
        print(String(data: veri, encoding: .utf8)!)
    }
}
