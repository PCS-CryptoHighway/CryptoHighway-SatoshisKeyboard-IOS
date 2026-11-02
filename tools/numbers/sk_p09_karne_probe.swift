// sk_p09_karne_probe — `sk_p09_karne_guard`ın derlediği sınav (I-P09b). Nöbet değildir.
// Girdi: argv[1] fikstür (Server S-P09 `rejimEki.karne` çıktısı) · argv[2..3] EN/TR Localizable.strings ·
// argv[4..5] EN/TR Localizable.stringsdict.
// Çıktı: JSON — saf katmanın (`SKP09KarneSunum`) gerçek cevabı.

import Foundation

@main
struct Probe {
    static func ham(_ v: Any) -> SKHamJSON {
        switch v {
        case let d as [String: Any]: return .nesne(d.mapValues(ham))
        case let a as [Any]: return .dizi(a.map(ham))
        case let s as String: return .metin(s)
        case let n as NSNumber where CFGetTypeID(n) == CFBooleanGetTypeID(): return .mantik(n.boolValue)
        case let n as NSNumber: return .sayi(n.doubleValue)
        default: return .yok
        }
    }

    static func hucre(_ h: SKP09KarneSunum.Hucre) -> [String] { [h.metin, h.rol.rawValue] }
    static func satir(_ s: SKP09KarneSunum.Satir) -> [String] { [s.etiket, s.deger, s.rol.rawValue] }

    static func main() throws {
        let f = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        var c: [String: Any] = [:]
        for (d, i) in [("en", 2), ("tr", 3)] {
            let t = NSDictionary(contentsOfFile: CommandLine.arguments[i]) as? [String: String] ?? [:]
            let sd = NSDictionary(contentsOfFile: CommandLine.arguments[i + 2]) as? [String: Any] ?? [:]
            let soz = SKP09KarneSunum.Sozluk(dil: d == "tr" ? .tr : .en, t: { t[$0] ?? "?" + $1 }, cogul: { a, m, n in
                guard let e = sd[a] as? [String: Any], let v = e["n"] as? [String: Any],
                      let s = (n == 1 ? v["one"] : v["other"]) as? String ?? v["other"] as? String else { return "?" + a }
                return s.replacingOccurrences(of: "%1$@", with: m)
            })
            c[d] = (f["durumlar"] as! [[String: Any]]).map { v -> Any in
                guard case .nesne(let k) = ham(v["karne"]!) else { return NSNull() }
                let tu = SKP09KarneSunum.tur(k, soz: soz)
                let de = SKP09KarneSunum.ders(k, soz: soz)
                return [
                    "ad": v["ad"] as! String,
                    "tur": [
                        "baslik": tu.baslik,
                        "okumalar": tu.okumalar.map { [hucre($0.no), hucre($0.okuma), hucre($0.kutu), hucre($0.sonuc), hucre($0.isaret)] },
                        "sayilar": tu.sayilar.map(satir), "rozet": hucre(tu.rozet),
                        "aciklama": tu.aciklama.map { $0 as Any } ?? NSNull(), "tumTurlar": tu.tumTurlar,
                    ] as [String: Any],
                    "ders": [
                        "baslik": de.baslik, "dogru": hucre(de.dogru), "sayilar": de.sayilar.map(satir),
                        "bos": de.bos.map { $0 as Any } ?? NSNull(),
                    ] as [String: Any],
                ] as [String: Any]
            }
        }
        // Eksik / bozuk alan: sayı olmayan değer «—», bilinmeyen durum kodu «—» (uydurma yok).
        let soz = SKP09KarneSunum.Sozluk(dil: .en, t: { $1 }, cogul: { _, m, _ in m })
        let bozuk: [String: SKHamJSON] = ["tur": .nesne(["okunan": .sayi(1), "yer": .metin("x"), "rozet": .metin("??"),
                                                          "okumalar": .dizi([.nesne(["n": .sayi(1), "st": .metin("zz")])])]),
                                          "ders": .nesne(["hazir": .mantik(true)])]
        let bt = SKP09KarneSunum.tur(bozuk, soz: soz)
        let bd = SKP09KarneSunum.ders(bozuk, soz: soz)
        c["bozuk"] = ["baslik": bt.baslik, "okuma": bt.okumalar.map { [hucre($0.no), hucre($0.okuma), hucre($0.kutu), hucre($0.sonuc), hucre($0.isaret)] },
                      "sayilar": bt.sayilar.map(satir), "rozet": hucre(bt.rozet), "tumTurlar": bt.tumTurlar,
                      "dersBaslik": bd.baslik, "dogru": hucre(bd.dogru), "dersSayilar": bd.sayilar.map(satir)] as [String: Any]
        FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys]))
    }
}
