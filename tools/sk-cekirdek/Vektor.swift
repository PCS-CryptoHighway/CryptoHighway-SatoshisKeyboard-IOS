//
//  Vektor.swift — M4 KURAL VEKTÖRLERİNİN SWIFT YORUMU (ürün kodu DEĞİL, M4 · I5-0)
//
//  Tek kaynak üç tüketici (M4-MIMARI-NOTU §7): `Server/tests/sk/vektorler/
//  {lfk,merge-fall,arena,btc-fall}.json`. Sunucu jest'le (`yorumlayici.ts`),
//  prototip aynı yorumlayıcıyla (`referans-uret.mjs` › `vektorler`), Swift bu
//  dosyayla okur. Anlam `yorumlayici.ts` ile BİREBİR (düğüm düğüm port):
//    toBe = Object.is · toEqual = derin eşitlik, `undefined` alan yok sayılır ·
//    toBeCloseTo(b, n=2) = |a−b| < 10^−n / 2 · `degil` = `.not`.
//  Kural fonksiyonları `SKVektorKaydi`ndan gelir (Swift çekirdekleri,
//  prototip adlarıyla). Kayıtta olmayan ad = KURAL FARKI (yanlış sonuç değil,
//  eksik kural); `sk_cekirdek_guard` farkları adıyla SABİTLER.
//
//  ⚠ JS değer anlamı gerekir (dizi/nesne REFERANSTIR: `koy` ve `ekle` yerinde
//    değiştirir) → `JDizi`/`JNesne` sınıf.
//
import Foundation

final class JDizi { var a: [JD]; init(_ a: [JD]) { self.a = a } }
final class JNesne {
    var anahtarlar: [String] = []
    var d: [String: JD] = [:]
    init() {}
    init(_ ciftler: [(String, JD)]) { for (k, v) in ciftler { self[k] = v } }
    subscript(k: String) -> JD? {
        get { d[k] }
        set {
            if let v = newValue {
                if d[k] == nil { anahtarlar.append(k) }
                d[k] = v
            } else if d[k] != nil {
                d[k] = nil; anahtarlar.removeAll { $0 == k }
            }
        }
    }
}

/// JS değeri.
enum JD {
    case tanimsiz, bos, mantik(Bool), sayi(Double), metin(String), dizi(JDizi), nesne(JNesne)

    static func d(_ xs: [JD]) -> JD { .dizi(JDizi(xs)) }
    static func n(_ ciftler: [(String, JD)]) -> JD { .nesne(JNesne(ciftler)) }
    static func s(_ x: Int) -> JD { .sayi(Double(x)) }
    static func ya(_ x: String?) -> JD { x.map { .metin($0) } ?? .bos }

    var dogru: Bool {
        switch self {
        case .tanimsiz, .bos: return false
        case .mantik(let b): return b
        case .sayi(let x): return x != 0 && !x.isNaN
        case .metin(let s): return !s.isEmpty
        case .dizi, .nesne: return true
        }
    }
    var sayi: Double {
        if case .sayi(let x) = self { return x }
        if case .mantik(let b) = self { return b ? 1 : 0 }
        return .nan
    }
    var metin: String? { if case .metin(let s) = self { return s }; return nil }
    var diziler: [JD] { if case .dizi(let a) = self { return a.a }; return [] }
    var nesneDegeri: JNesne? { if case .nesne(let o) = self { return o }; return nil }
    subscript(k: String) -> JD { nesneDegeri?[k] ?? .tanimsiz }

    /// Kısa gösterim (hata iletisi için).
    var goster: String {
        switch self {
        case .tanimsiz: return "undefined"
        case .bos: return "null"
        case .mantik(let b): return b ? "true" : "false"
        case .sayi(let x): return x == x.rounded() && abs(x) < 1e15 ? String(Int(x)) : String(x)
        case .metin(let s): return "\"\(s)\""
        case .dizi(let a): return "[" + a.a.map { $0.goster }.joined(separator: ",") + "]"
        case .nesne(let o): return "{" + o.anahtarlar.map { "\($0):\(o.d[$0]!.goster)" }.joined(separator: ",") + "}"
        }
    }

    /// JSON'dan (Foundation) JS değerine.
    static func json(_ x: Any) -> JD {
        switch x {
        case is NSNull: return .bos
        case let n as NSNumber:
            if CFGetTypeID(n) == CFBooleanGetTypeID() { return .mantik(n.boolValue) }
            return .sayi(n.doubleValue)
        case let s as String: return .metin(s)
        case let a as [Any]: return .d(a.map(json))
        case let o as [String: Any]:
            // JSONSerialization anahtar sırasını korumaz; toEqual sıraya bakmaz.
            return .n(o.keys.sorted().map { ($0, json(o[$0]!)) })
        default: return .tanimsiz
        }
    }
}

