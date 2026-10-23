//
//  Reforge414KareOlcum.swift
//  CryptoHighwayUITests
//
//  REFORGE 414 — KARAR 122 Ö-5: zincir yaprağı FORGE → QUANTUM REFORGE
//  (23 karakter, iki dilde aynı). Dar alanda yerleşim uyarlanır, ad
//  değişmez: kare en dar (SE) ve en geniş (16 Pro Max) aygıtta, EN + TR.
//  Aynı koşu LFA Teçhizatı ekranının mod kartı başlığını da çeker (yan
//  bulgu: «LFA Equipment» TR'de EN). Hüküm kareye bakan kurar; test yalnız
//  etiketleri basar. Sahte veri YOK; kare `SK_KARE_DIZIN`e
//  `<aygıt>-<dil>-<ekran>.png`.
//

import XCTest

final class Reforge414KareOlcum: XCTestCase {

    override func setUp() { continueAfterFailure = true }

    private var aygit: String {
        ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? "sim"
    }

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

    private func olc(_ dil: String, _ rota: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-uiProbe", rota]
        app.launch()
        let lfa = NSPredicate(format: "label BEGINSWITH[c] %@", "LFA")
        let var_ = app.descendants(matching: .any).matching(lfa).firstMatch.waitForExistence(timeout: 20)
        sleep(2)
        kaydet("\(aygit)-\(dil)-\(rota)")
        let etiketler = app.descendants(matching: .any).matching(lfa).allElementsBoundByIndex
            .prefix(5).map(\.label)
        print("=== REFORGE414 \(aygit) \(dil) \(rota): \(var_ ? "\(etiketler)" : "LFA ile başlayan etiket YOK") ===")
        app.terminate()
    }

    func testEN() { for r in ["forge", "equip"] { olc("en", r) } }
    func testTR() { for r in ["forge", "equip"] { olc("tr", r) } }
}
