//
//  K163Kare.swift
//  CryptoHighwayUITests
//
//  K163 (DERSLER KARAR 163, 2026-11-16 · Ajan P2) — oyuncunun yolundan, yalnız yerel dev API, SANAL $. Pozisyon AÇILMAZ.
//    · testHucre — `SK_EKRAN` pro | market | coinbtc: aralık çiplerinin hücre çerçeveleri + çevredeki öğeler (çakışma ölçümü),
//                  ardından kenar dokunuşları: hücrenin iç kenarı (üst / alt 2 pt içeride) çipi SEÇER; hücrenin 3 pt dışı
//                  çipi SEÇMEZ (komşu kendi dokunuşunu alır). Seçim `isSelected` (TimeButtons `.isSelected`) ile okunur.
//    · testSerit — Pro'yu sekme şeridi (Positions …) yapışana dek kaydırır, her adımda kare + şeridin çerçevesi.
//  `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_ETIKET` (sonra|once). Perf YOK.
//

import XCTest

final class K163Kare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] != "en" }
    private var dil: String { tr ? "tr" : "en" }
    private var etiket: String { env["SK_ETIKET"] ?? "sonra" }
    private var ekran: String { env["SK_EKRAN"] ?? "pro" }

    private func iz(_ s: String) { print("=== K163 \(etiket) \(dil) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(etiket)-\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(etiket)-\(dil)-\(ad).png"))
    }

    private func baslat(_ ek: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        // CoinDetail yalnız Classic'in probe rotasında (`MainTabView` `coinbtc`); SK kabuğu o rotayı taşımaz.
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", ekran == "coinbtc" ? "classic" : "sk",
                               "-app_language", dil] + ek
        app.launch()
        return app
    }

    private var adlar: [String] { tr ? ["Süre", "1DK", "1GÜN", "7GÜN", "Tümü"] : ["Time", "1m", "1D", "1W", "All"] }

    private func cip(_ app: XCUIApplication, _ ad: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label == %@", ad)).firstMatch
    }

    private func secili(_ app: XCUIApplication) -> String {
        adlar.first { cip(app, $0).exists && cip(app, $0).isSelected } ?? "yok"
    }

    private func dokun(_ app: XCUIApplication, _ x: CGFloat, _ y: CGFloat) {
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: y)).tap()
        usleep(1_200_000)
    }

    func testHucre() {
        let arg: [String] = ekran == "pro" ? ["-sk_dunya", "pro"] : ["-uiProbe", ekran]
        let app = baslat(arg)
        sleep(12)
        kaydet("hucre-\(ekran)-0")
        let ilk = cip(app, adlar[0])
        guard ilk.waitForExistence(timeout: 10) else { iz("\(ekran) ölçülemedi: çip yok"); app.terminate(); return }
        var birlesik = CGRect.null
        for ad in adlar {
            let e = cip(app, ad)
            iz("\(ekran) hücre «\(ad)» \(e.exists ? "\(e.frame) seçili \(e.isSelected)" : "yok")")
            if e.exists { birlesik = birlesik.union(e.frame) }
        }
        // Çevre: hücre satırının 40 pt üstü ve altı içinde çerçevesi olan öğeler (çakışma ölçümü).
        let bant = birlesik.insetBy(dx: 0, dy: -40)
        // Canlı ağaç kayar (fiyat akıyor): tek anlık görüntü üzerinden taranır.
        var duz: [XCUIElementSnapshot] = []
        func gez(_ s: XCUIElementSnapshot) { duz.append(s); s.children.forEach(gez) }
        if let kok = try? app.snapshot() { gez(kok) }
        var sayi = 0
        for o in duz {
            let f = o.frame
            guard !f.isEmpty, f.height < 400, f.width < 380, f.intersects(bant), !adlar.contains(o.label) else { continue }
            guard [.button, .staticText, .image, .other, .cell, .link].contains(o.elementType) else { continue }
            let ust = birlesik.minY - f.maxY, alt = f.minY - birlesik.maxY
            iz("\(ekran) komşu \(o.elementType.rawValue) «\(o.label.prefix(36))» \(f) · hücre üstüne mesafe \(String(format: "%.1f", ust)) · altına \(String(format: "%.1f", alt)) · çakışma \(f.intersects(birlesik))")
            sayi += 1
            if sayi > 40 { break }
        }
        // Kenar dokunuşları: hedef çip 1DK ↔ 7GÜN dönüşümlü (önce öteki seçilir).
        for (hedef, oteki) in [(adlar[1], adlar[3]), (adlar[3], adlar[1])] {
            let h = cip(app, hedef)
            guard h.exists else { continue }
            let f = h.frame
            for (ad, y, beklenen) in [("üst iç kenar", f.minY + 2, true), ("alt iç kenar", f.maxY - 2, true),
                                      ("üst 3 pt dışı", f.minY - 3, false), ("alt 3 pt dışı", f.maxY + 3, false)] {
                cip(app, oteki).tap(); usleep(900_000)
                // Dışarıdaki dokunuş komşuyu açabilir (coin kartı / sayfa): önce sayfa varsa kapat.
                dokun(app, f.midX, y)
                let s = secili(app)
                let sonuc = (s == hedef) == beklenen ? "DOĞRU" : "YANLIŞ"
                iz("\(ekran) kenar «\(hedef)» \(ad) y\(Int(y)) → seçili «\(s)» \(sonuc)")
                if !beklenen || sonuc == "YANLIŞ" { kaydet("hucre-\(ekran)-\(hedef)-\(ad.replacingOccurrences(of: " ", with: "-"))") }
                // Açılan sayfayı kapat (coin seçimi vb.): ekranın üstünden aşağı süpür.
                if !cip(app, oteki).isHittable {
                    let w = app.windows.firstMatch
                    w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.12))
                        .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95)))
                    sleep(2)
                }
            }
        }
        kaydet("hucre-\(ekran)-son")
        app.terminate()
    }

    func testSerit() {
        let app = baslat(["-sk_dunya", "pro"])
        sleep(12)
        let w = app.windows.firstMatch
        let sekme = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", tr ? "Pozisyon" : "Positions")).firstMatch
        // Açık pozisyon yokken liste kısa, sayfa şerit yapışmadan dibe varır: uzun liste için `SK_SEKME` (Geçmiş / Açık Emirler).
        if let ad = env["SK_SEKME"] {
            let s = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", ad)).firstMatch
            var k = 0
            while !(s.exists && s.isHittable) && k < 6 {
                let x = 6 / max(1, w.frame.width)
                w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.75))
                    .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.45)))
                sleep(1); k += 1
            }
            if s.exists { s.tap(); sleep(3) }
            iz("şerit sekme «\(ad)» \(s.exists ? "seçildi" : "yok")")
        }
        for n in 0..<9 {
            iz("şerit \(n) sekme \(sekme.exists ? "\(sekme.frame)" : "yok") · pencere \(w.frame)")
            kaydet(String(format: "serit-%02d", n))
            let x = 6 / max(1, w.frame.width)
            w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.75))
                .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.45)))
            sleep(2)
        }
        app.terminate()
    }
}
