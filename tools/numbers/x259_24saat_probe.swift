// x259_24saat_probe — `x259_24saat_guard`ın derlediği sınav (X259). Nöbet değildir.
// Girdi (argv[1]): JSON { "vaka": [{"dusuk": Double, "yuksek": Double, "canli": Double|String("nan"|"inf")}] }
// Çıktı: JSON { "vaka": [[dusuk, yuksek]] }.

import Foundation

@main
struct Probe {
    static func sayi(_ v: Any) -> Double {
        if let d = v as? Double { return d }
        if let s = v as? String { return s == "nan" ? .nan : s == "inf" ? .infinity : Double(s) ?? .nan }
        return .nan
    }
    static func main() throws {
        let g = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        let vaka: [[Double]] = (g["vaka"] as! [[String: Any]]).map { v in
            let s = SK24SaatAraligi.goster(dusuk: sayi(v["dusuk"]!), yuksek: sayi(v["yuksek"]!), canli: sayi(v["canli"]!))
            return [s.dusuk, s.yuksek]
        }
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: ["vaka": vaka], options: [.sortedKeys]))
    }
}