/// Object.is
func nesneAyni(_ a: JD, _ b: JD) -> Bool {
    switch (a, b) {
    case (.tanimsiz, .tanimsiz), (.bos, .bos): return true
    case let (.mantik(x), .mantik(y)): return x == y
    case let (.sayi(x), .sayi(y)):
        if x.isNaN && y.isNaN { return true }
        return x == y && x.sign == y.sign
    case let (.metin(x), .metin(y)): return x == y
    case let (.dizi(x), .dizi(y)): return x === y
    case let (.nesne(x), .nesne(y)): return x === y
    default: return false
    }
}

/// `===`
func kesinEsit(_ a: JD, _ b: JD) -> Bool {
    if case let (.sayi(x), .sayi(y)) = (a, b) { return x == y }
    return nesneAyni(a, b)
}

/// vitest `toEqual`: derin; `undefined` değerli alan yokmuş gibi.
func derinEsit(_ a: JD, _ b: JD) -> Bool {
    if nesneAyni(a, b) { return true }
    switch (a, b) {
    case let (.sayi(x), .sayi(y)): return x == y
    case let (.dizi(x), .dizi(y)):
        return x.a.count == y.a.count && zip(x.a, y.a).allSatisfy { derinEsit($0, $1) }
    case let (.nesne(x), .nesne(y)):
        let ka = x.anahtarlar.filter { if case .tanimsiz = x.d[$0]! { return false }; return true }
        let kb = y.anahtarlar.filter { if case .tanimsiz = y.d[$0]! { return false }; return true }
        guard ka.count == kb.count else { return false }
        return ka.allSatisfy { k in y.d[k].map { derinEsit(x.d[k]!, $0) } ?? false }
    default: return false
    }
}

struct KuralFarki: Error { let ad: String }
struct IddiaHatasi: Error { let ileti: String }
struct YorumHatasi: Error { let ileti: String }

typealias JFonksiyon = ([JD]) throws -> JD

struct SKVektorKayit {
    var fn: [String: JFonksiyon]
    var sabit: [String: JD]
}

private let isoTarih: ISO8601DateFormatter = {
    let f = ISO8601DateFormatter()
    f.formatOptions = [.withInternetDateTime]
    return f
}()
private let isoTarihKesirli: ISO8601DateFormatter = {
    let f = ISO8601DateFormatter()
    f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    return f
}()

private let YERLESIK: [String: JFonksiyon] = [
    "@tarih": { a in
        let s = a.first?.metin ?? ""
        guard let t = isoTarih.date(from: s) ?? isoTarihKesirli.date(from: s) else { return .sayi(.nan) }
        return .sayi((t.timeIntervalSince1970 * 1000).rounded())
    },
    "@abs": { a in .sayi(abs(a[0].sayi)) },
    "@max": { a in .sayi(a[0].diziler.map { $0.sayi }.max() ?? -.infinity) },
    "@uzunluk": { a in
        if case .metin(let s) = a[0] { return .s(s.utf16.count) }
        return .s(a[0].diziler.count)
    },
    "@topla": { a in .sayi(a[0].diziler.reduce(0) { $0 + $1.sayi }) },
    "@benzersiz": { a in
        var tek: [JD] = []
        for x in a[0].diziler where !tek.contains(where: { kesinEsitSet($0, x) }) { tek.append(x) }
        return .s(tek.count)
    },
    "@bitistir": { a in .d(a.flatMap { x -> [JD] in if case .dizi(let d) = x { return d.a }; return [x] }) },
]

/// `Set` eşitliği (SameValueZero: NaN = NaN, +0 = −0).
private func kesinEsitSet(_ a: JD, _ b: JD) -> Bool {
    if case let (.sayi(x), .sayi(y)) = (a, b) { return x == y || (x.isNaN && y.isNaN) }
    return nesneAyni(a, b)
}

