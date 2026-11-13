// sk_p05_sunum_546_probe — `sk_p05_sunum_546_guard`ın derlediği sınav (Brif 546). Nöbet değildir.
// Girdi (argv[1]): JSON { olcer, rozet, tus, canliIz, statikIz, replay, cizgi, cikis, konum, not } (vakalar nöbette).
// Çıktı: JSON — saf katmanın (`SKP05Sunum`) gerçek cevabı. Karşılaştırma nöbette (beklenen tablo elle).

import Foundation

@main
struct Probe {
    static func n(_ v: Any?) -> Double? { v as? Double }
    static func yuvarla(_ x: Double) -> Double { (x * 10_000).rounded() / 10_000 }
    static func j(_ x: Double?) -> Any { x.map { yuvarla($0) as Any } ?? NSNull() }

    static func iz(_ i: SKP05Sunum.Iz?) -> Any {
        guard let i else { return NSNull() }
        return ["dolgu": j(i.dolgu), "isaretler": i.isaretler.map { m -> [Any] in
            let e: Any
            switch m.etiket {
            case .yok: e = "yok"
            case .atr(let a): e = ["atr", yuvarla(a)]
            case .yuzde(let p): e = ["yuzde", yuvarla(p)]
            }
            return [m.tur.rawValue, yuvarla(m.konum), e, m.rol.rawValue]
        }] as [String: Any]
    }

    static func rozet(_ r: SKP05Sunum.Rozet) -> [Any] {
        switch r {
        case .yok: return ["yok", r.rol.rawValue]
        case .cevrimdisi: return ["cevrimdisi", r.rol.rawValue]
        case .sakin: return ["sakin", r.rol.rawValue]
        case .hareket(let l, let s): return ["hareket", l, s, r.rol.rawValue]
        case .islemde: return ["islemde", r.rol.rawValue]
        case .birakildi: return ["birakildi", r.rol.rawValue]
        }
    }

    static func tus(_ t: SKP05Sunum.Tus?) -> Any {
        switch t {
        case nil: return NSNull()
        case .karar?: return ["karar"]
        case .cevrimdisi?: return ["cevrimdisi"]
        case .hareketBekleniyor?: return ["hareketBekleniyor"]
        case .bitis(let ms)?: return ["bitis", j(ms)]
        case .geriGosterim(let ms)?: return ["geriGosterim", j(ms)]
        }
    }

    static func main() throws {
        let g = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! [String: Any]
        var c: [String: Any] = [:]
        c["esik"] = yuvarla(SKP05Sunum.esikIsareti)
        c["olcer"] = (g["olcer"] as! [[String: Any]]).map { v -> Any in
            let satirlar = (v["satirlar"] as? [[Any]])?.map { s in
                (sembol: s[0] as! String, hareketAtr: s[1] as! Double, oran: s[2] as! Double, esikteMi: s[3] as! Bool, ust: s[4] as! Bool)
            }
            return SKP05Sunum.olcerler(semboller: v["semboller"] as! [String], satirlar: satirlar).map {
                [$0.sembol, j($0.dolgu), $0.rol.rawValue, j($0.hareketAtr), $0.ust] as [Any]
            }
        }
        c["rozet"] = (g["rozet"] as! [[String: Any]]).map { v -> Any in
            let faz = SKP05Sunum.faz(v["faz"] as? String)
            let cd = SKP05Sunum.cevrimdisi(faz: faz, olcerVar: v["olcer"] as! Bool, canliVar: v["canli"] as! Bool)
            return rozet(SKP05Sunum.rozet(seferAcik: v["acik"] as! Bool, faz: faz, cevrimdisi: cd,
                                          long: v["long"] as! Bool, sembol: v["sembol"] as! String))
        }
        c["tus"] = (g["tus"] as! [[String: Any]]).map { v -> Any in
            let faz = SKP05Sunum.faz(v["faz"] as? String)
            let cd = SKP05Sunum.cevrimdisi(faz: faz, olcerVar: v["olcer"] as! Bool, canliVar: v["canli"] as! Bool)
            return tus(SKP05Sunum.tus(seferAcik: v["acik"] as! Bool, faz: faz, cevrimdisi: cd, bitisMs: n(v["bitisMs"])))
        }
        c["canliIz"] = (g["canliIz"] as! [[String: Any]]).map { v -> Any in
            iz(SKP05Sunum.canliIz(long: v["long"] as! Bool, origin: v["origin"] as! Double, flagP: v["flagP"] as! Double,
                                  simdi: n(v["simdi"]), decP: n(v["decP"]), enIyiP: n(v["enIyiP"]), isaretteAtr: n(v["isaretteAtr"]), simdiAtr: n(v["simdiAtr"])))
        }
        c["statikIz"] = (g["statikIz"] as! [[String: Any]]).map { v -> Any in
            iz(SKP05Sunum.statikIz(pct: n(v["pct"]), flagPct: n(v["flagPct"])))
        }
        c["replay"] = (g["replay"] as! [[Double]]).map { v -> Any in
            guard let r = SKP05Sunum.replayIstegi(originT: v[0], exitT: v[1], aralikMs: v[2], simdiMs: v[3]) else { return NSNull() }
            return [r.baslangicMs, r.limit]
        }
        c["mumu"] = (g["mumu"] as! [[Double]]).map { SKP05Sunum.replayMumu(acilisMs: $0[0], exitT: $0[1]) }
        c["cizgi"] = (g["cizgi"] as! [[String: Any]]).map { v -> Any in
            SKP05Sunum.replayCizgileri(mode: v["mode"] as! String, origin: v["origin"] as! Double, decP: n(v["decP"]), tp: n(v["tp"]))
                .map { [$0.baslik.rawValue, yuvarla($0.fiyat), $0.rol.rawValue, $0.stil] as [Any] }
        }
        c["cikis"] = (g["cikis"] as! [[Any]]).map { v -> String in
            SKP05Sunum.cikisRolu(mode: v[0] as! String, netYon: (v[1] as? Double).map { Int($0) }).rawValue
        }
        c["konum"] = (g["konum"] as! [[String: Any]]).map { v -> Any in
            j(SKP05Sunum.mumKonumu(v["t"] as! Double, acilislarMs: v["acilislar"] as! [Double], aralikMs: v["aralik"] as! Double))
        }
        c["not"] = (g["not"] as! [[Any]]).map { v -> Any in
            SKP05Sunum.replayNotu(bos: v[0] as! Bool, durum: (v[1] as? Double).map { Int($0) }).map { "\($0)" as Any } ?? NSNull()
        }
        let veri = try JSONSerialization.data(withJSONObject: c, options: [.sortedKeys])
        FileHandle.standardOutput.write(veri)
    }
}
