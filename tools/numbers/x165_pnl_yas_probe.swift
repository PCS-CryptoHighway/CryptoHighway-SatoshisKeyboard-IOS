// x165_pnl_yas_probe — `x165_pnl_yas_guard`ın derlediği sınav (X165). Nöbet değildir.
// Girdi (argv[1]): JSON { "hal": [{"asOf": String|null, "simdi": Double}], "an": [String|null], "uyanis": [{"an": Double|null, "simdi": Double}],
//                     "baslik": [{"an": Double|null, "acik": Int}] }
// Çıktı: JSON { "hal": ["yasYok"|"taze"|"soluk:N"], "an": [Double|null], "uyanis": [Double|null], "baslik": [Double|null] }.

import Foundation

@main
struct Probe {
    static func main() throws {
        let g = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        let hal: [String] = (g["hal"] as! [[String: Any]]).map { v in
            switch PnlYas.hal(asOf: v["asOf"] as? String, simdi: v["simdi"] as! Double) {
            case .yasYok: return "yasYok"
            case .taze: return "taze"
            case .soluk(let s): return "soluk:\(s)"
            }
        }
        let an: [Any] = (g["an"] as! [Any]).map { PnlYas.an($0 as? String).map { $0 as Any } ?? NSNull() }
        let uyanis: [Any] = (g["uyanis"] as! [[String: Any]]).map { v in
            PnlYas.sonrakiUyanis(an: v["an"] as? Double, simdi: v["simdi"] as! Double).map { $0 as Any } ?? NSNull()
        }
        let baslik: [Any] = (g["baslik"] as! [[String: Any]]).map { v in
            PnlYas.baslikAni(equityAn: v["an"] as? Double, acikPozisyon: v["acik"] as! Int).map { $0 as Any } ?? NSNull()
        }
        let c: [String: Any] = ["hal": hal, "an": an, "uyanis": uyanis, "baslik": baslik]
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys]))
    }
}
