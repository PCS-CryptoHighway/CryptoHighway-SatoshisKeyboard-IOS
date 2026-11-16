// k162_kapanis_dolum_probe — `k162_kapanis_dolum_guard`ın derlediği sınav (KARAR 162). Nöbet değildir.
// Girdi (argv[1]): JSON { "satirlar": [String] } — her biri `/active-intel` satırının ham JSON metni.
// Çıktı: JSON { "cozum": [{"ok": Bool, "exit": String|null, "kapanis": String|null, "close": String|null}] }
// `ok` = `Position` çözüldü mü (alan yüzünden satır düşmemeli).

import Foundation

@main
struct Probe {
    static func main() throws {
        let g = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        let satirlar = g["satirlar"] as! [String]
        let dec = JSONDecoder()
        let cozum: [[String: Any]] = satirlar.map { ham in
            guard let p = try? dec.decode(Position.self, from: Data(ham.utf8)) else {
                return ["ok": false, "exit": NSNull(), "kapanis": NSNull(), "close": NSNull()]
            }
            return ["ok": true,
                    "exit": (p.exitPrice?.metin).map { $0 as Any } ?? NSNull(),
                    "kapanis": p.kapanisFiyati.map { $0 as Any } ?? NSNull(),
                    "close": p.closePrice.map { $0 as Any } ?? NSNull()]
        }
        let c: [String: Any] = ["cozum": cozum]
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys]))
    }
}
