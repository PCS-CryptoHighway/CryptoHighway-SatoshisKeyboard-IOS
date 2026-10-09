//
//  CogulKareOlcum.swift
//  CryptoHighwayUITests
//
//  EN TEKİL/ÇOĞUL KARESİ (iOS Blok 156) — oyuncunun dokunduğu yoldan:
//  Envanter özeti "%1$@ relics · %2$@ items held" (`inventory.summary.count`,
//  `Localizable.stringsdict`). Sahte veri YOK: hesap ne taşıyorsa o görünür;
//  her filtre sekmesi açılır ve özet satırı okunur — 1 eşyalı sekme EN tekil
//  biçimi ("1 relic"), çok eşyalı sekme çoğulu gösterir. TR aynı yoldan.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`)
//  dizinine `<dil>-<ad>.png`; özet satırları `=== COGUL …` arasında günlükte.
//  Önkoşul: oturumlu sim klonu (SK-m1c emsali), yerel API.
//

import XCTest

final class CogulKareOlcum: XCTestCase {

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

    /// Özet satırı: "relic"/"item" (EN) ya da "relic"/"parça" (TR) taşıyan metin.
    private func ozet(_ app: XCUIApplication) -> String {
        let yuklem = NSPredicate(format: "label CONTAINS[c] 'item' OR label CONTAINS[c] 'parça'")
        let e = app.staticTexts.matching(yuklem).firstMatch
        return e.waitForExistence(timeout: 8) ? e.label : "(özet yok)"
    }

    private func envanter(_ dil: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-uiProbe", "inventory"]
        app.launch()
        Thread.sleep(forTimeInterval: 16)
        print("=== COGUL \(dil) tum: \(ozet(app)) ===")
        kaydet("envanter-tum", dil)
        print("=== COGUL \(dil) AGAC BASLA ===")
        print(app.debugDescription)
        print("=== COGUL \(dil) AGAC BITTI ===")
        let sekmeler = (ProcessInfo.processInfo.environment["SK_COGUL_SEKMELER"] ?? "")
            .split(separator: ",").map(String.init)
        for sekme in sekmeler {
            let e = app.buttons[sekme].firstMatch
            guard e.waitForExistence(timeout: 5) else { print("=== COGUL \(dil) \(sekme): sekme yok ==="); continue }
            e.tap()
            Thread.sleep(forTimeInterval: 2.5)
            print("=== COGUL \(dil) \(sekme): \(ozet(app)) ===")
            kaydet("envanter-\(sekme)", dil)
        }
        app.terminate()
    }

    func testEnvanterEN() { envanter("en") }
    func testEnvanterTR() { envanter("tr") }
}
