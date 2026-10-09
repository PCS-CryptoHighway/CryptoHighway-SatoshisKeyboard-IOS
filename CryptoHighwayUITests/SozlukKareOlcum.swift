//
//  SozlukKareOlcum.swift
//  CryptoHighwayUITests
//
//  SÖZLÜK KARESİ (iOS Blok 155 · KARAR 57 f · slot = yuva) — oyuncunun
//  dokunduğu yoldan: (1) Quantum Reforge ekranı başlığı ("Eşya Reforge") ve
//  "Eşya Seç" sayfası · (2) market kapat düğmeleri (Short/Long Kapat ·
//  Tümünü Kapat) · (3) klavyesiz hesapta Long denemesi → sunucu cevabı ne
//  ise o (KEYBOARD_REQUIRED ise kuşan hatası "Crypto yuvasına"). Sahte veri
//  YOK: hesap ne taşıyorsa o görünür.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`)
//  dizinine `<dil>-<ad>.png`; ağaç dökümü `=== SOZLUK …` arasında günlükte.
//  Önkoşul: oturumlu sim klonu (SK-m1c emsali), yerel API.
//

import XCTest

final class SozlukKareOlcum: XCTestCase {

    private func kaydet(_ app: XCUIApplication, _ ad: String, _ dil: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(ad).png"))
        }
        print("=== SOZLUK \(ad) \(dil) BASLA ===")
        print(app.debugDescription)
        print("=== SOZLUK \(ad) \(dil) BITTI ===")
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
        kaydet(app, "forge", dil)
        XCTAssertTrue(bas(app, dugme), "forge seçim düğmesi yok: \(dugme)")
        kaydet(app, "forge-sec", dil)
        app.terminate()
    }

    private func market(_ dil: String, _ long: String) {
        let app = ac("market", dil)
        kaydet(app, "market", dil)
        if bas(app, long) {
            Thread.sleep(forTimeInterval: 4)
            kaydet(app, "market-long", dil)
        } else {
            print("=== SOZLUK market-long \(dil): '\(long)' düğmesi bulunamadı ===")
        }
        app.terminate()
    }

    func testForgeTR() { forge("tr", "Eşya Seç") }
    func testForgeEN() { forge("en", "Choose Item") }
    func testMarketTR() { market("tr", "Long") }
    func testMarketEN() { market("en", "Long") }
}
