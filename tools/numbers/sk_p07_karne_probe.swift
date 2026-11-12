// sk_p07_karne_probe — `sk_p07_karne_guard`ın derlediği sınav (I-P07b). Nöbet değildir.
// Girdi: argv[1] fikstür (Server S-P07 çıktısı) · argv[2] bicim vektörleri JSON · argv[3..4] EN/TR Localizable.strings · argv[5..6] EN/TR Localizable.stringsdict.
// Çıktı: JSON — saf katmanın (`SKP07KarneSunum` · `SKCumleBicimi` · `SKDefterSunum.sembolMetni`) gerçek cevabı.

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

    static func dil(_ s: String) -> SKParaDili { s == "tr" ? .tr : .en }

    static func satir(_ s: SKP07KarneSunum.Satir) -> [String: Any] {
        ["etiket": s.etiket, "metin": s.deger.map(\.metin).joined(), "roller": s.deger.map(\.rol.rawValue)]
    }

    /// Cümle satırını dersin şablonuyla doldurur — uygulamanın `SKCumleSatiri.metin` döngüsüyle aynı (`{{ad}}` → değer).
    static func cumle(_ satir: [String: Any], _ sablonlar: [String: String], _ d: SKParaDili) -> String? {
        guard let a = satir["anahtar"] as? String, var m = sablonlar[a] else { return nil }
        for (ad, v) in (satir["degerler"] as? [String: Any] ?? [:]) {
            let o = v as! [String: Any]
            let t = SKCumleBicimi.metin(tur: o["tur"] as! String, deger: ham(o["deger"] ?? NSNull()), ondalik: o["ondalik"] as? Int ?? 0,
                                        sinir: o["sinir"] as? String, dil: d, planAdi: { _ in nil }, sure: { _ in "?" })
            m = m.replacingOccurrences(of: "{{" + ad + "}}", with: t)
        }
        return m
    }

    static func main() throws {
        let f = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        let bv = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[2]))) as! [[Any]]
        var tablo: [String: [String: String]] = [:]
        for (d, i) in [("en", 3), ("tr", 4)] {
            tablo[d] = NSDictionary(contentsOfFile: CommandLine.arguments[i]) as? [String: String] ?? [:]
        }
        let sab = f["sabitler"] as! [String: Any]
        let merdiven = SKP07KarneSunum.merdiven(ham(sab["MERDIVEN"]!))
        let sablon = f["sonucCumleleri"] as! [String: [String: String]]
        var c: [String: Any] = [:]
        var turlar: [String: Any] = [:]
        for d in ["en", "tr"] {
            let t = tablo[d] ?? [:]
            let sd = NSDictionary(contentsOfFile: CommandLine.arguments[d == "en" ? 5 : 6]) as? [String: Any] ?? [:]
            let soz = SKP07KarneSunum.Sozluk(dil: dil(d), t: { t[$0] ?? "?" + $1 }, cogul: { a, m, n in
                guard let e = sd[a] as? [String: Any], let v = e["n"] as? [String: Any],
                      let s = (n == 1 ? v["one"] : v["other"]) as? String ?? v["other"] as? String else { return "?" + a }
                return s.replacingOccurrences(of: "%1$@", with: m)
            })
            turlar[d] = (f["turlar"] as! [[String: Any]]).map { v -> Any in
                guard case .nesne(let s) = ham(v["sonuc"]!),
                      let r = SKP07KarneSunum.tur(s, sira: v["sira"] as! Int, sembol: v["sembol"] as! String, hedefTur: sab["TUR"] as? Int,
                                                  seferPuanlari: [(v["sonuc"] as! [String: Any])["puan"] as! Double],
                                                  kaymaTaban: sab["KAYMA_TABAN"] as? Double, kilitSn: sab["KILIT_SN"] as? Double,
                                                  merdiven: merdiven, saatDilimi: TimeZone(identifier: "UTC")!, soz: soz) else { return NSNull() }
                return [
                    "baslik": r.baslik, "dolum": r.dolum, "kilit": r.kilit, "tamam": r.tamam,
                    "olcek": r.olcek.map { [$0.metin, $0.konum] as [Any] },
                    "ozet": r.ozet.map(satir),
                    "pariteler": r.pariteler.map { p -> [String: Any] in
                        ["sembol": p.sembol, "makas": p.makas ?? NSNull(), "puan": [p.puan.metin, p.puan.rol.rawValue],
                         "satirlar": p.satirlar.map(satir), "iz": p.iz.map { [$0.tahmin, $0.gercek] } ?? NSNull()]
                    },
                    "cumle": ((v["cumle"] as? [[String: Any]]) ?? []).map { (cumle($0, sablon[d] ?? [:], dil(d)).map { $0 as Any } ?? NSNull()) },
                ] as [String: Any]
            }
            guard case .nesne(let k) = ham(f["karne"]!) else { continue }
            c["karne_" + d] = SKP07KarneSunum.karne(k, soz: soz).map(satir)
            c["karneCumle_" + d] = ((f["karne"] as! [String: Any])["cumle"] as? [[String: Any]] ?? []).map { (cumle($0, sablon[d] ?? [:], dil(d)).map { $0 as Any } ?? NSNull()) }
        }
        c["turlar"] = turlar
        c["bicim"] = bv.map { v -> String in
            let d = v[4] as! String
            // X63: `train:` anahtarı → gerçek katalog (`sk.train.*`); uygulamanın `SKCumleSatiri.etiketAdi` eşi.
            let etiketAdi: (String) -> String? = { a in
                guard a.hasPrefix("train:") else { return nil }
                return tablo[d]?["sk.train." + a.dropFirst("train:".count)]
            }
            return SKCumleBicimi.metin(tur: v[0] as! String, deger: ham(v[1]), ondalik: v[2] as! Int, sinir: v[3] as? String,
                                       onEtiket: v.count > 5 ? v[5] as? String : nil, dil: dil(d),
                                       planAdi: { $0 == "now" ? "ALL NOW" : nil }, sure: { _ in "?" }, etiketAdi: etiketAdi)
        }
        let likidite = SKDefterTurGirdisi(sira: 1, sembol: "BTCUSDT,QUICKUSDT,ATOMUSDT", aralik: "-", durum: .kapandi, kalip: .likidite,
                                          netP1x: -5220, karar: [:], sonuc: nil)
        let tpsl = SKDefterTurGirdisi(sira: 1, sembol: "BTCUSDT", aralik: "1h", durum: .kapandi, kalip: .tpSlTur, netP1x: 100, karar: [:], sonuc: nil)
        c["defter"] = [SKDefterSunum.sembolMetni(likidite, dil: .en), SKDefterSunum.sembolMetni(tpsl, dil: .en), SKDefterSunum.sembolMetni(tpsl, dil: .tr)]
        // X133-b: tur etiketi (şerit + defter tek kaynak) — kısa ad, yer tutucu aralık düşer, P17 aralıksız; boş → «∅».
        c["etiket"] = [
            SKDefterSunum.etiket(kalip: .akis, sembol: "BTCUSDT", aralik: "-", dil: .en),
            SKDefterSunum.etiket(kalip: .kabulRet, sembol: "BTCUSDT", aralik: "1m", dil: .en),
            SKDefterSunum.etiket(kalip: .itki, sembol: "ETHUSDT", aralik: "15m", dil: .tr),
            SKDefterSunum.etiket(kalip: .tpSlTur, sembol: "SOLUSDT", aralik: "", dil: .en),
            SKDefterSunum.etiket(kalip: .tpSlTur, sembol: "", aralik: "-", dil: .en),
            SKDefterSunum.etiket(kalip: .bolge, sembol: "USDT", aralik: "5m", dil: .en),
        ].map { $0 ?? "∅" }
        let veri = try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys])
        FileHandle.standardOutput.write(veri)
    }
}
