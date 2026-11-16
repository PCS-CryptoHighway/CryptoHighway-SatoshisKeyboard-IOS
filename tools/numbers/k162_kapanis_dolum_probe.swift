// k162_kapanis_dolum_probe — `k162_kapanis_dolum_guard`ın derlediği sınav (KARAR 162). Nöbet değildir.
// Derlenen: `Model/Position.swift` + `Components/Reckoning/ReckoningCore.swift` + `Components/Proving/ProvingDususKopru.swift`
// + `Utils/BuyukHarf.swift` (köprünün `.buyukHarf(.kod)` bağımlılığı).
// Girdi (argv[1]): JSON { "satirlar": [String], "kopru": [String] } — her biri `/active-intel` satırının ham JSON metni.
// Çıktı: JSON { "cozum": [{"ok": Bool, "exit": String|null, "kapanis": String|null, "close": String|null}],
//               "kopru": [String|null] } — `ok` = `Position` çözüldü mü (alan yüzünden satır düşmemeli);
// `kopru` = `ProvingDususKopru.satirlar` satırının `closePrice`'ı (Proving «closed at» + Reckoning) ya da satır yok.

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
        let kopru: [Any] = (g["kopru"] as? [String] ?? []).map { ham in
            guard let p = try? dec.decode(Position.self, from: Data(ham.utf8)),
                  let r = ProvingDususKopru.satirlar([p]).first else { return NSNull() }
            return NSDecimalNumber(decimal: r.closePrice).stringValue
        }
        let c: [String: Any] = ["cozum": cozum, "kopru": kopru]
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys]))
    }
}
