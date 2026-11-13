// x159_pozisyon_pnl_probe — `x159_pozisyon_pnl_guard`ın derlediği sınav (X159). Nöbet değildir.
// Girdi (argv[1]): JSON { "secim": [{"yanit": String, "canli": String|null, "an": Double|null, "simdi": Double}] }
// Çıktı: JSON { "secim": [String] }.

import Foundation

@main
struct Probe {
    static func main() throws {
        let g = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        let c: [String: Any] = ["secim": (g["secim"] as! [[String: Any]]).map { v in
            CanliOncelik.secim(yanit: v["yanit"] as! String, canli: v["canli"] as? String, canliAn: v["an"] as? Double,
                               simdi: v["simdi"] as! Double)
        }]
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys]))
    }
}
