//
//  X384EksenKare.swift
//  CryptoHighwayUITests
//
//  X384 · denetim tur 20 şart 1 — «Güncel Piyasa» ekseninin uç sayıları kartın İÇİNDE mi, beşi aynı boyda mı.
//  Oyuncunun yolu (`-uiProbe activity`), TR + EN, varsayılan + XL metin boyu. Ölçü a11y çerçevelerinden
//  (`=== X384 …` satırları): uç sayının dış kenarı ↔ kart kenarı (ekran kenarından 16 × W/393 pt; kartın yatay
//  iç payı yok). Sahte veri yok; öğe bulunamazsa «ölçülemedi». Kare `SK_KARE_DIZIN`e `<dil>-<boy>.png`.
//

import XCTest

final class X384EksenKare: XCTestCase {

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = ad
        ek.lifetime = .keepAlways
        add(ek)
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
        }
    }

    private func ilk(_ app: XCUIApplication, _ etiket: String) -> XCUIElement? {
        let hepsi = app.staticTexts.matching(NSPredicate(format: "label == %@", etiket)).allElementsBoundByIndex
            .filter { $0.exists && $0.frame.width > 0 }
        return hepsi.min { $0.frame.minY < $1.frame.minY }   // yatay eksen dikey eksenden önce gelir
    }

    private func kos(_ dil: String, _ boy: String, _ kategori: String?) {
        let app = XCUIApplication()
        var arg = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                   "-app_language", dil, "-sk_kabuk", "sk", "-uiProbe", "activity"]   // SK kabuğu: Pro › Activity (Parça S yolu)
        if let k = kategori { arg += ["-UIPreferredContentSizeCategoryName", k] }
        app.launchArguments = arg
        app.launch()
        Thread.sleep(forTimeInterval: 8)
        let ekran = app.windows.firstMatch.frame
        let solUc = dil == "tr" ? "-1,0" : "-1.0"
        // Eksen satırı ekranın orta bandına gelene dek kaydır (öğe ekran dışındayken de çerçevesi okunur).
        for _ in 0..<14 {
            guard let e = ilk(app, solUc) else {
                app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.75))
                    .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)))
                Thread.sleep(forTimeInterval: 1.2); continue
            }
            let y = e.frame.midY
            if y > ekran.height * 0.35 && y < ekran.height * 0.65 { break }
            let yukari = y >= ekran.height * 0.65
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: yukari ? 0.7 : 0.4))
                .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: yukari ? 0.5 : 0.6)))
            Thread.sleep(forTimeInterval: 1.2)
        }
        kaydet("\(dil)-\(boy)-\(Int(ekran.width))")
        let kenar = 16 * ekran.width / 393
        let sayilar = dil == "tr" ? ["-1,0", "-0,5", "0", "0,5", "1,0"] : ["-1.0", "-0.5", "0", "0.5", "1.0"]
        var boylar: [String] = []
        for s in sayilar {
            guard let e = ilk(app, s) else { print("=== X384 \(dil) \(boy) «\(s)» ölçülemedi (öğe yok) ==="); continue }
            boylar.append(String(format: "%@ h%.1f", s, e.frame.height))
            if s == sayilar.first {
                print(String(format: "=== X384 %@ %@ W%.0f sol uç «%@» minX %.1f · kart kenarı %.1f · pay %.1f ===",
                             dil, boy, ekran.width, s, e.frame.minX, kenar, e.frame.minX - kenar))
            }
            if s == sayilar.last {
                print(String(format: "=== X384 %@ %@ W%.0f sağ uç «%@» maxX %.1f · kart kenarı %.1f · pay %.1f ===",
                             dil, boy, ekran.width, s, e.frame.maxX, ekran.width - kenar, ekran.width - kenar - e.frame.maxX))
            }
        }
        print("=== X384 \(dil) \(boy) yükseklikler: \(boylar.joined(separator: " · ")) ===")
        app.terminate()
    }

    func testX384EksenKare() {
        let diller = ProcessInfo.processInfo.environment["SK_KARE_DIL"].map { [$0] } ?? ["tr", "en"]
        for dil in diller {
            kos(dil, "L", nil)
            kos(dil, "XL", "UICTContentSizeCategoryXL")
        }
    }
}
