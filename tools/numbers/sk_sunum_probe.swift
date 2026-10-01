// sk_sunum_guard fikstürü — `SKSunumKurali.swift` + `SKGirdiGecikmesi.swift`
// + `SKUyanisVuruslari.swift` + `SKSaat.swift` + `SKSistemZamani.swift` ile
// derlenir ve KOŞAR (M5 · I6-b). Kural tablosu adlı hikâyelerle; yüzdelik
// web emsalinin (`input-latency.ts`) İKİNCİ bir yazımıyla karşılaştırılır.

import Foundation

@main
enum SKSunumProbe {
    static var iddia = 0
    static var dusen = 0

    static func bak(_ ad: String, _ kosul: Bool) {
        iddia += 1
        if kosul { print("✓ \(ad)") } else { dusen += 1; print("✕ \(ad)") }
    }

    static func dto(_ json: String) -> SKSunumDurumuDTO? {
        try? JSONDecoder().decode(SKSunumDurumuDTO.self, from: Data(json.utf8))
    }

    static func acik(_ ortam: String?, _ guc: [String], kum: Bool = true) -> SKSunumHali {
        SKSunumKurali.hal(.cevap(SKSunumDurumuDTO(acik: true, roller: ["ADMIN"], sunucuOrtami: ortam, guc: guc,
                                                  kumHavuzu: kum, saatOfsetMs: 0, zorlaTurleri: ["relic", "item"])))
    }

    /// Web `percentile` — ikinci yazım (JS: `Math.floor((p / 100) * sorted.length)`).
    static func webYuzdelik(_ v: [Double], _ p: Double) -> Double {
        if v.isEmpty { return 0 }
        let s = v.sorted()
        return s[min(s.count - 1, Int(floor((p / 100) * Double(s.count))))]
    }

