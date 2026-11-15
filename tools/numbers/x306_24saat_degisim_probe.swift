// x306_24saat_degisim_probe — `x306_24saat_degisim_guard`ın derlediği sınav (X306). Nöbet değildir.
// Girdi (argv[1]): JSON { "vaka": [{"anlik": D, "degisim": D|null|"nan"|"inf", "canli": D|"nan"|"inf", "gd": D, "gy": D}] }
// Çıktı: JSON { "vaka": [[referans|-1, degisim, yuzde]] } (referans kurulamazsa -1).

import Foundation

@main
struct Probe {
    static func sayi(_ v: Any?) -> Double? {
        if v == nil || v is NSNull { return nil }
        if let d = v as? Double { return d }
        if let s = v as? String { return s == "nan" ? .nan : s == "inf" ? .infinity : Double(s) ?? .nan }
        return .nan
    }
    static func main() throws {
        let g = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        let vaka: [[Double]] = (g["vaka"] as! [[String: Any]]).map { v in
            let r = SK24SaatDegisim.referans(anlik: sayi(v["anlik"])!, degisim: sayi(v["degisim"]))
            let s = SK24SaatDegisim.goster(referans: r, canli: sayi(v["canli"])!, gelenDegisim: sayi(v["gd"])!, gelenYuzde: sayi(v["gy"])!)
            return [r ?? -1, s.degisim, s.yuzde]
        }
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: ["vaka": vaka], options: [.sortedKeys]))
    }
}
