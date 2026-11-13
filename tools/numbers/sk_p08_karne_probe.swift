// sk_p08_karne_probe — `sk_p08_karne_guard`ın derlediği sınav (I-P08b). Nöbet değildir.
// Girdi: argv[1] fikstür (Server S-P08 çıktısı) · argv[2..3] EN/TR Localizable.strings.
// Çıktı: JSON — saf katmanın (`SKP08KarneSunum` · `SKCumleBicimi`) gerçek cevabı.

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

    /// [etiket, ekranda okunan bütün değer, rol, veri parçası] — `ek` görünümde ` · ` ile değere eklenir (Z1).
    static func satir(_ s: SKP08KarneSunum.Satir) -> [String] {
        [s.etiket, s.deger + (s.ek.map { " · " + $0 } ?? ""), s.rol.rawValue, s.ek ?? ""]
    }

    /// Cümle satırı uygulamanın `SKCumleSatiri.metin` döngüsüyle (`{{ad}}` → değer; `sure` → `SKM3Bicim.gecen`, uygulamayla aynı).
    static func cumle(_ satir: [String: Any], _ sablonlar: [String: String], _ d: SKParaDili) -> String? {
        guard let a = satir["anahtar"] as? String, var m = sablonlar[a] else { return nil }
        for (ad, v) in (satir["degerler"] as? [String: Any] ?? [:]) {
            let o = v as! [String: Any]
            let t = SKCumleBicimi.metin(tur: o["tur"] as! String, deger: ham(o["deger"] ?? NSNull()), ondalik: o["ondalik"] as? Int ?? 0,
                                        sinir: o["sinir"] as? String, dil: d, planAdi: { _ in nil }, sure: { SKM3Bicim.gecen($0 / 1000) })
            m = m.replacingOccurrences(of: "{{" + ad + "}}", with: t)
        }
        return m
    }

    static func main() throws {
        let f = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        var tablo: [String: [String: String]] = [:]
        for (d, i) in [("en", 2), ("tr", 3)] {
            tablo[d] = NSDictionary(contentsOfFile: CommandLine.arguments[i]) as? [String: String] ?? [:]
        }
        let fee = (f["sabitler"] as! [String: Any])["FEE"] as? Double
        let sablon = f["sonucCumleleri"] as! [String: [String: String]]
        var c: [String: Any] = [:]
        for d in ["en", "tr"] {
            let t = tablo[d] ?? [:]
            let soz = SKP08KarneSunum.Sozluk(dil: dil(d), t: { t[$0] ?? "?" + $1 })
            c["tekil_" + d] = (f["tekil"] as! [[String: Any]]).map { v -> Any in
                guard case .nesne(let s) = ham(v["sonuc"]!), let k = SKP08KarneSunum.kapanis(s, ucretOrani: fee, soz: soz),
                      case .nesne(let kr) = ham(v["karne"]!) else { return NSNull() }
                return [
                    "baslik": k.baslik, "sure": k.sure, "rozet": [k.rozet, k.rozetRolu.rawValue], "ozet": k.ozet,
                    "satirlar": k.satirlar.map(satir), "karne": SKP08KarneSunum.karne(kr, soz: soz).map(satir),
                    "cumle": (((v["karne"] as! [String: Any])["cumle"] as? [[String: Any]]) ?? []).map {
                        (cumle($0, sablon[d] ?? [:], dil(d)).map { $0 as Any }) ?? NSNull()
                    },
                ] as [String: Any]
            }
            if case .nesne(let ik) = ham(f["iflasKarne"]!) {
                c["iflas_" + d] = SKP08KarneSunum.karne(ik, soz: soz).map(satir)
            }
            c["eksik_" + d] = SKP08KarneSunum.kapanis(["kapanis": .metin("oyuncu")], ucretOrani: nil, soz: soz).map { k in
                ["sure": k.sure, "ozet": k.ozet, "satirlar": k.satirlar.map(satir)] as [String: Any]
            } ?? NSNull()
            c["bilinmeyen_" + d] = SKP08KarneSunum.kapanis(["kapanis": .metin("x")], ucretOrani: fee, soz: soz) == nil
            // X198: sıfır döküm satırı + eksik alanlı tasfiye (ilk 5 satır = döküm).
            let sifir: [String: SKHamJSON] = ["kapanis": .metin("tasfiye"), "brutP1x": .sayi(-9000), "cikisUcretiP1x": .sayi(0),
                                              "kalanBakimP1x": .sayi(0), "teminatP1x": .sayi(9000), "acilisUcretiP1x": .sayi(0)]
            c["sifirTasfiye_" + d] = SKP08KarneSunum.kapanis(sifir, ucretOrani: fee, soz: soz).map { Array($0.satirlar.prefix(5)).map(satir) } ?? NSNull()
            c["eksikTasfiye_" + d] = SKP08KarneSunum.kapanis(["kapanis": .metin("tasfiye")], ucretOrani: nil, soz: soz)
                .map { Array($0.satirlar.prefix(5)).map(satir) } ?? NSNull()
        }
        let veri = try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys])
        FileHandle.standardOutput.write(veri)
    }
}
