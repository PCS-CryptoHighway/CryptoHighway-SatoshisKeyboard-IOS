// klasik_pnl_455_probe.swift — iOS Blok 455 (K19-1 c, Classic net PnL) kural sınavı.
// `klasik_pnl_455_guard.py` bunu `Model/Position.swift` + `SideFormatter.swift` +
// `Utils/BuyukHarf.swift` + `ViewModel/KlasikPnlKurali.swift` ile swiftc'de derler ve
// Server biçimli vektörü (`klasik_pnl_455_vektor.json`) KOŞAR: pozisyon telden
// `Position`a GERÇEKTEN çözülür, canlı fiyatla `KlasikPnlKurali.canliPnl` sorulur.
// Satır başı yasa adıdır (K1 …); çıkış 0 = her iddia tuttu.
import Foundation

@main
struct Probe {
    /// Vektör yalnız PnL'e giren alanları taşır; kalanı sunucu cevabının sabit iskeleti.
    static let iskelet: [String: Any] = [
        "id": "pos-455", "userId": "u-455", "symbol": "BTCUSD", "fee": 0,
        "sizeUsd": "0", "status": "OPEN", "openedAt": "2026-10-24T00:00:00.000Z",
        "mode": "MARKET", "source": "MARKETPLACE", "actioned": false,
    ]

    static func main() throws {
        let yol = CommandLine.arguments[1]
        let ham = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: yol))) as! [String: Any]
        let durumlar = ham["durumlar"] as! [[String: Any]]
        var dusen = 0
        for d in durumlar {
            let ad = d["ad"] as! String
            var govde = iskelet
            for (k, v) in d["pozisyon"] as! [String: Any] { govde[k] = v }
            let pos: Position
            do {
                pos = try JSONDecoder().decode(Position.self, from: JSONSerialization.data(withJSONObject: govde))
            } catch {
                dusen += 1
                print("K1 \(ad): Position çözülemedi: \(error)")
                continue
            }
            let fiyat = (d["fiyat"] as! NSNumber).doubleValue
            let bek = d["beklenen"] as? String
            let got = KlasikPnlKurali.canliPnl(pos, fiyat: fiyat)
            if got != bek {
                dusen += 1
                let yasa = bek == nil ? "K2" : "K3"
                print("\(yasa) \(ad): canliPnl \(got ?? "nil (Server değeri korunur)") ≠ beklenen \(bek ?? "nil (Server değeri korunur)")")
            }
        }
        print(dusen == 0 ? "PROBE ✅ \(durumlar.count) durum" : "PROBE 🔴 \(dusen) durum düştü")
        exit(dusen == 0 ? 0 : 1)
    }
}
