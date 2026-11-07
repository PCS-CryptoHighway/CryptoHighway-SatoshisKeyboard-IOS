//
//  P11Genislik375Olcum.swift
//  CryptoHighwayUITests
//
//  I-P11b 375 pt SIĞMA ÖLÇÜMÜ — P11 «Fees inside R» karne + kart satırı (P10 K4 yolu: XCTest + ImageRenderer, canlı hesap
//  yok). Uygulama `-sk_p11_375` ile açılır; `SKP11GenislikOlcumu` P11'in gerçek bileşenlerini fikstürle 375 pt'lik iki
//  cihazın alanında çizer ve her tek satır yazının gereken ölçeğini sayar. Bu test sonucu `p11.375.sonuc` etiketinden okur,
//  günlüğe `=== P11-375 …` satırlarıyla basar ve `|kesik=0|` iddia eder. Ölçüm gelmezse "ölçülemedi" diye düşer.
//

import XCTest

final class P11Genislik375Olcum: XCTestCase {

    private func olc(_ dil: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", dil, "-sk_p11_375"]
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            app.launchEnvironment["SK_KARE_DIZIN"] = dizin
        }
        app.launch()
        let sonuc = app.descendants(matching: .any).matching(identifier: "p11.375.sonuc").firstMatch
        let olculdu = NSPredicate(format: "label BEGINSWITH %@", "p11-375|" + dil + "|")
        expectation(for: olculdu, evaluatedWith: sonuc)
        waitForExpectations(timeout: 60)
        let metin = sonuc.label
        for satir in metin.split(separator: "\n") { print("=== P11-375 \(dil) · \(satir) ===") }
        // Yalnız ÖZET satırı: parça satırlarında da `kesik=0` geçer.
        let ozet = String(metin.split(separator: "\n").first ?? "")
        XCTAssertTrue(ozet.contains("|kesik=0|"), "P11 375 pt \(dil): kesik yazı var — \(ozet)")
        // I-P15b: P15 parçaları gerçekten çizildi mi (fikstür çözülmezse parça sessizce düşer, «kesik 0» boş kalır).
        for ad in ["p15KarneBos", "p15KarneAra", "p15KarneBitti", "p15KarneHepsiYok", "p15Defter"] {
            XCTAssertTrue(metin.contains("mini|\(ad)|") && metin.contains("se|\(ad)|"), "P11 375 pt \(dil): P15 parçası \(ad) ölçülmedi")
        }
        // X56: tp-sl-tur olay tostu yedi cümlede ölçüldü mü (Server cümlesi; kesik 0 özet satırında).
        for ad in ["p01-tp", "p01-sl", "p01-void", "p11-tp", "p11-tp-eksi", "p11-sl", "p11-void"] {
            XCTAssertTrue(metin.contains("mini|olay-\(ad)|") && metin.contains("se|olay-\(ad)|"), "P11 375 pt \(dil): olay tostu \(ad) ölçülmedi")
        }
        // X15: P11 bileti Server'ın gerçek dolum fikstürüyle çizilir (SIZE = dolum adedi · dolum ücreti satırı).
        XCTAssertTrue(metin.contains("mini|bilet|") && metin.contains("se|bilet|"), "P11 375 pt \(dil): bilet ölçülmedi")
        app.terminate()
    }

    func testEN() { olc("en") }
    func testTR() { olc("tr") }
}
