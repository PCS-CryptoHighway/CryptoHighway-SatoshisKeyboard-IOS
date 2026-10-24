// cuzdan_dto_455_probe.swift — iOS Blok 455 (S2-e' cüzdan DTO) çözme sınavı.
// `cuzdan_dto_455_guard.py` bunu `SKUyanisCuzdanServisi.swift`in `SKCuzdan*DTO`
// yapılarıyla (dosyadan kesilip) swiftc'de derler ve Server biçimli fikstürü
// (`cuzdan_dto_455_ornek.json`) GERÇEKTEN çözer. Satır başı yasa adıdır (C1 …);
// nöbet düşeni yasasına yazar. Çıkış 0 = her iddia tuttu.
import Foundation

struct Beklenen: Decodable {
    let starterPackUsd: Double?
    let starterPackGranted: Bool
    let canAsk: Bool?
    let asksLeft: Int?
    let equippedTier: String?
    let equippedPlus: Int?
    let equippedLeverage: Double?
    let equippedSerial: Int?
    let kitGranted: Bool
}

/// Gövde ham JSON olarak kalır: aynı baytlar `SKCuzdanDurumuDTO`ya çözülür.
struct Ornek: Decodable {
    let ad: String
    let govde: HamJSON
    let beklenen: Beklenen
}

struct Fikstur: Decodable {
    let surum: Int
    let govdeler: [Ornek]
}

/// Herhangi bir JSON değerini yeniden kodlanabilir biçimde taşır.
enum HamJSON: Codable {
    case nesne([String: HamJSON]), dizi([HamJSON]), metin(String), sayi(Double), mantik(Bool), bos

    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if c.decodeNil() { self = .bos }
        else if let b = try? c.decode(Bool.self) { self = .mantik(b) }
        else if let s = try? c.decode(String.self) { self = .metin(s) }
        else if let n = try? c.decode(Double.self) { self = .sayi(n) }
        else if let a = try? c.decode([HamJSON].self) { self = .dizi(a) }
        else { self = .nesne(try c.decode([String: HamJSON].self)) }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .nesne(let o): try c.encode(o)
        case .dizi(let a): try c.encode(a)
        case .metin(let s): try c.encode(s)
        case .sayi(let n): try c.encode(n)
        case .mantik(let b): try c.encode(b)
        case .bos: try c.encodeNil()
        }
    }
}

@main
struct Probe {
    static var dusen = 0

    static func bak(_ yasa: String, _ ad: String, _ kosul: Bool, _ ayrinti: @autoclosure () -> String) {
        if !kosul {
            dusen += 1
            print("\(yasa) \(ad): \(ayrinti())")
        }
    }

    static func main() throws {
        let yol = CommandLine.arguments[1]
        let fikstur = try JSONDecoder().decode(Fikstur.self, from: Data(contentsOf: URL(fileURLWithPath: yol)))
        for o in fikstur.govdeler {
            let ham = try JSONEncoder().encode(o.govde)
            let d: SKCuzdanDurumuDTO
            do {
                d = try JSONDecoder().decode(SKCuzdanDurumuDTO.self, from: ham)
            } catch {
                bak("C1", o.ad, false, "SKCuzdanDurumuDTO çözülemedi: \(error)")
                continue
            }
            let b = o.beklenen
            bak("C2", o.ad, d.starterPack?.usd == b.starterPackUsd,
                "starterPack.usd \(String(describing: d.starterPack?.usd)) ≠ \(String(describing: b.starterPackUsd))")
            bak("C2", o.ad, (d.starterPack?.grantedAt != nil) == b.starterPackGranted,
                "starterPack.grantedAt \(String(describing: d.starterPack?.grantedAt))")
            bak("C3", o.ad, d.connectPrompt?.canAsk == b.canAsk && d.connectPrompt?.asksLeft == b.asksLeft,
                "connectPrompt \(String(describing: d.connectPrompt)) ≠ canAsk \(String(describing: b.canAsk)) asksLeft \(String(describing: b.asksLeft))")
            let k = d.keyboard?.equipped
            let kademe: Bool = k?.tier == b.equippedTier && k?.plus == b.equippedPlus
            let kaldirac: Bool = k?.leverage == b.equippedLeverage && k?.serial == b.equippedSerial
            bak("C4", o.ad, kademe && kaldirac, "keyboard.equipped \(String(describing: k))")
            bak("C5", o.ad, (d.starterKit?.grantedAt != nil) == b.kitGranted,
                "starterKit.grantedAt \(String(describing: d.starterKit?.grantedAt))")
        }
        print(dusen == 0 ? "PROBE ✅ \(fikstur.govdeler.count) gövde" : "PROBE 🔴 \(dusen) iddia düştü")
        exit(dusen == 0 ? 0 : 1)
    }
}
