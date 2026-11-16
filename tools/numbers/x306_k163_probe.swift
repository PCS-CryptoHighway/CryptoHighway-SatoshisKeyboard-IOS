// x306_k163_probe — `x306_24saat_degisim_guard`ın derlediği K163 (c)+(d) sınavı. Nöbet değildir.
// Derleme: SK24SaatDegisim.swift + MarketService.swift'ten AYNEN kesilen `struct MarketTicker` + bu dosya.
// Girdi (argv[1]): JSON { "k163": [{"json": "<tek ticker JSON>", "canli": D}] }
// Çıktı: JSON { "k163": [[referans|-1, binanceAcilis|-1, proYuzde, listeYuzde, ayniSayi 1|0]] } — çözülemeyen JSON: [-9].
// Pro başlığı = `MarketViewModel.degisimiCanliyaBagla` (`goster(referans: gun24Referans, canli:)`); liste = `PriceStore`
// (`yuzde(referans: binanceAcilis, canli:, gelenYuzde: priceChangePercentage24h)`).

import Foundation

@main
struct Probe {
    static func main() throws {
        let g = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        let cikti: [[Double]] = (g["k163"] as! [[String: Any]]).map { v in
            guard let t = try? JSONDecoder().decode(MarketTicker.self, from: Data((v["json"] as! String).utf8)) else { return [-9] }
            let canli = v["canli"] as! Double
            let gelenYuzde = t.priceChangePercentage24h ?? 0
            let pro = SK24SaatDegisim.goster(referans: t.gun24Referans, canli: canli,
                                             gelenDegisim: t.priceChange24h ?? 0, gelenYuzde: gelenYuzde).yuzde
            let liste = SK24SaatDegisim.yuzde(referans: t.binanceAcilis, canli: canli, gelenYuzde: gelenYuzde)
            return [t.gun24Referans ?? -1, t.binanceAcilis ?? -1, pro, liste, pro == liste ? 1 : 0]
        }
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: ["k163": cikti], options: [.sortedKeys]))
    }
}
