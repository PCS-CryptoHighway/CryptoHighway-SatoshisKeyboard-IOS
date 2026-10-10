//
//  Emir201KareOlcum.swift
//  CryptoHighwayUITests
//
//  EMİR 201 KARESİ (iOS Blok 201) — SK Terminal emir panelinin dipnotu
//  (`terminal.order.optional`, web `order.optional` aynası), EN + TR:
//  kabuk açılış dünyası terminal; panel ekranın altında kaldığı için cümle
//  görünene kadar yukarı kaydırılır. Sahte veri YOK; görünmeyen "ölçülemedi".
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` dizinine `<dil>-emir.png`; ölçümler
//  `=== EMIR201 …` satırlarında günlükte. Hiçbir şey yazmaz.
//

import XCTest

final class Emir201KareOlcum: XCTestCase {

    private func kaydet(_ ad: String, _ dil: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(ad).png"))
        }
    }

    private func olc(_ dil: String, _ cumle: String, _ komsular: [String]) {
        let app = XCUIApplication()
        app.launchArguments = ["-kabukProbe", "-sk_kabuk", "sk", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil]
        app.launch()
        Thread.sleep(forTimeInterval: 12)
        let hedef = app.staticTexts.matching(NSPredicate(format: "label == %@", cumle)).firstMatch
        var kaydirma = 0
        while !(hedef.exists && hedef.isHittable && hedef.frame.maxY < app.frame.maxY * 0.8) && kaydirma < 4 {
            app.swipeUp(velocity: .slow)
            Thread.sleep(forTimeInterval: 1.5)
            kaydirma += 1
        }
        if hedef.exists {
            print("=== EMIR201 \(dil) cümle «\(hedef.label)» frame \(hedef.frame) kaydırma \(kaydirma) ===")
        } else {
            print("=== EMIR201 \(dil) cümle ölçülemedi (öğe yok) ===")
        }
        for k in komsular {
            let e = app.staticTexts.matching(NSPredicate(format: "label == %@", k)).firstMatch
            print("=== EMIR201 \(dil) komşu «\(k)»: \(e.exists ? "\(e.frame)" : "yok") ===")
        }
        kaydet("emir", dil)
        app.terminate()
    }

    func testEmirEN() {
        olc("en", "Stop-loss, take-profit and trailing stop are optional", ["TRAILING STOP", "Size"])
    }

    func testEmirTR() {
        olc("tr", "Zarar durdur, kâr al ve izleyen stop isteğe bağlıdır", ["İZLEYEN STOP", "Boyut"])
    }
}