private func islem(_ op: String, _ a: JD, _ b: JD) throws -> JD {
    switch op {
    case "+":
        if a.metin != nil || b.metin != nil { return .metin(jsMetin(a) + jsMetin(b)) }
        return .sayi(a.sayi + b.sayi)
    case "-": return .sayi(a.sayi - b.sayi)
    case "*": return .sayi(a.sayi * b.sayi)
    case "/": return .sayi(a.sayi / b.sayi)
    case "%": return .sayi(a.sayi.truncatingRemainder(dividingBy: b.sayi))
    case "===": return .mantik(kesinEsit(a, b))
    case "!==": return .mantik(!kesinEsit(a, b))
    case "<", "<=", ">", ">=":
        if let x = a.metin, let y = b.metin {
            switch op { case "<": return .mantik(x < y); case "<=": return .mantik(x <= y)
            case ">": return .mantik(x > y); default: return .mantik(x >= y) }
        }
        let x = a.sayi, y = b.sayi
        switch op { case "<": return .mantik(x < y); case "<=": return .mantik(x <= y)
        case ">": return .mantik(x > y); default: return .mantik(x >= y) }
    default: throw YorumHatasi(ileti: "bilinmeyen işlem \(op)")
    }
}

private func jsMetin(_ x: JD) -> String {
    switch x {
    case .metin(let s): return s
    case .sayi(let d): return d == d.rounded() && abs(d) < 1e21 ? String(Int(d)) : String(d)
    case .mantik(let b): return b ? "true" : "false"
    case .bos: return "null"
    case .tanimsiz: return "undefined"
    default: return x.goster
    }
}

final class SKVektorYorumlayici {
    let kayit: SKVektorKayit
    var ortam: [String: JD] = [:]
    var iddiaSayisi = 0

    init(_ kayit: SKVektorKayit) { self.kayit = kayit }

    private func yolAl(_ kok: JD, _ yol: [JD]) -> JD {
        var x = kok
        for k in yol {
            switch x {
            case .tanimsiz, .bos: return .tanimsiz
            case .dizi(let d):
                if k.metin == "length" { x = .s(d.a.count); continue }
                let i = Int(k.sayi)
                x = (k.sayi.isFinite && i >= 0 && i < d.a.count) ? d.a[i] : .tanimsiz
            case .nesne(let o):
                x = o[k.metin ?? jsMetin(k)] ?? .tanimsiz
            case .metin(let s):
                x = k.metin == "length" ? .s(s.utf16.count) : .tanimsiz
            default: return .tanimsiz
            }
        }
        return x
    }

    private func sabit(_ ad: String) throws -> JD {
        let parca = ad.split(separator: ".").map(String.init)
        guard let kok = kayit.sabit[parca[0]] else { throw KuralFarki(ad: parca[0]) }
        return yolAl(kok, parca.dropFirst().map { .metin($0) })
    }

    private func fonksiyon(_ ad: String) throws -> JFonksiyon {
        if ad.hasPrefix("@") {
            guard let f = YERLESIK[ad] else { throw YorumHatasi(ileti: "bilinmeyen yerleşik \(ad)") }
            return f
        }
        guard let f = kayit.fn[ad] else { throw KuralFarki(ad: ad) }
        return f
    }

    private func yerel<T>(_ ad: String, _ deger: JD, _ govde: () throws -> T) rethrows -> T {
        let once = ortam[ad]
        ortam[ad] = deger
        defer { ortam[ad] = once }
        return try govde()
    }

