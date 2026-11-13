// sk_terminal_liste_x160_probe — `sk_terminal_liste_x160_guard`ın derlediği sınav (X160). Nöbet değildir.
// Derleme: `SKTerminalServisi.swift` TERMINAL-CANLI-LISTE bloğu + bu dosya.
// Girdi (argv[1]): JSON [{"p": [[id, v]], "t": [id], "olaylar": [{"tur": "acildi"|"guncellendi", "id": s, "v": n}
//                                                               | {"tur": "kapandi", "id": s, "islem": s|null}]}]
// Çıktı: JSON [{"p": [[id, v]], "t": [id]}] — saf katmanın gerçek cevabı. Karşılaştırma nöbette (beklenen tablo elle).

import Foundation

struct P { let id: String; let v: Int }
struct T { let id: String }

@main
struct Probe {
    static func main() throws {
        let g = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [[String: Any]]
        let cikti: [[String: Any]] = g.map { v in
            let p = (v["p"] as! [[Any]]).map { P(id: $0[0] as! String, v: $0[1] as! Int) }
            let t = (v["t"] as! [String]).map { T(id: $0) }
            let olaylar: [SKCanliListe.Olay<P, T>] = (v["olaylar"] as! [[String: Any]]).map { o in
                let id = o["id"] as! String
                switch o["tur"] as! String {
                case "acildi": return .acildi(P(id: id, v: o["v"] as! Int))
                case "guncellendi": return .guncellendi(P(id: id, v: o["v"] as! Int))
                default: return .kapandi(id: id, islem: (o["islem"] as? String).map { T(id: $0) })
                }
            }
            let pl = SKCanliListe.pozisyonlar(p, olaylar: olaylar, id: \.id)
            let tl = SKCanliListe.islemler(t, olaylar: olaylar, id: \.id)
            return ["p": pl.map { [$0.id, $0.v] as [Any] }, "t": tl.map(\.id)]
        }
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: cikti, options: [.sortedKeys]))
    }
}