    static func main() {
        let tum = ["beat", "bilgi", "sessiz", "gecikme", "saat", "zorla"]
        let temel = ["beat", "bilgi", "sessiz", "gecikme"]

        // ── D2 · kim görür
        let tam = dto(#"{"acik":true,"roller":["ADMIN"],"sunucuOrtami":"local","guc":["beat","bilgi","sessiz","gecikme","saat","zorla"],"kumHavuzu":true,"saatOfsetMs":600000,"zorlaTurleri":["relic","item"]}"#)
        bak("sözleşme örneği çözülür (S6-c `sunumDurumu`)", tam != nil)
        if let tam, case .acik(let y) = SKSunumKurali.hal(.cevap(tam)) {
            bak("200 + acik → yetki · 6 güç", y.gucler.count == 6)
            bak("ofset taşınır (600000)", y.saatOfsetMs == 600_000)
            bak("ortam local", y.ortam == .local)
        } else {
            bak("200 + acik → yetki", false)
        }
        bak("acik:false → kapalı", SKSunumKurali.hal(.cevap(dto(#"{"acik":false}"#)!)) == .kapali)
        bak("404 (rol ya da bayrak yok) → kapalı", SKSunumKurali.hal(.durum(404)) == .kapali)
        bak("401 → kapalı", SKSunumKurali.hal(.durum(401)) == .kapali)
        bak("403 → kapalı", SKSunumKurali.hal(.durum(403)) == .kapali)
        bak("500 → ulaşılamadı (rol bilinmiyor)", SKSunumKurali.hal(.durum(500)) == .ulasilamadi)
        bak("ağ → ulaşılamadı", SKSunumKurali.hal(.ulasilamadi) == .ulasilamadi)
        bak("oturum yok → kapalı", SKSunumKurali.hal(.oturumYok) == .kapali)
        bak("jest yalnız yetkiyle", SKSunumKurali.jestBaglanir(acik("local", temel)))
        for h in [SKSunumHali.bilinmiyor, .kapali, .ulasilamadi] {
            bak("jest yok: \(h)", !SKSunumKurali.jestBaglanir(h))
            bak("panel yok (prob kapalı): \(h)", !SKSunumKurali.panelAcilir(h, probe: false))
        }
        bak("prob (DEBUG) paneli açar", SKSunumKurali.panelAcilir(.kapali, probe: true))
        let minimal = dto(#"{"acik":true}"#)
        bak("eksik alan cevabı düşürmez", minimal != nil)
        if let minimal {
            let h = SKSunumKurali.hal(.cevap(minimal))
            bak("eksik güç = verilmemiş güç (beat yok)", !SKSunumKurali.cizilir(.beat, h, sunucuKapali: false, probe: false))
            bak("eksik ortam = üretim (fail-closed)", SKSunumKurali.yetki(minimal).ortam == .production)
        }
        bak("bilinmeyen güç adı yok sayılır",
            SKSunumKurali.yetki(dto(#"{"acik":true,"guc":["beat","ucmak"]}"#)!).gucler == [.beat])

        // ── D3 · saat / zorla yalnız üretim dışı + kum havuzu + sunucu ayakta
        for g in [SKSunumGucu.saat, .zorla] {
            bak("\(g): local + kum havuzu → çizilir", SKSunumKurali.cizilir(g, acik("local", tum), sunucuKapali: false, probe: false))
            bak("\(g): staging + kum havuzu → çizilir", SKSunumKurali.cizilir(g, acik("staging", tum), sunucuKapali: false, probe: false))
            bak("\(g): production → YOK (sunucu gönderse de)", !SKSunumKurali.cizilir(g, acik("production", tum), sunucuKapali: false, probe: false))
            bak("\(g): bilinmeyen ortam 'prod' → YOK", !SKSunumKurali.cizilir(g, acik("prod", tum), sunucuKapali: false, probe: false))
            bak("\(g): ortam yok → YOK", !SKSunumKurali.cizilir(g, acik(nil, tum), sunucuKapali: false, probe: false))
            bak("\(g): kum havuzu dışı → YOK", !SKSunumKurali.cizilir(g, acik("local", tum, kum: false), sunucuKapali: false, probe: false))
            bak("\(g): sunucu kapalı → YOK", !SKSunumKurali.cizilir(g, acik("local", tum), sunucuKapali: true, probe: false))
            bak("\(g): güç listede yok → YOK", !SKSunumKurali.cizilir(g, acik("local", temel), sunucuKapali: false, probe: false))
            bak("\(g): prob sunucu gücü VERMEZ", !SKSunumKurali.cizilir(g, .kapali, sunucuKapali: false, probe: true))
        }
        for g in [SKSunumGucu.beat, .bilgi, .sessiz, .gecikme] {
            bak("\(g): üretimde de çizilir", SKSunumKurali.cizilir(g, acik("production", temel), sunucuKapali: false, probe: false))
            bak("\(g): sunucu kapalıyken sürer", SKSunumKurali.cizilir(g, acik("production", temel), sunucuKapali: true, probe: false))
            bak("\(g): yetkisiz → YOK", !SKSunumKurali.cizilir(g, .kapali, sunucuKapali: false, probe: false))
            bak("\(g): prob (DEBUG) → çizilir", SKSunumKurali.cizilir(g, .kapali, sunucuKapali: false, probe: true))
        }

        // ── Sunucu kapalı: yetki korunur; 404 geri alır
        let a = acik("local", tum)
        let r1 = SKSunumKurali.yenile(a, .ulasilamadi)
        bak("açıkken ağ düştü → yetki kalır + sunucu kapalı", r1.hal == a && r1.sunucuKapali)
        let r2 = SKSunumKurali.yenile(a, .durum(503))
        bak("açıkken 503 → yetki kalır + sunucu kapalı", r2.hal == a && r2.sunucuKapali)
        let r3 = SKSunumKurali.yenile(a, .durum(404))
        bak("açıkken 404 → yetki geri alındı", r3.hal == .kapali && !r3.sunucuKapali)
        let r4 = SKSunumKurali.yenile(.kapali, .ulasilamadi)
        bak("kapalıyken ağ → yetki DOĞMAZ", r4.hal == .ulasilamadi)

        // ── Saat adımları
        bak("+1m", SKSunumKurali.yeniOfset(0, adim: 60_000) == 60_000)
        bak("tavan +31 gün", SKSunumKurali.yeniOfset(SKSunumKurali.saatTavaniMs, adim: 3_600_000) == SKSunumKurali.saatTavaniMs)
        bak("adımlar web paneli (+1m +10m +1h)", SKSunumKurali.saatAdimlariMs == [60_000, 600_000, 3_600_000])

        // ── Beat tablosu: 12 satır, `waking` yok, etiket anı tabloyla aynı
        let tablo = SKUyanisVuruslari.tablo
        bak("tablo 12 satır", tablo.count == 12)
        bak("etiket kümesi = tablo (waking yok)", Set(SKSunumMetni.vuruslar.keys) == Set(tablo))
        for v in tablo {
            let et = SKSunumMetni.vuruslar[v] ?? ""
            let bas = et.components(separatedBy: " · ").first ?? ""
            let an: Double?
            if bas.contains(":") {
                let p = bas.split(separator: ":").compactMap { Double($0) }
                an = p.count == 2 ? p[0] * 60 + p[1] : nil
            } else {
                an = Double(bas.replacingOccurrences(of: " s", with: ""))
            }
            bak("etiket anı = tablo anı: \(v.rawValue)", an != nil && an == v.tabloSaniyesi)
        }

        // ── Gecikme: web yüzdeliğiyle birebir
        bak("boş → p50 0", SKGirdiGecikmesi().ozet == .init(sayi: 0, p50: 0, p95: 0, son: 0))
        var g = SKGirdiGecikmesi()
        for i in 1...100 { g.ekle(Double(101 - i)) }
        let deg = (1...100).map(Double.init)
        bak("p50 = web (51)", g.ozet.p50 == webYuzdelik(deg, 50) && g.ozet.p50 == 51)
        bak("p95 = web (96)", g.ozet.p95 == webYuzdelik(deg, 95) && g.ozet.p95 == 96)
        var tohum: UInt64 = 0x9E37_79B9_7F4A_7C15
        var rast: [Double] = []
        var g2 = SKGirdiGecikmesi()
        for _ in 0..<500 {
            tohum = tohum &* 6364136223846793005 &+ 1442695040888963407
            let v = Double(tohum >> 40) / 1000
            rast.append(v)
            g2.ekle(v)
        }
        let son240 = Array(rast.suffix(240))
        bak("halka 240", g2.ornekler.count == 240 && g2.ornekler == son240)
        for p in [1.0, 10, 50, 90, 95, 99, 100] {
            bak("rastgele 500 → p\(Int(p)) = web", SKGirdiGecikmesi.yuzdelik(g2.ornekler, p) == webYuzdelik(son240, p))
        }
        var g3 = SKGirdiGecikmesi()
        g3.ekle(-3)
        g3.ekle(.nan)
        bak("negatif → 0, NaN düşer", g3.ornekler == [0])

        // ── SKSaat + SKSistemZamani
        let k = SKSistemZamani()
        let m1 = k.monotonMs
        let m2 = k.monotonMs
        bak("monoton geri gitmez", m2 >= m1)
        let fark = abs(k.cihazEpochMs - Int64(Date().timeIntervalSince1970 * 1000))
        bak("duvar saati sistemle aynı (|fark| < 2 sn)", fark < 2_000)
        var s = SKSaat()
        bak("hizalanmadı → bilinmiyor söylenir", !s.hizalandiMi)
        s.hizala(sunucuEpochMs: 1_000_000, cihazEpochMs: 400_000, gidisDonusMs: 40)
        bak("fark = sunucu + rtt/2 − cihaz (600020)", s.sunucuFarkiMs == 600_020)
        let simdi = s.simdiEpochMs(k)
        bak("kaynaklı okuma = cihaz + fark", abs(simdi - (k.cihazEpochMs + 600_020)) < 1_000)

        print("IDDIA \(iddia) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
