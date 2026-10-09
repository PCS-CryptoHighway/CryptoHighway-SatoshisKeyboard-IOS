//
//  KlavyeKareOlcum.swift
//  CryptoHighwayUITests
//
//  KLAVYE KARESİ (iOS Blok 150 · KARAR 57 d) — TR eşya adı "klavye" dört
//  yüzeyde, oyuncunun dokunduğu yoldan: (1) forge "Eşya Seç" sayfası (Master
//  eşyası yokken boş liste cümlesi) · (2) envanter ⓘ → tier rehberi (Standard
//  örneği). Kuşanma + kaldıraç etiketi `-uiProbe market`te dokunuşsuz
//  görünür (simctl karesi). Sahte veri YOK: hesap ne taşıyorsa o görünür.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`)
//  dizinine `<dil>-<ad>.png`; ağaç dökümü `=== KLAVYE …` arasında günlükte.
//  Önkoşul: oturumlu sim klonu (SK-m1c emsali), yerel API. Hiçbir şey yazmaz.
//

import XCTest

final class KlavyeKareOlcum: XCTestCase {

    private func kaydet(_ app: XCUIApplication, _ ad: String, _ dil: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(ad).png"))
        }
        print("=== KLAVYE \(ad) \(dil) BASLA ===")
        print(app.debugDescription)
        print("=== KLAVYE \(ad) \(dil) BITTI ===")
    }

    private func ac(_ rota: String, _ dil: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-uiProbe", rota]
        app.launch()
        Thread.sleep(forTimeInterval: 16)
        return app
    }

    private func bas(_ app: XCUIApplication, _ etiket: String) -> Bool {
        let e = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@", etiket)).firstMatch
        guard e.waitForExistence(timeout: 10) else { return false }
        e.tap()
        Thread.sleep(forTimeInterval: 3)
        return true
    }

    private func forge(_ dil: String, _ dugme: String) {
        let app = ac("forge", dil)
        XCTAssertTrue(bas(app, dugme), "forge seçim düğmesi yok: \(dugme)")
        kaydet(app, "forge-sec", dil)
        app.terminate()
    }

    private func tier(_ dil: String, _ bilgi: String) {
        let app = ac("inventory", dil)
        XCTAssertTrue(bas(app, bilgi), "envanter tier ⓘ yok: \(bilgi)")
        kaydet(app, "tier-rehber", dil)
        app.terminate()
    }

    func testForgeTR() { forge("tr", "Eşya Seç") }
    func testForgeEN() { forge("en", "Choose Item") }
    func testTierTR() { tier("tr", "Kademeler ne demek?") }
    func testTierEN() { tier("en", "What do tiers mean?") }
}
