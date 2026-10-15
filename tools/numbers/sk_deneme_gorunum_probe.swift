// sk_deneme_gorunum_probe.swift — Blok 267 (T3) deneme görünümü + geçiş dedektörü sınavı.
// `sk_deneme_gorunum_guard.py` bunu `SKDenemeGorunumu.swift` + `SKCuzdanDurtusu.swift` ile
// swiftc'de derleyip ORTAK test vektörüyle (`deneme_gecis_vektor.json`, RN Blok 268 ikizi
// bayt bayt kopyalar) KOŞAR. Satır başı yasa adıdır (G1 … G7); nöbet düşeni yasasına yazar.
import Foundation

struct VAcilim: Decodable, Equatable { let tier: String; let plus: Int; let keyboardId: String?; let replay: Bool }
struct VBitis: Decodable, Equatable { let tiers: [String]; let replay: Bool }
struct VGecisBeklenen: Decodable { let acilim: VAcilim?; let bitis: VBitis? }
struct VGecis: Decodable {
    let ad: String
    let onceki: SKDenemeDurumuDTO?
    let oncekiSimdi: String?
    let yeni: SKDenemeDurumuDTO?
    let simdi: String
    let beklenen: VGecisBeklenen
}
struct VCip: Decodable, Equatable { let tier: String; let kalanMs: Int64; let ending: Bool }
struct VGorunumBeklenen: Decodable { let faz: String; let kalanMs: Int64; let keyboardId: String?; let dueAt: String?; let cip: VCip? }
struct VGorunum: Decodable { let ad: String; let trial: SKDenemeDurumuDTO?; let simdi: String; let beklenen: VGorunumBeklenen }
struct VSaatBeklenen: Decodable { let kalanMs: Int64 }
struct VSaat: Decodable { let ad: String; let trial: SKDenemeDurumuDTO; let cihaz: String; let sunucuFarkiMs: Int64?; let beklenen: VSaatBeklenen }
struct Vektor: Decodable { let surum: Int; let gecis: [VGecis]; let gorunum: [VGorunum]; let saat: [VSaat] }

@main
struct Probe {
    static var iddia = 0
    static var dusen = 0

    static func bak(_ ad: String, _ kosul: Bool) {
        iddia += 1
        if kosul { print("✓ \(ad)") } else { dusen += 1; print("✕ \(ad)") }
    }

    /// Vektörün adı "G1 …" ile başlar; başlamıyorsa (yardımcı satır) G-yasası verilen.
    static func yasali(_ ad: String, _ varsayilan: String) -> String {
        ad.hasPrefix("G") ? ad : "\(varsayilan) \(ad)"
    }

    static let fazAdi: [SKDenemeFazi: String] = [.yok: "none", .canli: "live", .bitiyor: "ending", .bitti: "ended", .replay: "replay"]

    static func main() {
        guard CommandLine.arguments.count > 1,
              let veri = FileManager.default.contents(atPath: CommandLine.arguments[1]),
              let v = try? JSONDecoder().decode(Vektor.self, from: veri) else {
            print("✕ G0 vektör okunamadı")
            print("IDDIA 0 DUSEN 1")
            return
        }
        // ── G1–G4 · geçiş dedektörü (web noteServerTrial) ───────────────
        for g in v.gecis {
            var gorulen: SKDenemeGorulen?
            if let o = g.onceki, let s = g.oncekiSimdi, let ms = SKDenemeKurali.ms(s) {
                gorulen = SKDenemeKurali.gecis(onceki: nil, yeni: o, simdiMs: ms).gorulen
            }
            let simdi = SKDenemeKurali.ms(g.simdi) ?? 0
            let sonuc = SKDenemeKurali.gecis(onceki: gorulen, yeni: g.yeni, simdiMs: simdi)
            let a = sonuc.gosterim?.acilim.map { VAcilim(tier: $0.tier, plus: $0.plus, keyboardId: $0.klavyeId, replay: $0.replay) }
            let b = sonuc.gosterim?.bitis.map { VBitis(tiers: $0.tiers, replay: $0.replay) }
            bak(yasali(g.ad, "G2"), a == g.beklenen.acilim && b == g.beklenen.bitis)
        }
        // ── faz · kalan · sıradaki an · çip (G5 dahil) ──────────────────
        for g in v.gorunum {
            let simdi = SKDenemeKurali.ms(g.simdi) ?? 0
            let w = SKDenemeKurali.gorunum(g.trial, simdiMs: simdi)
            let c = SKDenemeKurali.cip(g.trial, simdiMs: simdi).map { VCip(tier: $0.tier, kalanMs: $0.kalanMs, ending: $0.bitiyor) }
            let due = g.beklenen.dueAt.flatMap(SKDenemeKurali.ms)
            bak(yasali(g.ad, "G5"), fazAdi[w.faz] == g.beklenen.faz && w.kalanMs == g.beklenen.kalanMs
                && w.klavye?.id == g.beklenen.keyboardId && w.siradakiAnMs == due && c == g.beklenen.cip)
        }
        // ── G7 · kalan oyun saatiyle (sunucu farkı) ─────────────────────
        for g in v.saat {
            let cihaz = SKDenemeKurali.ms(g.cihaz) ?? 0
            let simdi = SKDenemeKurali.oyunSimdiMs(cihazEpochMs: cihaz, sunucuFarkiMs: g.sunucuFarkiMs)
            bak(yasali(g.ad, "G7"), SKDenemeKurali.cip(g.trial, simdiMs: simdi)?.kalanMs == g.beklenen.kalanMs)
        }
        // ── G5 · bozuk/eksik alan: eski sunucu `trial` göndermez ─────────
        bak("G5 ISO kesirli ve kesirsiz okunur",
            SKDenemeKurali.ms("2026-10-15T08:00:00.000Z") == SKDenemeKurali.ms("2026-10-15T08:00:00Z"))
        bak("G5 okunamayan an nil", SKDenemeKurali.ms("dün") == nil && SKDenemeKurali.ms(nil) == nil)
        // ── G6 · dürtü `trial` yolu tazeler ─────────────────────────────
        bak("G6 dürtü trial → /sk/path tazelenir", SKCuzdanDurtusu.yolTazeler("trial"))
        for s in SKCuzdanDurtusu.sebepler where s != "trial" {
            bak("G6 dürtü \(s) → /sk/path tazelenmez", !SKCuzdanDurtusu.yolTazeler(s))
        }
        print("IDDIA \(iddia) DUSEN \(dusen)")
    }
}