    func deger(_ e: Any) throws -> JD {
        if let a = e as? [Any] { return .d(try a.map { try deger($0) }) }
        guard let o = e as? [String: Any] else { return JD.json(e) }
        if let ad = o["$d"] as? String {
            guard let v = ortam[ad] else { throw YorumHatasi(ileti: "tanımsız değişken \(ad)") }
            return v
        }
        if let ad = o["$sabit"] as? String { return try sabit(ad) }
        if let ad = o["$cagir"] as? String {
            let f = try fonksiyon(ad)
            let args = try ((o["args"] as? [Any]) ?? []).map { try deger($0) }
            return try f(args)
        }
        if let kok = o["$al"] {
            let yol = try ((o["yol"] as? [Any]) ?? []).map { try deger($0) }
            return yolAl(try deger(kok), yol)
        }
        if let op = o["$islem"] as? String {
            return try islem(op, try deger(o["a"] as Any), try deger(o["b"] as Any))
        }
        if let parcalar = o["$birlestir"] as? [Any] {
            let out = JNesne()
            for p in parcalar {
                if let n = try deger(p).nesneDegeri { for k in n.anahtarlar { out[k] = n.d[k] } }
            }
            return .nesne(out)
        }
        if let d = o["$dizi"] as? [String: Any] {
            let ad = d["ad"] as! String
            let b = Int(try deger(d["bas"] as Any).sayi), s = Int(try deger(d["son"] as Any).sayi)
            var out: [JD] = []
            if b < s { for i in b..<s { out.append(try yerel(ad, .s(i)) { try deger(d["ifade"] as Any) }) } }
            return .d(out)
        }
        for tur in ["$esle", "$filtre", "$bul", "$bulIndeks"] {
            guard let d = o[tur] as? [String: Any] else { continue }
            let ad = d["ad"] as! String
            let dizi = try deger(d["dizi"] as Any).diziler
            switch tur {
            case "$esle": return .d(try dizi.map { x in try yerel(ad, x) { try deger(d["ifade"] as Any) } })
            case "$filtre": return .d(try dizi.filter { x in try yerel(ad, x) { try deger(d["kosul"] as Any).dogru } })
            case "$bul": return try dizi.first { x in try yerel(ad, x) { try deger(d["kosul"] as Any).dogru } } ?? .tanimsiz
            default: return .s(try dizi.firstIndex { x in try yerel(ad, x) { try deger(d["kosul"] as Any).dogru } } ?? -1)
            }
        }
        if let k = o["$kosul"] as? [String: Any] {
            return try deger(k["eger"] as Any).dogru ? try deger(k["ise"] as Any) : try deger(k["degilse"] as Any)
        }
        if let d = o.keys.first(where: { $0.hasPrefix("$") }) { throw YorumHatasi(ileti: "bilinmeyen düğüm \(d)") }
        // Düz nesne: alanları ifadedir. JSON sırası kaybolur; toEqual sıraya bakmaz.
        return .n(try o.keys.sorted().map { ($0, try deger(o[$0]!)) })
    }

    func iddia(_ d: [String: Any], kaynak: String) throws {
        let gercek = try deger(d["gercek"] as Any)
        let beklenen: JD = d["beklenen"] != nil ? try deger(d["beklenen"]!) : .tanimsiz
        let esle = d["esle"] as? String ?? ""
        var tuttu: Bool
        switch esle {
        case "toBe": tuttu = nesneAyni(gercek, beklenen)
        case "toEqual": tuttu = derinEsit(gercek, beklenen)
        case "toBeCloseTo":
            let n = (d["basamak"] as? NSNumber)?.doubleValue ?? 2
            tuttu = kesinEsit(gercek, beklenen) || abs(gercek.sayi - beklenen.sayi) < pow(10, -n) / 2
        case "toBeGreaterThan": tuttu = gercek.sayi > beklenen.sayi
        case "toBeGreaterThanOrEqual": tuttu = gercek.sayi >= beklenen.sayi
        case "toBeLessThan": tuttu = gercek.sayi < beklenen.sayi
        case "toBeLessThanOrEqual": tuttu = gercek.sayi <= beklenen.sayi
        case "toBeNull": if case .bos = gercek { tuttu = true } else { tuttu = false }
        case "toHaveLength":
            switch gercek {
            case .dizi(let a): tuttu = Double(a.a.count) == beklenen.sayi
            case .metin(let s): tuttu = Double(s.utf16.count) == beklenen.sayi
            default: tuttu = false
            }
        case "toContain": tuttu = gercek.diziler.contains { kesinEsit($0, beklenen) }
        default: throw YorumHatasi(ileti: "bilinmeyen eşleyici \(esle) (\(kaynak))")
        }
        if (d["degil"] as? Bool) == true { tuttu = !tuttu }
        if !tuttu {
            throw IddiaHatasi(ileti: "\(kaynak): \((d["degil"] as? Bool) == true ? "not." : "")\(esle) · gerçek \(gercek.goster) · beklenen \(beklenen.goster)")
        }
    }

    func adimlar(_ liste: [[String: Any]]) throws { for a in liste { try adim(a) } }

