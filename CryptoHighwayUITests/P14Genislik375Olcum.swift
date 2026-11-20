//
//  P14Genislik375Olcum.swift
//  CryptoHighwayUITests
//
//  I-P14a GÖRSEL KABUL + 375 pt SIĞMA ÖLÇÜMÜ — P14 kare 2 (P11 yolu: XCTest + ImageRenderer, canlı hesap yok). Uygulama
//  `-sk_p14_375` ile açılır; `SKP14GenislikOlcumu` ürünün `SKP14KurulumYuzeyi`ni Server'ın gerçek önizleme cevabıyla 375 pt'lik
//  iki cihazın alanında çizer, kareleri `SK_KARE_DIZIN`e yazar. Test `p14.375.sonuc`tan okur, `|kesik=0|` ve on yedi parça (kare 2 sekiz + poz sözleri + I-P14b kare 3 üç + kare 4 dört + en uzun berabere; #136 +2) iddia
//  eder. Ölçüm gelmezse "ölçülemedi" diye düşer.
//

import XCTest

final class P14Genislik375Olcum: XCTestCase {

    private func olc(_ dil: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", dil, "-sk_p14_375"]
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            app.launchEnvironment["SK_KARE_DIZIN"] = dizin
        }
        app.launch()
        let sonuc = app.descendants(matching: .any).matching(identifier: "p14.375.sonuc").firstMatch
        let olculdu = NSPredicate(format: "label BEGINSWITH %@", "p14-375|" + dil + "|")
        expectation(for: olculdu, evaluatedWith: sonuc)
        waitForExpectations(timeout: 60)
        let metin = sonuc.label
        for satir in metin.split(separator: "\n") { print("=== P14-375 \(dil) · \(satir) ===") }
        // Yalnız ÖZET satırı: parça satırlarında da `kesik=0` geçer.
        let ozet = String(metin.split(separator: "\n").first ?? "")
        XCTAssertTrue(ozet.contains("|parca=17|"), "P14 375 pt \(dil): fikstür çözülmedi — \(ozet)")
        XCTAssertTrue(ozet.contains("|kesik=0|"), "P14 375 pt \(dil): kesik yazı var — \(ozet)")
        app.terminate()
    }

    func testEN() { olc("en") }
    func testTR() { olc("tr") }
}
