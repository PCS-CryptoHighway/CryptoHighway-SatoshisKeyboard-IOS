// sk_p12_karne_probe — `sk_p12_karne_guard`ın derlediği sınav (I-P12b). Nöbet değildir.
// Girdi: argv[1] fikstür (Server S-P12-2 `tpSlEki.karne` → `p12Karne` + `p12Cumleleri` çıktısı + açık tur görünür durumu) ·
// argv[2..3] EN/TR Localizable.strings · argv[4..5] EN/TR stringsdict · argv[6] Server ayna alanları (virgüllü).
// Çıktı: JSON — saf katmanın (`SKP12KarneSunum`) ve öğretmen cümlesinin (`SKCumleSatiri.metin`, katalog çoğulu) gerçek cevabı.

import Foundation

/// Kesimdeki `SKCumleSatiri` uzantısının istediği yüzey (uygulama sözlüğü burada yok; katalog probe'un kapanışından gelir).
enum AppLocale {
    static var paraDili: SKParaDili { .en }
    static var code: String { "en" }
    static func t(_ k: String) -> String { k }
    static func cogul(tablo: String?, _ k: String, _ a: [CVarArg]) -> String { k }
}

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

    static func hucre(_ h: SKP12KarneSunum.Hucre) -> Any { [h.metin, h.rol.rawValue] }
    static func yaz(_ s: String?) -> Any { s.map { $0 as Any } ?? NSNull() }

    static func cevap(_ a: SKP12KarneSunum.Ayna, _ d: SKP12KarneSunum.Defter) -> [String: Any] {
        [
            "rozet": a.rozet, "tutmaKazanc": hucre(a.tutmaKazanc), "tutmaKayip": hucre(a.tutmaKayip),
            "kazancSayisi": a.kazancSayisi, "kayipSayisi": a.kayipSayisi,
            "cubuk": [(a.cubukKazanc * 1000).rounded() / 1000, (a.cubukKayip * 1000).rounded() / 1000],
            "oran": hucre(a.oran), "elle": hucre(a.elle), "elleKazancTp": hucre(a.elleKazancTp), "elleKayipSl": hucre(a.elleKayipSl),
            "net": hucre(a.net), "ucretEtiketi": a.ucretEtiketi, "ucret": hucre(a.ucret),
            "defter": d.satirlar.map { s in s.hucreler.map(hucre) },
            "acikSatir": d.satirlar.firstIndex(where: \.acik).map { $0 + 1 } as Any? ?? NSNull(),
            "altSatir": yaz(d.altSatir),
        ]
    }

    static func main() throws {
        let f = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        let g = nesne(ham(f["acikGorunur"]!))
        let giris: Double = { if case .sayi(let x)? = g["girisMs"] { return x }; return 0 }()
        let simdi = giris + 3_720_000
        var c: [String: Any] = [:]
        for (d, i) in [("en", 2), ("tr", 3)] {
            let t = NSDictionary(contentsOfFile: CommandLine.arguments[i]) as? [String: String] ?? [:]
            let sd = NSDictionary(contentsOfFile: CommandLine.arguments[i + 2]) as? [String: Any] ?? [:]
            let pd: SKParaDili = d == "tr" ? .tr : .en
            let birim: (String, Int) -> String? = { a, n in
                guard let e = sd[a] as? [String: Any], let v = e["n"] as? [String: Any] else { return nil }
                return (n == 1 ? v["one"] : v["other"]) as? String ?? v["other"] as? String
            }
            // Anahtar yoksa «?» + varsayılan (sınav eksik anahtarı yakalar). Çoğul: stringsdict `n` (one ↔ n == 1).
            let soz = SKP12KarneSunum.Sozluk(dil: pd, t: { t[$0] ?? "?" + $1 }, cogul: { a, m, n in
                guard let s = birim(a, n) else { return "?" + a }
                return m.enumerated().reduce(s) { $0.replacingOccurrences(of: "%\($1.offset + 1)$@", with: $1.element) }
            })
            c[d] = (f["durumlar"] as! [[String: Any]]).map { v -> Any in
                let k = nesne(ham(v["karne"]!))
                let ac = v["durum"] as? String == "ACIK"
                let ayna = SKP12KarneSunum.ayna(k, hedef: 10, ucretOrani: 0.001, soz: soz)
                let defter = SKP12KarneSunum.defter(k, hedef: 10, acikGirisMs: ac ? giris : nil, acikVar: ac, simdiMs: simdi, soz: soz)
                var r = cevap(ayna, defter)
                r["ad"] = v["ad"] as! String
                let n: Int = { if case .sayi(let x)? = k["n"] { return Int(x) }; return 0 }()
                r["bekleme"] = yaz(SKP12KarneSunum.bekleme(seferAcik: ac, karne: k, bitenTur: n, hedef: 10, soz: soz))
                // Öğretmen cümlesinin katalog satırları (`train:`) — uygulamanın `metin`i; katalog bu dilin tablosu. Çoğul
                // anahtarda (stringsdict'te) son argüman sayı olmalı (`metin` p1'in ham değerini ekler); değilse «?çoğul».
                var katalogSatiri: [Any] = []
                if case .dizi(let cl)? = k["cumle"] {
                    for x in cl {
                        guard let s = SKCumleSatiri(x), s.katalogAnahtari != nil else { continue }
                        let m = s.metin([:], dil: pd, katalog: { a, args in
                            if sd[a] != nil {
                                guard let n = args.last as? Int, let b = birim(a, n) else { return "?çoğul" }
                                return args.dropLast().enumerated().reduce(b) { $0.replacingOccurrences(of: "%\($1.offset + 1)$@", with: "\($1.element)") }
                            }
                            return t[a].map { TurkceSayiEki.bicimle($0, args, dil: d) }
                        })
                        katalogSatiri.append(yaz(m))
                    }
                }
                r["katalog"] = katalogSatiri
                // PROGRESS kartı: aynı karnenin Server `KayipAynasiDtoSemasi` alt kümesi (argv[6] alan listesi; `hwN`/`hlN` YOK) →
                // aynı saf fonksiyon. Nöbet bunun tam karneyle aynı ayna satırlarını verdiğini sınar (tek bileşen, tek kural).
                let alanlar = Set(CommandLine.arguments[6].split(separator: ",").map(String.init))
                let alt = k.filter { alanlar.contains($0.key) }
                let pa = SKP12KarneSunum.ayna(alt, hedef: 10, ucretOrani: 0.001, soz: soz)
                r["progress"] = cevap(pa, SKP12KarneSunum.Defter(satirlar: [], altSatir: nil))
                return r
            }
            if d == "en" {
                // Bozuk: alanlar metin / eksik / dev `i` / tanınmayan res ve sonra; hedef yok; dev hedef.
                let bozuk: [String: SKHamJSON] = ["n": .metin("x"), "turlar": .dizi([
                    .nesne(["i": .sayi(1), "res": .metin("BE"), "sureS": .metin("a"), "netP1x": .yok]),
                    .nesne(["i": .sayi(2), "res": .metin("HAND"), "sureS": .sayi(61), "netP1x": .sayi(0), "sonra": .metin("XX")]),
                    .nesne(["i": .sayi(1e12), "res": .metin("TP")]), .nesne(["i": .sayi(2.5), "res": .metin("TP")])])]
                c["bozuk"] = cevap(SKP12KarneSunum.ayna(bozuk, hedef: 10, ucretOrani: nil, soz: soz),
                                   SKP12KarneSunum.defter(bozuk, hedef: 10, acikGirisMs: giris, acikVar: true, simdiMs: simdi, soz: soz))
                let iki: [String: SKHamJSON] = ["n": .sayi(2), "turlar": .dizi([.nesne(["i": .sayi(1)]), .nesne(["i": .sayi(2)])])]
                c["hedefsiz"] = cevap(SKP12KarneSunum.ayna(iki, hedef: nil, ucretOrani: 0.001, soz: soz),
                                      SKP12KarneSunum.defter(iki, hedef: nil, acikGirisMs: giris, acikVar: true, simdiMs: simdi, soz: soz))
                // X198: kesirli ortalama P1X — basılan «$0.00» soluk, «-$0.01» zarar.
                let kes = SKP12KarneSunum.ayna(["n": .sayi(1), "ucretP1x": .sayi(0.4), "netP1x": .sayi(-0.4)], hedef: 10, ucretOrani: 0.001, soz: soz)
                let kes2 = SKP12KarneSunum.ayna(["n": .sayi(1), "ucretP1x": .sayi(0.6)], hedef: 10, ucretOrani: 0.001, soz: soz)
                c["kesirli"] = [hucre(kes.ucret), hucre(kes.net), hucre(kes2.ucret)]
                c["devHedef"] = SKP12KarneSunum.defter(["n": .sayi(0)], hedef: 1_000_000, acikGirisMs: nil, acikVar: false, simdiMs: simdi, soz: soz).satirlar.count
                c["girissizAcik"] = SKP12KarneSunum.defter(["n": .sayi(0)], hedef: 10, acikGirisMs: nil, acikVar: true, simdiMs: simdi, soz: soz).satirlar[0].hucreler.map(hucre)
                c["sira"] = [
                    SKP12KarneSunum.acikSirasi(n: 4, kapanan: 3, hedef: 10) as Any? ?? NSNull(),
                    SKP12KarneSunum.acikSirasi(n: nil, kapanan: 3, hedef: 10) as Any? ?? NSNull(),
                    SKP12KarneSunum.acikSirasi(n: 10, kapanan: 10, hedef: 10) as Any? ?? NSNull(),
                    SKP12KarneSunum.acikSirasi(n: 9, kapanan: 9, hedef: 10) as Any? ?? NSNull(),
                    SKP12KarneSunum.acikSirasi(n: 1e15, kapanan: 0, hedef: nil) as Any? ?? NSNull(),
                ]
                c["sure"] = [SKP12KarneSunum.gecenSaniye(girisMs: 0, simdiMs: 1e300), SKP12KarneSunum.gecenSaniye(girisMs: 5_000, simdiMs: 1_000),
                             SKP12KarneSunum.gecenSaniye(girisMs: 0, simdiMs: 12_999)]
                c["tutmaUc"] = [SKP12KarneSunum.sure(ms: 1e300), SKP12KarneSunum.sure(ms: -5), SKP12KarneSunum.sure(ms: 59_999)]
            }
        }
        let veri = try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys])
        FileHandle.standardOutput.write(veri)
    }
}
