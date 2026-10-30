// sk_son_sefer_537_probe.swift — Brif 537 oynatıcı açılışı DAVRANIŞ sınavı.
// `sk_son_sefer_537_guard.py` bunu `SKSonSefer.swift` + dosyalardan kesilen `SKHamJSON` · `SKTrainOyuncuDurumu` ·
// `SKTrainSeferDurumu` · `SKTrainIlerlemeDTO` · `SKTrainKisiselSureDTO` · `SKM3Istemci.an` (gerçek ISO çözücüsü) ile
// swiftc'de derler; fikstürün her örneğinde `/ilerleme` gövdesini GERÇEKTEN çözer ve `SKSonSefer.acilis` +
// `SKSonSefer.kimlik` çıktısını elle yazılmış beklenenle karşılaştırır. Satır başı yasa adıdır; çıkış 0 = hepsi birebir.
import Foundation

struct Ornek: Decodable {
    let ad: String
    let dersId: String
    let kart: SKTrainOyuncuDurumu
    let seferVar: Bool
    let ilerleme: SKTrainIlerlemeDTO
    let acilis: String?
    let kimlik: String?
}

struct Fikstur: Decodable {
    let ornekler: [Ornek]
}

func ad(_ a: SKOynaticiAcilisi?) -> String? {
    switch a {
    case .acikSefer: return "acikSefer"
    case .sonBitenSefer: return "sonBitenSefer"
    case .baslat: return "baslat"
    case nil: return nil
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
        for o in f.ornekler {
            let a = ad(SKSonSefer.acilis(o.kart, seferVar: o.seferVar))
            let k = SKSonSefer.kimlik(o.ilerleme.seferler, dersId: o.dersId, an: SKM3Istemci.an)
            if a != o.acilis {
                print("D2 \(o.ad): açılış \(a ?? "nil") ≠ beklenen \(o.acilis ?? "nil")"); kirmizi += 1
            }
            if k != o.kimlik {
                print("D2 \(o.ad): kimlik \(k ?? "nil") ≠ beklenen \(o.kimlik ?? "nil")"); kirmizi += 1
            }
        }
        if kirmizi > 0 { exit(1) }
        print("PROBE ✅ \(f.ornekler.count) örnek")
    }
}
