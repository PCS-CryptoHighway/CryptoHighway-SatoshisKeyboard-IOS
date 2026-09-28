// WS GERİ ÇEKİLME FİKSTÜRÜ — `WSGeriCekilme.swift` ile birlikte derlenir (ws_geri_cekilme_guard.py).
// A1 (DENETIM-M1D-E2E-2026-09-28): kesinti 60 s → dönüşte CANLI ≤ tavan + 5 s.

@main
struct Probe {
    static var iddia = 0
    static var dusen = 0

    static func bak(_ kosul: Bool, _ ad: String) {
        iddia += 1
        if kosul { print("✓ \(ad)") } else { dusen += 1; print("✕ \(ad)") }
    }

    static func main() {
        let tavan = WSGeriCekilme.tavan
        bak(tavan >= 30 && tavan <= 60, "G1 tavan 30–60 s (ölçülen \(Int(tavan)) s)")
        bak(WSGeriCekilme.azamiDeneme == nil, "G2 deneme sınırı yok (sonsuz)")
        let dizi = (1...8).map { Int(WSGeriCekilme.gecikme(deneme: $0)) }
        bak(dizi == [1, 2, 4, 8, 16, 30, 30, 30].map { min($0, Int(tavan)) }, "G3 dizi 1-2-4-8-16-tavan (ölçülen \(dizi))")
        bak(WSGeriCekilme.gecikme(deneme: 10_000) == tavan, "G4 çok büyük denemede taşma yok, tavanda")
        for kesinti in [31.0, 60, 120, 600, 3600] {
            let d = WSGeriCekilme.donustenSonraCanli(kesinti: kesinti)
            let s = d.map { String(format: "%.1f", $0) } ?? "ASLA"
            bak(d != nil && d! <= tavan + 5, "G5 kesinti \(Int(kesinti)) s → dönüşten sonra CANLI \(s) s ≤ \(Int(tavan) + 5) s")
        }
        // En kötü durum: 1–3600 s arası her yarım saniyelik kesinti.
        var enKotu = 0.0
        var hepsiDondu = true
        for adim in 2...7200 {
            guard let d = WSGeriCekilme.donustenSonraCanli(kesinti: Double(adim) / 2) else { hepsiDondu = false; break }
            enKotu = max(enKotu, d)
        }
        bak(hepsiDondu && enKotu <= tavan + 5, "G7 1–3600 s taraması: en kötü dönüş \(String(format: "%.1f", enKotu)) s ≤ \(Int(tavan) + 5) s")
        // Eski hâlin ısırdığını gör: 5 denemede durursa 60 s kesinti asla dönmez.
        bak(WSGeriCekilme.donustenSonraCanli(kesinti: 60, azamiDeneme: 5) == nil, "G6 kontrol: eski sınır 5 → 60 s kesintide ASLA (fikstür ısırır)")
        print("IDDIA \(iddia) DUSEN \(dusen)")
        if dusen > 0 { exit(1) }
    }
}

import Foundation
