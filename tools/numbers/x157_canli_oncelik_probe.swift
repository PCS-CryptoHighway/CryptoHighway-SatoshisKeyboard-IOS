// x157_canli_oncelik_probe — `x157_canli_oncelik_guard`ın derlediği sınav (X157). Nöbet değildir.
// Girdi (argv[1]): JSON { "yazar": [[sonCanliAn|null, simdi]] } → Çıktı: JSON { "yazar": [Bool] }.

import Foundation

@main
struct Probe {
    static func main() throws {
        let g = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        let c: [String: Any] = ["yazar": (g["yazar"] as! [[Any]]).map { v in
            CanliOncelik.yanitYazar(sonCanliAn: v[0] as? Double, simdi: v[1] as! Double)
        }]
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys]))
    }
}