    func adim(_ a: [String: Any]) throws {
        let kaynak = a["kaynak"] as? String ?? ""
        if let d = a["iddia"] as? [String: Any] {
            try iddia(d, kaynak: kaynak); iddiaSayisi += 1
        } else if let ad = a["ad"] as? String, let ifade = a["ifade"] {
            ortam[ad] = try deger(ifade)
        } else if let c = a["cagir"] {
            _ = try deger(c)
        } else if let k = a["koy"] as? [String: Any] {
            var anahtarlar = try (k["yol"] as! [Any]).map { try deger($0) }
            let son = anahtarlar.removeLast()
            let kap = yolAl(ortam[k["hedef"] as! String] ?? .tanimsiz, anahtarlar)
            let v = try deger(k["deger"] as Any)
            switch kap {
            case .dizi(let d):
                let i = Int(son.sayi)
                while d.a.count <= i { d.a.append(.tanimsiz) }
                d.a[i] = v
            case .nesne(let o): o[son.metin ?? jsMetin(son)] = v
            default: throw YorumHatasi(ileti: "koy: hedef nesne değil (\(kaynak))")
            }
        } else if let e = a["ekle"] as? [String: Any] {
            guard case .dizi(let d) = ortam[e["hedef"] as! String] ?? .tanimsiz else {
                throw YorumHatasi(ileti: "ekle: hedef dizi değil (\(kaynak))")
            }
            d.a.append(try deger(e["deger"] as Any))
        } else if let h = a["her"] as? [String: Any] {
            let govde = a["govde"] as? [[String: Any]] ?? []
            let ad = h["ad"] as! String
            if let u = h["ustunde"] {
                for x in try deger(u).diziler { try yerel(ad, x) { try adimlar(govde) } }
            } else {
                let b = Int(try deger(h["bas"] as Any).sayi), s = Int(try deger(h["son"] as Any).sayi)
                if b < s { for i in b..<s { try yerel(ad, .s(i)) { try adimlar(govde) } } }
            }
        } else if let s = a["surece"] as? [String: Any] {
            let ad = s["ad"] as! String
            let govde = a["govde"] as? [[String: Any]] ?? []
            ortam[ad] = try deger(s["ifade"] as Any)
            while ortam[ad]!.dogru {
                try adimlar(govde)
                ortam[ad] = try deger(s["ifade"] as Any)
            }
        } else if let e = a["eger"] {
            if try deger(e).dogru { try adimlar(a["govde"] as? [[String: Any]] ?? []) }
        } else {
            throw YorumHatasi(ileti: "bilinmeyen adım \(a.keys.sorted()) (\(kaynak))")
        }
    }
}

/// Vektördeki bütün `$cagir` adları (yerleşikler hariç).
func vektorCagrilari(_ x: Any, _ out: inout Set<String>) {
    if let a = x as? [Any] { for y in a { vektorCagrilari(y, &out) } }
    else if let o = x as? [String: Any] {
        if let c = o["$cagir"] as? String, !c.hasPrefix("@") { out.insert(c) }
        for v in o.values { vektorCagrilari(v, &out) }
    }
}

/// Dört dosyanın bütün vektörleri → `{id: {durum, iddia | eksik | hata}}`.
/// Sunucu kökü ortamdan (`SK_SUNUCU_KOKU`, nöbet `sunucu_koprusu.sh --yol` ile verir).
func vektorBolumu(_ kayit: SKVektorKayit) -> [String: Any] {
    guard let kok = ProcessInfo.processInfo.environment["SK_SUNUCU_KOKU"], !kok.isEmpty else {
        return ["olculemedi": "SK_SUNUCU_KOKU yok (vektör JSON'u okunamaz)"]
    }
    var out: [String: Any] = [:]
    for dosya in ["lfk", "merge-fall", "arena", "btc-fall"] {
        let yol = "\(kok)/tests/sk/vektorler/\(dosya).json"
        guard let veri = FileManager.default.contents(atPath: yol),
              let j = try? JSONSerialization.jsonObject(with: veri) as? [String: Any],
              let vektorler = j["vektorler"] as? [[String: Any]] else {
            return ["olculemedi": "okunamadı: tests/sk/vektorler/\(dosya).json"]
        }
        for v in vektorler {
            let id = v["id"] as! String
            let adim = v["adimlar"] as? [[String: Any]] ?? []
            if (v["tur"] as? String) == "iskelet" { out[id] = ["durum": "todo"]; continue }
            var cagri = Set<String>()
            vektorCagrilari(adim, &cagri)
            let eksik = cagri.filter { kayit.fn[$0] == nil }.sorted()
            let y = SKVektorYorumlayici(kayit)
            do {
                try y.adimlar(adim)
                out[id] = y.iddiaSayisi > 0 ? ["durum": "gecti", "iddia": y.iddiaSayisi]
                                            : ["durum": "kirmizi", "hata": "hiç iddia koşmadı"]
            } catch is KuralFarki {
                out[id] = ["durum": "fark", "eksik": eksik]
            } catch let h as IddiaHatasi {
                out[id] = ["durum": "kirmizi", "hata": h.ileti]
            } catch let h as YorumHatasi {
                out[id] = ["durum": "kirmizi", "hata": h.ileti]
            } catch {
                out[id] = ["durum": "kirmizi", "hata": "\(error)"]
            }
        }
    }
    return out
}
