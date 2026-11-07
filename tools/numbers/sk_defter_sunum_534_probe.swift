// sk_defter_sunum_534_probe.swift — iOS Blok 534-d6 (T) defter sunum katmanı DAVRANIŞ sınavı.
// `sk_defter_sunum_534_guard.py` bunu `SKDefterSunum.swift` + çekirdek (`SKSayi` · `SKSanalDolar` · `BuyukHarf` …) +
// dosyadan kesilen `SKHamJSON` · `SKM3Bicim` · `SKTrainTurDurumu` · `SKTrainKalip` ile swiftc'de derler; Server biçimli
// fikstürü (`sk_defter_sunum_534_fikstur.json`) GERÇEKTEN çözer ve `SKDefterSunum.tur` çıktısını elle yazılmış beklenen
// parça tablosuyla (pilot satır atfı) karşılaştırır. Sözlük uygulamadaki gibi `Localizable.strings` + stringsdict'ten
// (argv[2…5]); büyük harf `IngilizceSozler.buyut` + dilin yereli (uygulamada `.buyukHarf(.dil)` aynı işlev, yerel
// `UygulamaDili.yerel`). Satır başı yasa adıdır (D1 çözüm · D2 çıktı); çıkış 0 = her tur beklenenle birebir.
import Foundation

struct BParca: Decodable {
    let m: String
    let r: String
    let b: String?
    let n: Bool?
}

struct BSatir: Decodable {
    let sol: [BParca]?
    let sag: [BParca]?
    let etiket: String?
    let deger: String?
    let rol: String?
}

struct FTur: Decodable {
    let sira: Int
    let sembol: String
    let aralik: String
    let durum: String
    let kalip: String
    let netP1x: Int?
    /// X28: `TurDto.ucretP1x` (yoksa nil — eski girdiler).
    let ucretP1x: Int?
    let karar: [String: SKHamJSON]
    let sonuc: [String: SKHamJSON]?
}

struct Ornek: Decodable {
    let ad: String
    let dil: String
    let pilot: String
    let turSuresiMs: Double?
    let kararSuresiMs: Double?
    let tur: FTur
    let beklenen: [BSatir]
}

struct Fikstur: Decodable {
    let surum: Int
    let turlar: [Ornek]
}

/// `.strings` (OpenStep plist) → sözlük.
func stringsOku(_ yol: String) -> [String: String] {
    guard let d = FileManager.default.contents(atPath: yol),
          let p = try? PropertyListSerialization.propertyList(from: d, options: [], format: nil) as? [String: String] else { return [:] }
    return p
}

/// stringsdict → anahtar → (one, other); yalnız `%2$#@n@` biçimli tek değişkenli girdiler.
func stringsdictOku(_ yol: String) -> [String: (one: String, other: String)] {
    guard let d = NSDictionary(contentsOfFile: yol) as? [String: Any] else { return [:] }
    var out: [String: (String, String)] = [:]
    for (k, v) in d {
        guard let g = v as? [String: Any] else { continue }
        for (_, alt) in g {
            if let a = alt as? [String: Any], let one = a["one"] as? String, let other = a["other"] as? String {
                out[k] = (one, other)
            }
        }
    }
    return out
}

func sozluk(_ dil: SKParaDili, strings: [String: String], cogul: [String: (one: String, other: String)]) -> SKDefterSozlugu {
    let yerel = Locale(identifier: dil == .tr ? "tr" : "en")
    return SKDefterSozlugu(
        dil: dil,
        t: { anahtar, varsayilan in
            let v = strings[anahtar] ?? ""
            return v.isEmpty ? varsayilan : v
        },
        cogul: { anahtar, sayiMetni, n in
            guard let c = cogul[anahtar] else { return "<\(anahtar)>" }
            // CLDR: EN ve TR'de `one` yalnız n == 1 (TR one = other, «1 mum» · «7 mum»).
            return (n == 1 ? c.one : c.other).replacingOccurrences(of: "%1$@", with: sayiMetni)
        },
        buyukHarf: { IngilizceSozler.buyut($0, yerel: yerel) })
}

