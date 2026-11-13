// x189_ust_bar_probe — `x189_ust_bar_guard`ın derlediği sınav (X189). Nöbet değildir.
// Girdi (argv[1]): JSON { "deger": [String|null], "sil": [[Int, Int]] } — `deger` ondalık metni (Decimal) ya da null.
// Çıktı: JSON { "deger": [String], "sil": [Bool] } — `PnlYas.baslikDegeri` · `PnlYas.equitySilinir`.

import Foundation

@main
struct Probe {
    static func main() throws {
        let g = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        let posix = Locale(identifier: "en_US_POSIX")
        let deger: [String] = (g["deger"] as! [Any]).map { v in
            PnlYas.baslikDegeri(projected: (v as? String).flatMap { Decimal(string: $0, locale: posix) })
        }
        let sil: [Bool] = (g["sil"] as! [[Int]]).map { PnlYas.equitySilinir(onceki: $0[0], simdi: $0[1]) }
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: ["deger": deger, "sil": sil], options: [.sortedKeys]))
    }
}
