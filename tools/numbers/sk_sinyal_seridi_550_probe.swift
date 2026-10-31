// sk_sinyal_seridi_550_probe.swift — R3 I8 (KARAR 144) P02 sinyal şeridi DAVRANIŞ sınavı.
// `sk_sinyal_seridi_550_guard.py` bunu `SKSinyalSeridi.swift`ten KESİLEN `SKSinyalSeridiSunum` + modelden
// `SKTrainSinyalYonu` + `SKM3Istemci.swift`ten `SKM3Bicim` (Train'in gerçek geri sayım biçimi) ile swiftc'de
// derler; fikstürün Server biçimli `/sinyaller` gövdelerini GERÇEKTEN çözer ve saf katmanın çıktısını elle
// yazılmış beklenenle karşılaştırır. Metinler uygulamanın EN/TR `Localizable.strings`inden okunur (katalogda
// olmayan anahtar `⟂` ile görünür, varsayılana düşmez). Satır başı yasa adıdır; çıkış 0 = hepsi birebir.
import Foundation

struct SinyalGovdesi: Decodable {
    struct Sinyal: Decodable { let dersId: String; let yon: SKTrainSinyalYonu }
    let sinyal: Sinyal
    let kalanMs: Int
}

struct TeklifG: Decodable {
    let dersId: String
    let yon: SKTrainSinyalYonu
    let kalanMs: Int
    var teklif: SKSinyalSeridiSunum.Teklif { .init(dersId: dersId, yon: yon, kalanMs: kalanMs) }
}

struct Secim: Decodable { let ad: String; let sinyaller: [SinyalGovdesi]; let beklenen: TeklifG? }
struct Kalan: Decodable { let saniye: Double; let beklenen: String? }
struct Gorunur: Decodable { let ad: String; let teklif: TeklifG?; let kalan: Double; let ondekiDers: String?; let beklenen: Bool }
struct MetinO: Decodable { let ad: String; let dil: String; let teklif: TeklifG; let kalan: Double; let rozet: String?; let kalanMetni: String? }
struct Sorulur: Decodable { let n: Int; let beklenen: Bool }
struct Pay: Decodable { let gorunur: Double; let beklenen: Double }
struct Ayni: Decodable { let ad: String; let a: TeklifG?; let ao: Double; let b: TeklifG?; let bo: Double; let beklenen: Bool }
struct Fikstur: Decodable { let secim: [Secim]; let kalan: [Kalan]; let gorunur: [Gorunur]; let metin: [MetinO]; let sorulur: [Sorulur]; let pay: [Pay]; let ayni: [Ayni] }

func katalog(_ yol: String) -> [String: String] {
    guard let v = FileManager.default.contents(atPath: yol),
          let d = try? PropertyListSerialization.propertyList(from: v, format: nil) as? [String: String] else {
        print("D1 katalog okunamadı: \(yol)"); exit(1)
    }
    return d
}

@main
struct Probe {
    static func main() {
        let a = CommandLine.arguments
        guard a.count > 3, let veri = FileManager.default.contents(atPath: a[1]) else { print("D1 argüman/fikstür yok"); exit(1) }
        let f: Fikstur
        do { f = try JSONDecoder().decode(Fikstur.self, from: veri) } catch { print("D1 fikstür çözülemedi: \(error)"); exit(1) }
        let sozluk = ["en": katalog(a[2]), "tr": katalog(a[3])]
        var k = 0
        var n = 0
        func kirmizi(_ s: String) { print("D2 " + s); k += 1 }
        for o in f.secim {
            n += 1
            let s = SKSinyalSeridiSunum.secilen(o.sinyaller.map { .init(dersId: $0.sinyal.dersId, yon: $0.sinyal.yon, kalanMs: $0.kalanMs) })
            if s != o.beklenen?.teklif { kirmizi("secim \(o.ad): \(String(describing: s)) ≠ \(String(describing: o.beklenen?.teklif))") }
        }
        for o in f.kalan {
            n += 1
            let s = SKSinyalSeridiSunum.kalan(o.saniye)
            if s != o.beklenen { kirmizi("kalan \(o.saniye): \(s ?? "nil") ≠ \(o.beklenen ?? "nil")") }
        }
        for o in f.gorunur {
            n += 1
            let g = SKSinyalSeridiSunum.gorunur(o.teklif?.teklif, kalan: o.kalan, ondekiDers: o.ondekiDers)
            if g != o.beklenen { kirmizi("gorunur \(o.ad): \(g) ≠ \(o.beklenen)") }
        }
        for o in f.metin {
            n += 1
            guard let d = sozluk[o.dil] else { kirmizi("metin \(o.ad): dil \(o.dil)"); continue }
            let m = SKSinyalSeridiSunum.metin(o.teklif.teklif, kalan: o.kalan, t: { a, _ in d[a] ?? "⟂\(a)" })
            if m?.rozet != o.rozet || m?.kalan != o.kalanMetni {
                kirmizi("metin \(o.ad): \(m?.rozet ?? "nil") | \(m?.kalan ?? "nil") ≠ \(o.rozet ?? "nil") | \(o.kalanMetni ?? "nil")")
            }
        }
        for o in f.sorulur {
            n += 1
            if SKSinyalSeridiSunum.sorulur(acikSinyal: o.n) != o.beklenen { kirmizi("sorulur \(o.n) ≠ \(o.beklenen)") }
        }
        for o in f.pay {
            n += 1
            let p = SKSinyalSeridiSunum.dikeyPay(gorunur: o.gorunur)
            if p != o.beklenen { kirmizi("pay \(o.gorunur): \(p) ≠ \(o.beklenen)") }
            if o.gorunur + 2 * p < 44 { kirmizi("pay \(o.gorunur): dokunma alanı \(o.gorunur + 2 * p) < 44 pt") }
            if p < 4 { kirmizi("pay \(o.gorunur): \(p) < en az 4") }
        }
        for o in f.ayni {
            n += 1
            let r = SKSinyalSeridiSunum.ayni(o.a?.teklif, okundu: Date(timeIntervalSince1970: o.ao), o.b?.teklif, okundu: Date(timeIntervalSince1970: o.bo))
            if r != o.beklenen { kirmizi("ayni \(o.ad): \(r) ≠ \(o.beklenen)") }
        }
        if SKSinyalSeridiSunum.dokunmaHedefi < 44 { kirmizi("dokunma hedefi \(SKSinyalSeridiSunum.dokunmaHedefi) < 44 pt") }
        if k > 0 { exit(1) }
        print("PROBE ✅ \(n) örnek")
    }
}
