//
//  UyanisKareOlcum.swift
//  CryptoHighwayUITests
//
//  UYANIŞ KARESİ (iOS Blok 143 · KARAR 88) — First Strike tablosu ve Arcade
//  tur sonucu GERÇEK akışla: canlı fiyat, yerel sunucu, gerçek strike
//  (15 sn) ve gerçek Arcade turu (60 sn). Sahte sonuç, kayıt oynatma YOK.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`)
//  dizinine `<dil>-<ad>.png` olarak yazılır; ayrıca XCTAttachment.
//  Ağaç dökümü `=== UYANIS …` işaretleri arasında günlüğe basılır.
//
//  Önkoşul: oturumlu sim klonu (SK-m1c emsali), yerel API, canlı fiyat.
//  Dokunduğu tek şey uyanışın kendi tuşları (LONG · UP); yazdığı veri
//  sunucunun dev veritabanındaki gerçek strike ve 1 gold'luk Arcade girişidir.
//

import XCTest

final class UyanisKareOlcum: XCTestCase {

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

    private func bekle(_ app: XCUIApplication, _ yuklem: String, _ sn: TimeInterval) -> Bool {
        let e = app.staticTexts.containing(NSPredicate(format: yuklem)).firstMatch
        let o = app.descendants(matching: .any).matching(NSPredicate(format: yuklem)).firstMatch
        let son = Date().addingTimeInterval(sn)
        while Date() < son {
            if e.exists || o.exists { return true }
            Thread.sleep(forTimeInterval: 1)
        }
        return false
    }

    private func baslat(_ dil: String, _ vurus: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-app_language", dil, "-skBeat", vurus]
        app.launch()
        Thread.sleep(forTimeInterval: 6)
        return app
    }

    private func strike(_ dil: String) {
        let app = baslat(dil, "strike-offer")
        let long = app.buttons.matching(NSPredicate(format: "label BEGINSWITH[c] 'LONG'")).firstMatch
        XCTAssertTrue(long.waitForExistence(timeout: 30), "LONG tuşu yok (canlı fiyat?)")
        long.tap()
        let tablo = dil == "tr" ? "label CONTAINS[c] 'İLK STRIKE'" : "label CONTAINS[c] 'FIRST STRIKE'"
        XCTAssertTrue(bekle(app, tablo, 60), "Strike tablosu gelmedi")
        Thread.sleep(forTimeInterval: 2)
        print("=== UYANIS strike \(dil) BASLA ===")
        print(app.debugDescription)
        print("=== UYANIS strike \(dil) BITTI ===")
        kaydet("strike-tablo", dil)
        app.terminate()
    }

    private func arcade(_ dil: String) {
        let app = baslat(dil, "arcade-call")
        let up = app.buttons.matching(NSPredicate(format: dil == "tr" ? "label BEGINSWITH 'YUKARI'" : "label BEGINSWITH 'UP'")).firstMatch
        XCTAssertTrue(up.waitForExistence(timeout: 90), "Arcade yön tuşu yok")
        // En küçük pay: oyuncunun gerçek sanal $ bakiyesi varsayılan payı
        // (100) karşılamayabilir; bakiye uydurulmaz, küçük pay seçilir.
        let enKucuk = app.buttons.matching(NSPredicate(format: "label BEGINSWITH '$10' OR label BEGINSWITH '10'")).firstMatch
        if enKucuk.exists { enKucuk.tap() }
        kaydet("arcade-cagri", dil)
        up.tap()
        let sonuc = dil == "tr" ? "label BEGINSWITH 'Fiyat '" : "label BEGINSWITH 'Price went'"
        XCTAssertTrue(bekle(app, sonuc, 200), "Arcade sonucu gelmedi")
        Thread.sleep(forTimeInterval: 2)
        print("=== UYANIS arcade \(dil) BASLA ===")
        print(app.debugDescription)
        print("=== UYANIS arcade \(dil) BITTI ===")
        kaydet("arcade-sonuc", dil)
        app.terminate()
    }

    func testStrikeEN() { strike("en") }
    func testStrikeTR() { strike("tr") }
    func testArcadeEN() { arcade("en") }
    func testArcadeTR() { arcade("tr") }
}