/// Çıktıyı ve beklentiyi aynı kanonik metne indirir: `S| a{govde,#} · b{etiket} || c{veri,#} · [D]{soluk}` · `K| etiket = deger {rol}`.
func kanon(_ p: SKDefterParca) -> String {
    (p.bicim == .rozet ? "[" + p.metin + "]" : p.metin) + "{" + p.rol.rawValue + (p.sayisal ? ",#" : "") + "}"
}
func kanon(_ s: SKDefterSatiri) -> String {
    switch s {
    case .sutunlar(let sol, let sag): return "S| " + sol.map(kanon).joined(separator: " · ") + " || " + sag.map(kanon).joined(separator: " · ")
    case .kotasyon(let e, let d, let r): return "K| " + e + " = " + d + " {" + r.rawValue + "}"
    }
}
func kanon(_ p: BParca) -> String {
    ((p.b ?? "yazi") == "rozet" ? "[" + p.m + "]" : p.m) + "{" + p.r + ((p.n ?? false) ? ",#" : "") + "}"
}
func kanon(_ s: BSatir) -> String {
    if let e = s.etiket { return "K| " + e + " = " + (s.deger ?? "") + " {" + (s.rol ?? "") + "}" }
    return "S| " + (s.sol ?? []).map(kanon).joined(separator: " · ") + " || " + (s.sag ?? []).map(kanon).joined(separator: " · ")
}

@main
struct Probe {
    static func main() throws {
        let a = CommandLine.arguments
        guard a.count >= 6 else { print("D1 argv: fikstür en.strings tr.strings en.stringsdict tr.stringsdict"); exit(2) }
        let f = try JSONDecoder().decode(Fikstur.self, from: Data(contentsOf: URL(fileURLWithPath: a[1])))
        let s: [SKParaDili: SKDefterSozlugu] = [
            .en: sozluk(.en, strings: stringsOku(a[2]), cogul: stringsdictOku(a[4])),
            .tr: sozluk(.tr, strings: stringsOku(a[3]), cogul: stringsdictOku(a[5])),
        ]
        var dusen = 0
        var sayac = 0
        for o in f.turlar {
            guard let durum = SKTrainTurDurumu(rawValue: o.tur.durum), let kalip = SKTrainKalip(rawValue: o.tur.kalip) else {
                print("D1 \(o.ad): durum/kalıp çözülmedi (\(o.tur.durum) · \(o.tur.kalip))"); dusen += 1; continue
            }
            let dil: SKParaDili = o.dil == "tr" ? .tr : .en
            let g = SKDefterTurGirdisi(sira: o.tur.sira, sembol: o.tur.sembol, aralik: o.tur.aralik, durum: durum, kalip: kalip,
                                       netP1x: o.tur.netP1x, ucretP1x: o.tur.ucretP1x, karar: o.tur.karar, sonuc: o.tur.sonuc)
            let cikan = SKDefterSunum.tur(g, turSuresiMs: o.turSuresiMs, kararSuresiMs: o.kararSuresiMs, sozluk: s[dil]!).map(kanon)
            let bek = o.beklenen.map(kanon)
            sayac += 1
            if cikan != bek {
                dusen += 1
                print("D2 \(o.ad) (\(o.pilot)):")
                for i in 0..<max(cikan.count, bek.count) {
                    let c = i < cikan.count ? cikan[i] : "<yok>"
                    let b = i < bek.count ? bek[i] : "<yok>"
                    if c != b { print("D2   satır \(i + 1)\n D2     çıkan:    \(c)\n D2     beklenen: \(b)") }
                }
            }
        }
        if dusen == 0 { print("PROBE ✅ \(sayac) tur birebir") } else { print("PROBE 🔴 \(dusen)/\(sayac) tur düştü"); exit(1) }
    }
}
