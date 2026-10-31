// olcek_kapsam_544b_probe — `olcek_kapsam_544b_guard`ın derlediği sınav (544-b). Nöbet değildir.
// Girdi (argv[1]): JSON [[String]] — her vaka bir çizgi fiyatları listesi ("nan", "inf", "-inf" dahil).
// Çıktı: JSON [{"aralik": [alt, ust] | null, "betik": String}] + "ozdes" — saf katmanın gerçek cevabı.

import Foundation

@main
struct Probe {
    static func main() throws {
        let g = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [[String]]
        let vakalar: [[String: Any]] = g.map { satir in
            let fiyatlar = satir.map { Double($0)! }
            let a = SKOlcekKapsami.aralik(fiyatlar)
            return ["aralik": a.map { [$0.alt, $0.ust] as Any } ?? NSNull(), "betik": SKOlcekKapsami.betik(a)]
        }
        let veri = try JSONSerialization.data(withJSONObject: ["vakalar": vakalar, "ozdes": SKOlcekKapsami.ozdes],
                                              options: [.sortedKeys])
        FileHandle.standardOutput.write(veri)
    }
}
