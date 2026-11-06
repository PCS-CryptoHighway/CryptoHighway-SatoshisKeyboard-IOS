//
//  P12Genislik375Olcum.swift
//  CryptoHighwayUITests
//
//  I-P12b 375 pt SIĞMA ÖLÇÜMÜ — P12 «Loss mirror» ayna + tur defteri (P11 K4 yolu: XCTest + ImageRenderer, canlı hesap
//  yok). Uygulama `-sk_p12_375` ile açılır; `SKP12GenislikOlcumu` P12'in gerçek bileşenlerini fikstürle 375 pt'lik iki
//  cihazın alanında çizer ve her tek satır yazının gereken ölçeğini sayar. Bu test sonucu `p12.375.sonuc` etiketinden okur,
//  günlüğe `=== P12-375 …` satırlarıyla basar ve `|kesik=0|` iddia eder. Ölçüm gelmezse "ölçülemedi" diye düşer.
//

import XCTest

final class P12Genislik375Olcum: XCTestCase {

    private func olc(_ dil: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", dil, "-sk_p12_375"]
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            app.launchEnvironment["SK_KARE_DIZIN"] = dizin
        }
        app.launch()
        let sonuc = app.descendants(matching: .any).matching(identifier: "p12.375.sonuc").firstMatch
        let olculdu = NSPredicate(format: "label BEGINSWITH %@", "p12-375|" + dil + "|")
        expectation(for: olculdu, evaluatedWith: sonuc)
        waitForExpectations(timeout: 60)
        let metin = sonuc.label
        for satir in metin.split(separator: "\n") { print("=== P12-375 \(dil) · \(satir) ===") }
        // Yalnız ÖZET satırı: parça satırlarında da `kesik=0` geçer.
        let ozet = String(metin.split(separator: "\n").first ?? "")
        XCTAssertTrue(ozet.contains("|kesik=0|"), "P12 375 pt \(dil): kesik yazı var — \(ozet)")
        app.terminate()
    }

    func testEN() { olc("en") }
    func testTR() { olc("tr") }
}
