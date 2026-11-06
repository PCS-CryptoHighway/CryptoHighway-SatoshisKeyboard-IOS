// sk_train_bolge_536i_probe.swift — iOS Blok 536-i (Server KARAR 140 aynası) P04 bölge VOID DAVRANIŞ sınavı.
// `sk_train_bolge_536i_guard.py` bunu `SKDefterSunum.swift` + `SKTrainRolSunum.swift` + `SKBolgeSunum.swift` +
// `TurkceSayiEki.swift` + çekirdek + dosyadan KESİLEN `SKTrainBolgeGorunurDurumu` · `SKCumleSatiri` (+ `metin`/`bicim`)
// ile swiftc'de derler. Server biçimli fikstürü (`sk_train_bolge_536i_fikstur.json`) GERÇEKTEN çözer: void bölge
// düşmez, olay cümlesi uygulamanın `Localizable.strings`inden (argv[2] EN · argv[3] TR) kurulur ve elle yazılmış
// beklenen cümleyle birebir karşılaştırılır; durum sözü/rolü elle yazılmış tabloyla. Satır başı yasa adıdır
// (D1 durum tablosu · D2 çözüm · D3 cümle · D4 karşı örnek); çıkış 0 = hepsi birebir.
import Foundation

enum AppLocale {
    static var paraDili: SKParaDili { .en }
    static var code: String { "en" }
    static func t(_ k: String) -> String { k }
    /// I-P12a-1b: `katalogdan`ın çoğul dalı derlensin diye (bu probe katalogu kendi kapanışıyla verir; çağrılmaz).
    static func cogul(tablo: String?, _ k: String, _ a: [CVarArg]) -> String { k }
}

struct Ornek: Decodable {
    struct Beklenen: Decodable {
        let st: [String]
        let en: [String?]
        let tr: [String?]
    }
    let ad: String
    let gorunur: [String: SKHamJSON]
    let beklenen: Beklenen
}

struct KarsiOrnek: Decodable {
    let ad: String
    let olay: SKHamJSON
    let sablonEkle: [String: String]?
    let sablonSil: Bool?
}

struct Fikstur: Decodable {
    let surum: Int
    let sablonlar: [String: [String: String]]
    let ornekler: [Ornek]
    let karsiOrnekler: [KarsiOrnek]
}

func stringsOku(_ yol: String) -> [String: String] {
    guard let d = FileManager.default.contents(atPath: yol),
          let p = try? PropertyListSerialization.propertyList(from: d, options: [], format: nil) as? [String: String] else { return [:] }
    return p
}

