// sk_p10_karne_probe — `sk_p10_karne_guard`ın derlediği sınav (I-P10b). Nöbet değildir.
// Girdi: argv[1] fikstür (Server S-P10-2 `ikiliEki.karne` çıktısı) · argv[2..3] EN/TR Localizable.strings · argv[4..5] EN/TR stringsdict.
// Çıktı: JSON — saf katmanın (`SKP10KarneSunum`) gerçek cevabı. Kilit saati UTC (sınav cihaz saatinden bağımsız).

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

    static func nesne(_ v: SKHamJSON?) -> [String: SKHamJSON] {
        if case .nesne(let o)? = v { return o }
        return [:]
    }

    static func hucre(_ h: SKP10KarneSunum.Hucre?) -> Any { h.map { [$0.metin, $0.rol.rawValue] as Any } ?? NSNull() }
    static func yaz(_ s: String?) -> Any { s.map { $0 as Any } ?? NSNull() }

    static func cevap(_ k: [String: SKHamJSON], _ soz: SKP10KarneSunum.Sozluk) -> [String: Any] {
        // `simdi` = durumun en son kilidi (o gün «bugün»; başka günün kilitleri gün + saatle — K24).
        let son = ((nesne(k["tur"])["tahminler"]).flatMap { v -> [Double]? in
            guard case .dizi(let a) = v else { return nil }
            return a.compactMap { x -> Double? in
                guard case .nesne(let o) = x, case .sayi(let m)? = o["kilitMs"] else { return nil }
                return m
            }
        } ?? []).max() ?? 0
        let a = SKP10KarneSunum.kare4(k, soz: soz, tz: TimeZone(identifier: "UTC")!, simdi: Date(timeIntervalSince1970: son / 1_000))
        let b = SKP10KarneSunum.kare5(k, soz: soz)
        return [
            "kare4": [
                "tablo": a.tablo.map { [$0.cift, $0.degerler.map(hucre)] as [Any] },
                "tabloBos": yaz(a.tabloBos), "turRozeti": a.turRozeti,
                "defter": a.defter.map { [$0.saat, $0.cift, hucre($0.deger), hucre($0.sonuc), $0.void] as [Any] },
                "defterBos": yaz(a.defterBos), "voidNotu": yaz(a.voidNotu),
                "isabetOrani": hucre(a.isabetOrani), "ortFark": hucre(a.ortFark), "void": hucre(a.void),
            ] as [String: Any],
            "kare5": [
                "bitti": b.bitti, "puanlanan": hucre(b.puanlanan), "isabet": hucre(b.isabet), "tembel": hucre(b.tembel),
                "ortFark": hucre(b.ortFark), "kisaUzaklik": hucre(b.kisaUzaklik), "kazandi": hucre(b.kazandi),
                "rozet": hucre(b.rozet), "satir": yaz(b.satir),
            ] as [String: Any],
            "tahminVar": SKP10KarneSunum.tahminVar(k),
        ]
    }

    static func main() throws {
        let f = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        var c: [String: Any] = [:]
        for (d, i) in [("en", 2), ("tr", 3)] {
            let t = NSDictionary(contentsOfFile: CommandLine.arguments[i]) as? [String: String] ?? [:]
            let sd = NSDictionary(contentsOfFile: CommandLine.arguments[i + 2]) as? [String: Any] ?? [:]
            // Anahtar yoksa: varsayılan boşsa anahtarın kendisi (`localizedString` davranışı), değilse «?» + varsayılan.
            // Çoğul: stringsdict'in `n` kuralı (one ↔ n == 1, değilse other) — `AppLocale.plural` yerine (sınav Foundation'la).
            let soz = SKP10KarneSunum.Sozluk(dil: d == "tr" ? .tr : .en, t: { t[$0] ?? ($1.isEmpty ? $0 : "?" + $1) }, cogul: { a, m, n in
                guard let e = sd[a] as? [String: Any], let v = e["n"] as? [String: Any],
                      let s = (n == 1 ? v["one"] : v["other"]) as? String ?? v["other"] as? String else { return "?" + a }
                return s.replacingOccurrences(of: "%1$@", with: m)
            })
            c[d] = (f["durumlar"] as! [[String: Any]]).map { v -> Any in
                guard case .nesne(let k) = ham(v["karne"]!) else { return NSNull() }
                var r = cevap(k, soz)
                r["ad"] = v["ad"] as! String
                return r
            }
            // K24: aynı defter ertesi gün okunursa her satır gün + saatle.
            if let v = (f["durumlar"] as! [[String: Any]]).first(where: { $0["ad"] as? String == "kazanan" }), case .nesne(let k) = ham(v["karne"]!) {
                let son = (k["tur"].map { Self.nesne($0)["tahminler"] } ?? nil).flatMap { x -> [Double]? in
                    guard case .dizi(let a)? = Optional(x) else { return nil }
                    return a.compactMap { y in if case .nesne(let o) = y, case .sayi(let m)? = o["kilitMs"] { return m } else { return nil } }
                }?.max() ?? 0
                c["ertesiGun_" + d] = SKP10KarneSunum.kare4(k, soz: soz, tz: TimeZone(identifier: "UTC")!,
                                                            simdi: Date(timeIntervalSince1970: son / 1_000 + 86_400)).defter.map(\.saat)
            }
            // K18 çoğul: boyu 1 → one, boyu 5 → other (gerçek stringsdict'ten).
            c["bos_" + d] = [1, 5].map { b -> Any in
                yaz(SKP10KarneSunum.kare5(["tur": .nesne(["olculen": .sayi(0), "boyu": .sayi(Double(b))])], soz: soz).satir)
            }
        }
        // Eksik / bozuk alan: sayı olmayan değer «—», tanınmayan rozet satırsız; uydurma yok.
        let soz = SKP10KarneSunum.Sozluk(dil: .en, t: { $1 }, cogul: { a, m, n in "\(a)|\(m)|\(n)" })
        let bozuk: [String: SKHamJSON] = [
            "tur": .nesne(["olculen": .metin("5"), "boyu": .sayi(5), "isabet": .sayi(2), "rozet": .metin("??"),
                           "tahminler": .dizi([.nesne(["n": .sayi(1), "kilitMs": .sayi(0), "a": .metin("BTC"), "b": .metin("ETH"),
                                                       "st": .metin("olculdu"), "tahmin": .metin("x"), "isabet": .metin("evet")]),
                                               .nesne(["n": .sayi(2), "a": .metin("BTC")])])]),
            "ders": .nesne(["tablo": .dizi([.nesne(["a": .metin("BTC"), "b": .metin("ETH"), "r15": .metin("0.9")]), .nesne(["a": .sayi(1)])]),
                            "isabetOrani": .metin("1"), "void": .yok]),
        ]
        c["bozuk"] = cevap(bozuk, soz)
        // K10: biten turda sayısı gelmeyen değer «—» soluk; oran var ama sayılardan biri yoksa yalnız yüzde.
        let eksik: [String: SKHamJSON] = [
            "tur": .nesne(["olculen": .sayi(5), "boyu": .sayi(5), "isabet": .sayi(2), "tembel": .sayi(1), "kazandi": .mantik(true)]),
            "ders": .nesne(["isabetOrani": .sayi(0.5), "tahminSayisi": .sayi(4), "isabet": .metin("2"), "void": .sayi(0)]),
        ]
        c["eksik"] = cevap(eksik, soz)
        let paydasiz: [String: SKHamJSON] = ["ders": .nesne(["isabetOrani": .sayi(0.25), "isabet": .sayi(1)])]
        c["paydasiz"] = cevap(paydasiz, soz)
        // Süre satırı: anahtar / şablon / sayı biri yoksa satır yok (katalogda varmış gibi bir sözlükle de sınanır).
        let sat: [String: SKHamJSON] = ["anahtar": .metin("train:p10.sure.kapandi"), "degerler": .nesne([
            "p1": .nesne(["tur": .metin("sayi"), "deger": .sayi(2), "ondalik": .sayi(0)]),
            "p2": .nesne(["tur": .metin("sayi"), "deger": .sayi(14), "ondalik": .sayi(0)])])]
        let katalog = SKP10KarneSunum.Sozluk(dil: .en, t: { $0 == "sk.train.p10.sure.kapandi" ? "Closed %@ · %@" : $1 }, cogul: { _, m, _ in m })
        let katalogYok = SKP10KarneSunum.Sozluk(dil: .en, t: { $1.isEmpty ? $0 : $1 }, cogul: { _, m, _ in m })
        c["sure"] = [
            "tam": yaz(SKP10KarneSunum.sureSatiri(sat, soz: katalog)),
            "katalogYok": yaz(SKP10KarneSunum.sureSatiri(sat, soz: katalogYok)),
            "anahtarBaska": yaz(SKP10KarneSunum.sureSatiri(["anahtar": .metin("train:p09.sure.kapandi"), "degerler": sat["degerler"]!], soz: katalog)),
            "sayiYok": yaz(SKP10KarneSunum.sureSatiri(["anahtar": .metin("train:p10.sure.kapandi"), "degerler": .nesne([:])], soz: katalog)),
        ]
        c["tahminVarNil"] = SKP10KarneSunum.tahminVar(nil)
        // K24: 2026-11-05 17:07 UTC kilidi — aynı gün yalnız saat; ertesi gün / önceki gün gün + saat (EN · TR).
        let kilit = 1793898420000.0
        let utc = TimeZone(identifier: "UTC")!
        let ayniGun = Date(timeIntervalSince1970: kilit / 1_000 + 3_600)
        let ertesi = Date(timeIntervalSince1970: kilit / 1_000 + 86_400)
        c["saat"] = [
            "bugun": SKP10KarneSunum.saatMetni(kilit, utc, dil: .en, simdi: ayniGun),
            "dunEn": SKP10KarneSunum.saatMetni(kilit, utc, dil: .en, simdi: ertesi),
            "dunTr": SKP10KarneSunum.saatMetni(kilit, utc, dil: .tr, simdi: ertesi),
            "yarinTr": SKP10KarneSunum.saatMetni(kilit + 86_400_000, utc, dil: .tr, simdi: ayniGun),
            "dilimIst": SKP10KarneSunum.saatMetni(kilit, TimeZone(identifier: "Europe/Istanbul")!, dil: .tr, simdi: ayniGun),
        ]
        c["defterGorunur"] = ["acik": SKP10KarneSunum.defterGorunur(seferAcik: true), "bitti": SKP10KarneSunum.defterGorunur(seferAcik: false)]
        // Sınır biçimleri (pilot `rS` · `dec` · `pc0`): sıfıra yuvarlanan işaretsiz, tam yarım sıfırdan uzağa.
        let ornek: [Double] = [0.004, -0.004, 0.005, -0.005, 0.125, -0.125, 1, -1, 0.995]
        c["bicim"] = ["en": ornek.map { SKP10KarneSunum.r($0, .en) }, "tr": ornek.map { SKP10KarneSunum.r($0, .tr) },
                      "ondalikTr": ornek.map { SKP10KarneSunum.ondalik($0, .tr) }]
        let out = try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys])
        FileHandle.standardOutput.write(out)
    }
}
