// sk_p11_karne_probe — `sk_p11_karne_guard`ın derlediği sınav (I-P11b). Nöbet değildir.
// Girdi: argv[1] fikstür (Server S-P11-2 `tpSlEki.karne` → `p11Karne` çıktısı + açık tur görünür durumu) ·
// argv[2..3] EN/TR Localizable.strings · argv[4..5] EN/TR stringsdict.
// Çıktı: JSON — saf katmanın (`SKP11KarneSunum`) gerçek cevabı.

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

    static func nesne(_ v: SKHamJSON) -> [String: SKHamJSON] {
        if case .nesne(let o) = v { return o }
        return [:]
    }

    static func hucre(_ h: SKP11KarneSunum.Hucre) -> Any { [h.metin, h.rol.rawValue] }
    static func yaz(_ s: String?) -> Any { s.map { $0 as Any } ?? NSNull() }

    static func cevap(_ a: SKP11KarneSunum.Kare4) -> [String: Any] {
        [
            "rozet": a.rozet,
            "defter": a.defter.map { s in s.hucreler.map(hucre) },
            "acikSatir": a.defter.firstIndex(where: \.acik).map { $0 + 1 } as Any? ?? NSNull(),
            "altSatir": yaz(a.altSatir),
            "tp": hucre(a.tp), "kayip": hucre(a.kayip), "brut": hucre(a.brut), "ucretEtiketi": a.ucretEtiketi,
            "ucret": hucre(a.ucret), "net": hucre(a.net), "ort1m": hucre(a.ort1m), "ort15m": hucre(a.ort15m),
        ]
    }

    static func main() throws {
        let f = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        let g = nesne(ham(f["acikGorunur"]!))
        let giris: Double = { if case .sayi(let x)? = g["girisMs"] { return x }; return 0 }()
        let iv: String? = { if case .metin(let x)? = g["iv"] { return x }; return nil }()
        let fr: Double? = { if case .sayi(let x)? = g["ucretOrani"] { return x }; return nil }()
        let acik = SKP11KarneSunum.AcikTur(iv: iv, ucretOrani: fr, girisMs: giris)
        let simdi = giris + 3_720_000
        var c: [String: Any] = [:]
        for (d, i) in [("en", 2), ("tr", 3)] {
            let t = NSDictionary(contentsOfFile: CommandLine.arguments[i]) as? [String: String] ?? [:]
            let sd = NSDictionary(contentsOfFile: CommandLine.arguments[i + 2]) as? [String: Any] ?? [:]
            // Anahtar yoksa «?» + varsayılan (sınav eksik anahtarı yakalar). Çoğul: stringsdict `n` (one ↔ n == 1).
            let soz = SKP11KarneSunum.Sozluk(dil: d == "tr" ? .tr : .en, t: { t[$0] ?? "?" + $1 }, cogul: { a, m, n in
                guard let e = sd[a] as? [String: Any], let v = e["n"] as? [String: Any],
                      let s = (n == 1 ? v["one"] : v["other"]) as? String ?? v["other"] as? String else { return "?" + a }
                return m.enumerated().reduce(s) { $0.replacingOccurrences(of: "%\($1.offset + 1)$@", with: $1.element) }
            })
            c[d] = (f["durumlar"] as! [[String: Any]]).map { v -> Any in
                let k = nesne(ham(v["karne"]!))
                let ac = v["durum"] as? String == "ACIK"
                var r = cevap(SKP11KarneSunum.kare4(k, hedef: 10, acik: ac ? acik : nil, ucretOrani: 0.001, simdiMs: simdi, soz: soz))
                r["ad"] = v["ad"] as! String
                r["bekleme"] = yaz(SKP11KarneSunum.bekleme(seferAcik: ac, karne: k, bitenTur: Int((k["n"]).flatMap { x -> Double? in
                    if case .sayi(let n) = x { return n }; return nil } ?? 0), hedef: 10, soz: soz))
                return r
            }
            if d == "en" {
                // Bozuk: alanlar metin / eksik / dev `i` / tanınmayan res; hedef yok; hedefi aşan açık sıra.
                let bozuk: [String: SKHamJSON] = ["n": .metin("x"), "turlar": .dizi([
                    .nesne(["i": .sayi(1), "iv": .metin("7x"), "res": .metin("BE"), "stopYuzde": .metin("a"), "ucretOrani": .yok]),
                    .nesne(["i": .sayi(1e12), "res": .metin("TP")]), .nesne(["i": .sayi(2.5), "res": .metin("TP")])])]
                c["bozuk"] = cevap(SKP11KarneSunum.kare4(bozuk, hedef: 10, acik: acik, ucretOrani: nil, simdiMs: simdi, soz: soz))
                c["hedefsiz"] = cevap(SKP11KarneSunum.kare4(["n": .sayi(2), "turlar": .dizi([.nesne(["i": .sayi(1)]), .nesne(["i": .sayi(2)])])],
                                                            hedef: nil, acik: acik, ucretOrani: 0.001, simdiMs: simdi, soz: soz))
                // X198: kesirli ortalama P1X — basılan «$0.00» soluk, «-$0.01» zarar.
                let kes = SKP11KarneSunum.kare4(["n": .sayi(1), "ucretP1x": .sayi(0.4), "brutP1x": .sayi(0.3), "netP1x": .sayi(-0.4)],
                                                hedef: 10, acik: nil, ucretOrani: 0.001, simdiMs: simdi, soz: soz)
                let kes2 = SKP11KarneSunum.kare4(["n": .sayi(1), "ucretP1x": .sayi(0.6)], hedef: 10, acik: nil, ucretOrani: 0.001, simdiMs: simdi, soz: soz)
                c["kesirli"] = [hucre(kes.ucret), hucre(kes.brut), hucre(kes.net), hucre(kes2.ucret)]
                c["devHedef"] = SKP11KarneSunum.kare4(["n": .sayi(0)], hedef: 1_000_000, acik: nil, ucretOrani: 0.001, simdiMs: simdi, soz: soz).defter.count
                c["sira"] = [
                    SKP11KarneSunum.acikSirasi(n: 4, kapanan: 3, hedef: 10) as Any? ?? NSNull(),
                    SKP11KarneSunum.acikSirasi(n: nil, kapanan: 3, hedef: 10) as Any? ?? NSNull(),
                    SKP11KarneSunum.acikSirasi(n: 10, kapanan: 10, hedef: 10) as Any? ?? NSNull(),
                    SKP11KarneSunum.acikSirasi(n: 9, kapanan: 9, hedef: 10) as Any? ?? NSNull(),
                    SKP11KarneSunum.acikSirasi(n: 1e15, kapanan: 0, hedef: nil) as Any? ?? NSNull(),
                ]
                c["sure"] = [SKP11KarneSunum.gecenSaniye(girisMs: 0, simdiMs: 1e300), SKP11KarneSunum.gecenSaniye(girisMs: 5_000, simdiMs: 1_000),
                             SKP11KarneSunum.gecenSaniye(girisMs: 0, simdiMs: 12_999)]
            }
        }
        let veri = try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys])
        FileHandle.standardOutput.write(veri)
    }
}
