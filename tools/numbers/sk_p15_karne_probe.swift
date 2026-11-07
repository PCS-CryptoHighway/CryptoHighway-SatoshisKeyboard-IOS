// sk_p15_karne_probe — `sk_p15_karne_guard`ın derlediği sınav (I-P15b). Nöbet değildir.
// Girdi: argv[1] fikstür (Server S-P15-2 `sikismaEki.karne` → `sikismaKarnesi` + `p15Cumleleri` çıktısı) ·
// argv[2..3] EN/TR Localizable.strings.
// Çıktı: JSON — saf katmanın (`SKP15KarneSunum`) gerçek cevabı.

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

    static func hucre(_ h: SKP15KarneSunum.Hucre) -> Any { [h.metin, h.rol.rawValue] }
    static func satir(_ s: SKP15KarneSunum.Satir) -> Any { [s.etiket, s.deger.metin, s.deger.rol.rawValue] }

    static func cevap(_ k: SKP15KarneSunum.Kare) -> [String: Any] {
        [
            "akisBaslik": k.akisBaslik, "akisSutunlari": k.akisSutunlari, "akis": k.akisSatirlari.map { $0.map(hucre) },
            "secimBaslik": k.secimBaslik, "secimSutunlari": k.secimSutunlari, "secim": k.secimSatirlari.map { $0.map(hucre) },
            "ozet": k.ozet.map(satir), "dipnotlar": k.dipnotlar, "karneBaslik": k.karneBaslik, "uclu": k.uclu.map(satir),
            "turKarnesiBaslik": k.turKarnesiBaslik, "karne": k.karne.map(satir),
        ]
    }

    static func main() throws {
        let f = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        let oran = f["ucretOrani"] as? Double
        var c: [String: Any] = [:]
        for (d, i) in [("en", 2), ("tr", 3)] {
            let t = NSDictionary(contentsOfFile: CommandLine.arguments[i]) as? [String: String] ?? [:]
            // Anahtar yoksa «?» + varsayılan (sınav eksik anahtarı yakalar).
            let soz = SKDefterSozlugu(dil: d == "tr" ? .tr : .en, t: { t[$0] ?? "?" + $1 }, cogul: { a, _, _ in "?" + a },
                                      buyukHarf: { $0.uppercased(with: Locale(identifier: d)) })
            c[d] = (f["durumlar"] as! [[String: Any]]).map { v -> Any in
                let k = nesne(ham(v["karne"]!))
                let acik = v["durum"] as? String == "ACIK"
                var r = cevap(SKP15KarneSunum.kur(k, seferAcik: acik, ucretOrani: oran, voidSebepleri: v["voidSebepleri"] as? [String], soz: soz))
                // Sebep bilinmiyorsa (nil) VOID dipnotu yok — yanlış sebep söylenmez.
                r["dipnotSebepsiz"] = SKP15KarneSunum.kur(k, seferAcik: acik, ucretOrani: oran, voidSebepleri: nil, soz: soz).dipnotlar
                // X29 kare 5: aynı karne süren ve biten seferde (tur bitene dek «—»; sefer bitince ya da cümle gelince dolar).
                for (anahtar, sefer) in [("kare5Acik", true), ("kare5Kapali", false)] {
                    let x = SKP15KarneSunum.kur(k, seferAcik: sefer, ucretOrani: oran, soz: soz)
                    r[anahtar] = ["uclu": x.uclu.map(satir), "karne": x.karne.map(satir)]
                }
                r["ad"] = v["ad"] as! String
                r["bekleme"] = SKP15KarneSunum.bekleme(seferAcik: v["durum"] as? String == "ACIK", k, soz: soz).map { $0 as Any } ?? NSNull()
                // Sefer sürmüyorsa bekleme yok; aynı karne süren seferde de sınanır (bekleme kuralı ayrı).
                r["beklemeAcik"] = SKP15KarneSunum.bekleme(seferAcik: true, k, soz: soz).map { $0 as Any } ?? NSNull()
                // X27 okuma sınavı: «sayılan» sunucu alanından gelir (istemci saymaz) — alan 97'ye çevrilince 97 okunmalı;
                // X27 öncesi saklı karnede alan yoksa eski karne yedeği (GİT + TERS + GEÇ). Değerler sınav girdisidir.
                var kSunucu = k
                kSunucu["sayilan"] = .sayi(97)
                r["beklemeSunucu97"] = SKP15KarneSunum.bekleme(seferAcik: true, kSunucu, soz: soz).map { $0 as Any } ?? NSNull()
                var kEski = k
                kEski.removeValue(forKey: "sayilan")
                r["beklemeEski"] = SKP15KarneSunum.bekleme(seferAcik: true, kEski, soz: soz).map { $0 as Any } ?? NSNull()
                return r
            }
            if d == "en" {
                // Bozuk: alan eksik / metin sayı → karne çözülmez → her değer «—» (uydurma 0 yok).
                c["bozuk"] = cevap(SKP15KarneSunum.kur(["kirilim": .metin("x")], seferAcik: false, ucretOrani: nil, soz: soz))
                c["bozukBekleme"] = SKP15KarneSunum.bekleme(seferAcik: true, ["kirilim": .metin("x")], soz: soz).map { $0 as Any } ?? NSNull()
            }
        }
        let veri = try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys])
        FileHandle.standardOutput.write(veri)
    }
}
