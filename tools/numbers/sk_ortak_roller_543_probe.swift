// sk_ortak_roller_543_probe.swift — Brif 543 ortak roller DAVRANIŞ sınavı.
// `sk_ortak_roller_543_guard.py` bunu `SKKarakterSatiri.swift`ten kesilen `SKKarakterGelisi`, `SKOlcekCubugu.swift`ten
// kesilen `SKOlcekOlcusu` ve modelden kesilen `SKTrainKalip` ile (yalnız Foundation) swiftc'de derler; fikstürün her
// örneğinde saf kuralın çıktısını elle yazılmış beklenenle karşılaştırır. 543-T8: `SKAksiyonTusu.swift`ten kesilen
// `SKBasisKarari` olay dizileriyle koşar (B: bir dokunuş = bir ateş, kaynak sırasından bağımsız). Satır başı yasa adıdır; çıkış 0 = hepsi birebir.
import Foundation

struct GelisOrnegi: Decodable {
    let ad: String
    let kalip: String
    let seferId: String
    let seferAcik: Bool
    let kimlik: String
    let gecikme: Double
}

struct KararOrnegi: Decodable {
    let ad: String
    let gorulen: String?
    let kimlik: String
    let gecikme: Double
    let dolu: Bool
    let beklenen: String
}

enum Girdi: Decodable {
    case yok, sayi(Double)
    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { self = .yok; return }
        if let d = try? c.decode(Double.self) { self = .sayi(d); return }
        switch try c.decode(String.self) {
        case "nan": self = .sayi(.nan)
        case "inf": self = .sayi(.infinity)
        default: self = .yok
        }
    }
    var deger: Double? { if case .sayi(let d) = self { return d }; return nil }
}

struct OranOrnegi: Decodable {
    let ad: String
    let girdi: Girdi
    let oran: Double
    let esik: Double?
}

struct BoyutOrnegi: Decodable {
    let boyut: String
    let yukseklik: Double
    let cizgiZemini: Bool
}

struct BasisOrnegi: Decodable {
    let ad: String
    /// `["basis", 0.0]` · `["eylem", 0.011]` · `["birak", 0.8]` (parmak kalktı) — kaynak + saniye.
    let olaylar: [[String]]
    let ates: Int
}

struct Fikstur: Decodable {
    let gelis: [GelisOrnegi]
    let karar: [KararOrnegi]
    let oran: [OranOrnegi]
    let boyut: [BoyutOrnegi]
    let basis: [BasisOrnegi]
}

func ad(_ k: SKKarakterGelisi.Karar) -> String {
    switch k {
    case .gizle: return "gizle"
    case .koru: return "koru"
    case .goster(let g): return "goster:" + (g == g.rounded() ? String(Int(g)) : String(g))
    }
}

@main
struct Probe {
    static func main() {
        let args = CommandLine.arguments
        guard args.count > 1, let veri = FileManager.default.contents(atPath: args[1]) else {
            print("D1 fikstür okunamadı"); exit(1)
        }
        let f: Fikstur
        do { f = try JSONDecoder().decode(Fikstur.self, from: veri) } catch {
            print("D1 fikstür çözülemedi: \(error)"); exit(1)
        }
        var kirmizi = 0
        for o in f.gelis {
            guard let k = SKTrainKalip(rawValue: o.kalip) else { print("D1 \(o.ad): kalıp \(o.kalip) çözülmedi"); kirmizi += 1; continue }
            let g = SKKarakterGelisi.gelis(kalip: k, seferId: o.seferId, seferAcik: o.seferAcik)
            if g.kimlik != o.kimlik { print("D2 gelis \(o.ad): kimlik \(g.kimlik) ≠ \(o.kimlik)"); kirmizi += 1 }
            if g.gecikme != o.gecikme { print("D2 gelis \(o.ad): gecikme \(g.gecikme) ≠ \(o.gecikme)"); kirmizi += 1 }
        }
        for o in f.karar {
            let k = SKKarakterGelisi.karar(gorulen: o.gorulen, gelis: .init(kimlik: o.kimlik, gecikme: o.gecikme), dolu: o.dolu)
            if ad(k) != o.beklenen { print("D2 karar \(o.ad): \(ad(k)) ≠ \(o.beklenen)"); kirmizi += 1 }
        }
        for o in f.oran {
            let r = SKOlcekOlcusu.oran(o.girdi.deger)
            let e = SKOlcekOlcusu.esik(o.girdi.deger)
            if r != o.oran { print("D2 oran \(o.ad): \(r) ≠ \(o.oran)"); kirmizi += 1 }
            if e != o.esik { print("D2 esik \(o.ad): \(e.map { String($0) } ?? "nil") ≠ \(o.esik.map { String($0) } ?? "nil")"); kirmizi += 1 }
        }
        if Set(f.boyut.map(\.boyut)) != Set(SKOlcekOlcusu.Boyut.allCases.map(\.rawValue)) {
            print("D2 boyut kümesi \(SKOlcekOlcusu.Boyut.allCases.map(\.rawValue)) ≠ fikstür"); kirmizi += 1
        }
        for o in f.boyut {
            guard let b = SKOlcekOlcusu.Boyut(rawValue: o.boyut) else { continue }
            if b.yukseklik != o.yukseklik { print("D2 boyut \(o.boyut): yükseklik \(b.yukseklik) ≠ \(o.yukseklik)"); kirmizi += 1 }
            if b.cizgiZemini != o.cizgiZemini { print("D2 boyut \(o.boyut): çizgi zemini \(b.cizgiZemini) ≠ \(o.cizgiZemini)"); kirmizi += 1 }
        }
        for o in f.basis {
            var k = SKBasisKarari()
            var ates = 0
            for olay in o.olaylar {
                guard olay.count == 2, let an = Double(olay[1]) else { print("D1 basis \(o.ad): olay biçimi \(olay)"); kirmizi += 1; continue }
                if olay[0] == "birak" { k.birakildi(simdi: an); continue }
                let kaynak: SKBasisKarari.Kaynak = olay[0] == "basis" ? .basis : .eylem
                if k.gecer(kaynak, simdi: an) { ates += 1 }
            }
            if ates != o.ates { print("B basis \(o.ad): \(ates) ateş ≠ \(o.ates)"); kirmizi += 1 }
        }
        if kirmizi > 0 { exit(1) }
        print("PROBE ✅ \(f.gelis.count) geliş · \(f.karar.count) karar · \(f.oran.count) oran · \(f.boyut.count) boyut · \(f.basis.count) basış")
    }
}
