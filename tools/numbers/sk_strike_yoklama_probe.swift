// sk_strike_yoklama_guard fikstürü — `SKStrikeYoklama` bloğu (nöbet onu
// `SKUyanisStrikeServisi.swift`ten söküp bu dosyayla derler) GERÇEKTEN koşar.
//
// Y3 HIZ + HİZA: 15 sn'lik strike boyunca saniyede en çok 1 istek; son
// uyanış bitişe hizalı: sonuç gecikmesi ≤ 1,5 × RTT (istek bitişten RTT/2 sonra
// sunucuda, cevap RTT/2 daha); eski 250 ms yoklamada ≤ 250 ms + RTT idi.

@main
enum SKStrikeYoklamaProbe {
    static var iddia = 0
    static var dusen = 0

    static func bak(_ ad: String, _ kosul: Bool) {
        iddia += 1
        if kosul { print("✓ \(ad)") } else { dusen += 1; print("✕ \(ad)") }
    }

    /// Sunucunun GET'i: `kalan` > 0 → açık, değilse sonuç. RTT 0 (yerel en kötü hâl: en sık istek).
    static func strikeSimule(sureMs: Int, rttMs: Int) -> (istek: Int, sonucGecikmesiMs: Int, enKisaAralikMs: Int) {
        var an = 0, istek = 0, enKisa = Int.max, onceki: Int? = nil
        while true {
            istek += 1
            if let o = onceki { enKisa = min(enKisa, an - o) }
            onceki = an
            let sunucuAni = an + rttMs / 2
            let kalan = sureMs - sunucuAni
            an += rttMs
            if kalan <= 0 { return (istek, an - sureMs, enKisa) }
            an += SKStrikeYoklama.sonrakiBeklemeMs(kalanMs: kalan)
        }
    }

    static func main() {
        let a = SKStrikeYoklama.aralikMs
        bak("aralık 1000 ms (saniyede 1)", a == 1000)
        bak("kalan bilinmiyor → aralık", SKStrikeYoklama.sonrakiBeklemeMs(kalanMs: nil) == a)
        bak("kalan uzun → aralık", SKStrikeYoklama.sonrakiBeklemeMs(kalanMs: 14_600) == a)
        bak("kalan aralıktan kısa → bitişe hizalı (400)", SKStrikeYoklama.sonrakiBeklemeMs(kalanMs: 400) == 400)
        bak("kalan 0 → aralık (sıkı döngü yok)", SKStrikeYoklama.sonrakiBeklemeMs(kalanMs: 0) == a)
        bak("kalan negatif → aralık (sıkı döngü yok)", SKStrikeYoklama.sonrakiBeklemeMs(kalanMs: -30) == a)
        for rtt in [0, 40, 180] {
            let s = strikeSimule(sureMs: 15_000, rttMs: rtt)
            print("  Y3 rtt=\(rtt) ms: istek=\(s.istek) · sonuç gecikmesi=\(s.sonucGecikmesiMs) ms · en kısa aralık=\(s.enKisaAralikMs) ms")
            bak("rtt \(rtt): 15 sn'de ≤ 16 istek", s.istek <= 16)
            bak("rtt \(rtt): sonuç gecikmesi ≤ 1,5 × rtt (aralık eklenmez)", s.sonucGecikmesiMs <= rtt * 3 / 2 + 1)
        }
        let yavas = strikeSimule(sureMs: 15_000, rttMs: 0)
        bak("rtt 0 (en sık hâl): tam 16 istek = 15 aralık + bitişte 1", yavas.istek == 16)
        print("IDDIA \(iddia) DUSEN \(dusen)")
        if dusen > 0 { exit(1) }
    }
}

#if canImport(Darwin)
import Darwin
#endif