@main
struct Probe {
    static func main() {
        let a = CommandLine.arguments
        guard a.count >= 4, let veri = FileManager.default.contents(atPath: a[1]),
              let f = try? JSONDecoder().decode(Fikstur.self, from: veri) else {
            print("D2 fikstür okunamadı"); exit(2)
        }
        let tablo = ["en": stringsOku(a[2]), "tr": stringsOku(a[3])]
        guard (tablo["en"]?.count ?? 0) > 1000, (tablo["tr"]?.count ?? 0) > 1000 else { print("D3 katalog okunamadı"); exit(2) }
        var hata = 0
        func kirmizi(_ s: String) { print(s); hata += 1 }

        // D1 · durum sözü ve rolü — ELLE (Server BOLGE_DURUMLARI sırası; VOID = turun VOID rozetiyle aynı rol).
        let beklenenSoz: [String: (String, String)] = [
            "wait": ("sk.train.durum.bekliyor", "WAITING"), "eval": ("sk.train.p04.durum.eval", "SCORING"),
            "held": ("sk.train.p03.tuttu", "HELD"), "broken": ("sk.train.p04.durum.broken", "BROKEN"),
            "flat": ("sk.train.p04.durum.flat", "NO REACTION"), "expired": ("sk.train.p04.durum.expired", "NOT TESTED"),
            "void": ("sk.train.p04.durum.void", "VOID · NO DATA"),
        ]
        let beklenenRol = ["wait": "soluk", "eval": "amber", "held": "veri", "broken": "zarar", "flat": "soluk",
                           "expired": "soluk", "void": "soluk"]
        if SKTrainBolgeDurumu.allCases.map(\.rawValue) != ["wait", "eval", "held", "broken", "flat", "expired", "void"] {
            kirmizi("D1 durum kodları Server sırası değil: \(SKTrainBolgeDurumu.allCases.map(\.rawValue))")
        }
        for d in SKTrainBolgeDurumu.allCases {
            let s = d.metinAnahtari
            if let b = beklenenSoz[d.rawValue], b != s { kirmizi("D1 \(d.rawValue) sözü \(s) ≠ \(b)") }
            if d.rol.rawValue != beklenenRol[d.rawValue] { kirmizi("D1 \(d.rawValue) rolü \(d.rol.rawValue) ≠ \(beklenenRol[d.rawValue] ?? "?")") }
            for dil in ["en", "tr"] where tablo[dil]?[s.0] == nil { kirmizi("D1 \(d.rawValue) sözü `\(s.0)` \(dil) katalogda yok") }
        }
        if SKTrainBolgeDurumu.void.rol != SKDefterSunum.durumRolu(.void) { kirmizi("D1 bölge VOID rolü turun VOID rolünden ayrı") }
        if SKTrainBolgeDurumu.void.aktif { kirmizi("D1 void aktif sayıldı (grafikte bant çizilir)") }

        // D2 · D3 · fikstür çözümü + olay cümlesi.
        var cumle = 0
        for o in f.ornekler {
            guard let g = SKTrainBolgeGorunurDurumu(o.gorunur) else { kirmizi("D2 \(o.ad): görünür durum çözülmedi"); continue }
            let st = g.bolgeler.map(\.st.rawValue)
            if st != o.beklenen.st { kirmizi("D2 \(o.ad): durumlar \(st) ≠ \(o.beklenen.st) (bölge düştü)"); continue }
            for (dil, beklenen) in [("en", o.beklenen.en), ("tr", o.beklenen.tr)] {
                let pd: SKParaDili = dil == "tr" ? .tr : .en
                let kat = tablo[dil] ?? [:]
                for (i, z) in g.bolgeler.enumerated() {
                    let m = z.olay?.metin(f.sablonlar[dil] ?? [:], dil: pd, katalog: { k, args in
                        kat[k].map { TurkceSayiEki.bicimle($0, args, dil: dil) }
                    })
                    if m != beklenen[i] { kirmizi("D3 \(o.ad) \(dil) #\(i + 1): «\(m ?? "nil")» ≠ «\(beklenen[i] ?? "nil")»") } else { cumle += 1 }
                }
            }
        }

        // D4 · karşı örnekler: katalog dışı/kesintili belirteç/şablonsuz → satır YOK (uydurma cümle yok).
        for k in f.karsiOrnekler {
            guard let c = SKCumleSatiri(k.olay) else { kirmizi("D4 \(k.ad): satır çözülmedi"); continue }
            var s = f.sablonlar["en"] ?? [:]
            for (a, v) in k.sablonEkle ?? [:] { s[a] = v }
            if k.sablonSil == true { s.removeValue(forKey: c.anahtar) }
            let kat = tablo["en"] ?? [:]
            let m = c.metin(s, dil: .en, katalog: { a, args in kat[a].map { TurkceSayiEki.bicimle($0, args, dil: "en") } })
            if m != nil { kirmizi("D4 \(k.ad): «\(m!)» basıldı") }
        }
        if hata == 0 { print("PROBE ✅ durum \(SKTrainBolgeDurumu.allCases.count) · örnek \(f.ornekler.count) · cümle \(cumle) · karşı \(f.karsiOrnekler.count)") }
        exit(hata == 0 ? 0 : 1)
    }
}
