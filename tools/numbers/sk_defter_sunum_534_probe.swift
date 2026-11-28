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
        // #546: defter öğeleri — başlıkla aynı sayaç + ardışık «kaçırıldı · geçerli» tek grup; hata gruplanmaz; kayıt düşmez.
        func ogeKanon(_ o: SKDefterSunum.Oge) -> String {
            switch o {
            case .tur(let i, let n): return "T\(i)#\(n)"
            case .kacirilan(let ix): return "G" + ix.map(String.init).joined(separator: ",")
            }
        }
        let ogeVakalari: [(ad: String, girdi: [(sira: Int, durum: SKTrainTurDurumu)], bek: String, sayacli: Bool)] = [
            ("sayacsız (vitrin · P03 · P15) → numara sira, gruplama yok", [(5, .kapandi), (4, .void), (3, .kapandi), (2, .kacirildiGecerli)], "T0#5 T1#4 T2#3 T3#2", false),
            ("VOID var, kaçış yok → «2, 2, 1» (başlıkla aynı sayaç)", [(5, .kapandi), (4, .void), (3, .kapandi)], "T0#2 T1#2 T2#1", true),
            ("ilk kaçış eski numarayı DEĞİŞTİRMEZ", [(6, .kacirildiGecerli), (5, .kapandi), (4, .void), (3, .kapandi)], "G0 T1#2 T2#2 T3#1", true),
            ("P05 sefer: grup + hata ayrı + sayaç",
             [(140, .acik), (139, .kacirildiGecerli), (138, .kacirildiGecerli), (137, .kacirildiHata), (136, .kacirildiGecerli),
              (135, .kapandi), (134, .kapandi)], "T0#3 G1,2 T3#3 G4 T5#2 T6#1", true),
            ("yalnız geçerli kaçışlar tek grup", [(3, .kacirildiGecerli), (2, .kacirildiGecerli), (1, .kacirildiGecerli)], "G0,1,2", true),
            ("boş", [], "", true),
        ]
        for (k, bek) in [("cagri", false), ("ikili", false), ("tp-sl-tur", true)] {
            // kalıp adları Server sözleşmesinden değil, çözülebilen değerlerden: çözülmeyen atlanır
            if let kalip = SKTrainKalip(rawValue: k) { sayac += 1; if SKDefterSunum.sayacliMi(kalip) != bek { dusen += 1; print("D2 sayacliMi(\(k)) ≠ \(bek)") } }
        }
        let o0kalip = f.turlar[0].tur.kalip
        for v in ogeVakalari {
            sayac += 1
            let girdiler = v.girdi.map { SKDefterTurGirdisi(sira: $0.sira, sembol: "BTCUSDT", aralik: "15m", durum: $0.durum,
                                                            kalip: SKTrainKalip(rawValue: o0kalip)!, netP1x: nil, karar: [:], sonuc: nil) }
            let cikan = SKDefterSunum.ogeler(girdiler, sayacli: v.sayacli).map(ogeKanon).joined(separator: " ")
            // Değişmez: sayaçlı defterde en büyük numara = başlığın sayısı (`turSirasi`: KAPANDI + süren tur). Koşan tur hata/VOID
            // iken (en yeni sayılan satır) iki satır aynı «sonraki sayılan tur» numarasını taşır — kapsam notu, burada sınanmaz.
            if v.sayacli, let yeni = v.girdi.first(where: { $0.durum != .kacirildiGecerli }), yeni.durum == .acik || yeni.durum == .kapandi {
                let enBuyuk = SKDefterSunum.ogeler(girdiler, sayacli: true).compactMap { o -> Int? in if case .tur(_, let n) = o { return n } else { return nil } }.max() ?? 0
                let baslik = v.girdi.filter { $0.durum == .kapandi }.count + (v.girdi.contains { $0.durum == .acik || $0.durum == .bekliyor } ? 1 : 0)
                sayac += 1
                if enBuyuk != baslik { dusen += 1; print("D2 ogeler \(v.ad): başlık \(baslik) ≠ defterde en büyük numara \(enBuyuk)") }
            }
            if cikan != v.bek { dusen += 1; print("D2 ogeler \(v.ad): çıkan «\(cikan)» beklenen «\(v.bek)»") }
        }
        let grupVakalari: [(dil: SKParaDili, n: Int, bek: String)] = [
            (.en, 134, "134 missed · valid"), (.tr, 134, "134 kaçırıldı · geçerli"), (.en, 1, "1 missed · valid"), (.tr, 1, "1 kaçırıldı · geçerli"),
        ]
        for v in grupVakalari {
            sayac += 1
            let cikan = SKDefterSunum.kacirilanGrupMetni(adet: v.n, sozluk: s[v.dil]!)
            if cikan != v.bek { dusen += 1; print("D2 grup metni \(v.dil) \(v.n): çıkan «\(cikan)» beklenen «\(v.bek)»") }
        }
        if dusen == 0 { print("PROBE ✅ \(sayac) tur birebir") } else { print("PROBE 🔴 \(dusen)/\(sayac) tur düştü"); exit(1) }
    }
}
