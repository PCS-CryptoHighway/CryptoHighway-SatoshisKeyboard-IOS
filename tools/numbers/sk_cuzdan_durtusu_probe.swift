// sk_cuzdan_durtusu_probe.swift — `SKCuzdanDurtusu.sebep` saf kuralının sınavı.
// `sk_cuzdan_durtusu_guard.py` bunu `SKCuzdanDurtusu.swift` ile swiftc'de derleyip KOŞAR.
import Foundation

@main
struct Probe {
    static var iddia = 0
    static var dusen = 0

    static func bak(_ ad: String, _ kosul: Bool) {
        iddia += 1
        if kosul { print("✓ \(ad)") } else { dusen += 1; print("✕ \(ad)") }
    }

    static func veri(_ s: String) -> Data { Data(s.utf8) }

    static func main() {
        bak("D1 sk:wallet sebebi okunur",
            SKCuzdanDurtusu.sebep(veri(#"{"type":"sk:wallet","payload":{"reason":"starterPack"}}"#)) == "starterPack")
        bak("D2 başka tür dürtü değildir (clash:changed)",
            SKCuzdanDurtusu.sebep(veri(#"{"type":"clash:changed","payload":{"reason":"forge"}}"#)) == nil)
        bak("D3 sk:update (arena karesi) dürtü değildir",
            SKCuzdanDurtusu.sebep(veri(#"{"type":"sk:update","payload":{"tur":"sk:arena","matchId":"x","kind":"tick"}}"#)) == nil)
        bak("D4 sebepsiz sk:wallet yine dürtüdür (bakiye okunur, sebep boş)",
            SKCuzdanDurtusu.sebep(veri(#"{"type":"sk:wallet","payload":{}}"#)) == "")
        bak("D5 tanınmayan sebep kaybolmaz",
            SKCuzdanDurtusu.sebep(veri(#"{"type":"sk:wallet","payload":{"reason":"yeniSebep"}}"#)) == "yeniSebep")
        bak("D6 bozuk JSON dürtü değildir", SKCuzdanDurtusu.sebep(veri("{bozuk")) == nil)
        // D7 — payload'daki sayı OKUNMAZ: bakiye taşıyan sahte kare yalnız sebebi verir.
        bak("D7 payload sayısı okunmaz (yalnız sebep)",
            SKCuzdanDurtusu.sebep(veri(#"{"type":"sk:wallet","payload":{"reason":"topup","p1x":999999}}"#)) == "topup")
        bak("D8 sebep listesi 8 kalem", SKCuzdanDurtusu.sebepler.count == 8)
        print("IDDIA \(iddia) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
