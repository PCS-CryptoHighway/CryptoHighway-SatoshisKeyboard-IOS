//
//  Manip237KareOlcum.swift
//  CryptoHighwayUITests · iOS Blok 237 · Manipulation defter kartı EN+TR karesi
//
//  Ölçüm: `-kabukProbe -sk_kabuk sk -sk_yol manipulation` ile Manipulation
//  ekranı; SPREAD/MAKAS etiketi varsa değeri yazdırır (`%` taşıyorsa 🔴
//  birim hatası; `$` taşımalı). Dev sunucuda SK_MANIP bayrağı kapalı ya da
//  sunucu yoksa kart doğmaz → KAPALI/OFFLINE satırı yazdırılır ve makas
//  "ölçülemedi (dolu defter yok)" — dürüst boşluk, sahte veri yok.
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`).
//

import XCTest

final class Manip237KareOlcum: XCTestCase {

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

    private func oge(_ app: XCUIApplication, _ yuklem: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: yuklem)).firstMatch
    }

    private func olc(_ dil: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-kabukProbe", "-sk_kabuk", "sk", "-sk_yol", "manipulation", "-noPushPrompt",
                               "-noAutoDailyReturn", "-noAchievementPop", "-app_language", dil]
        app.launch()
        Thread.sleep(forTimeInterval: 12)
        let baslik = oge(app, dil == "tr" ? "label CONTAINS 'MANİPÜLASYON' OR label CONTAINS 'MANIPULATION'" : "label CONTAINS 'MANIPULATION'")
        print("=== MANIP237 \(dil) başlık: \(baslik.exists ? "«\(baslik.label)»" : "ölçülemedi (öğe yok)") ===")
        let kapali = oge(app, dil == "tr"
                         ? "label CONTAINS 'AÇIK DEĞİL' OR label CONTAINS 'ÇEVRİMDIŞI' OR label CONTAINS 'BOŞ'"
                         : "label CONTAINS 'NOT OPEN' OR label CONTAINS 'OFFLINE' OR label CONTAINS 'EMPTY'")
        print("=== MANIP237 \(dil) durum satırı: \(kapali.exists ? "«\(kapali.label)»" : "yok (defter hazır?)") ===")
        let makasSozu = dil == "tr" ? "MAKAS" : "SPREAD"
        let makas = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", makasSozu)).firstMatch
        var kaydirma = 0
        while !makas.exists && kaydirma < 4 && !kapali.exists {
            app.swipeUp(velocity: .slow)
            Thread.sleep(forTimeInterval: 1.5)
            kaydirma += 1
        }
        if makas.exists {
            let yuzde = makas.label.contains("%")
            let dolar = makas.label.contains("$")
            print("=== MANIP237 \(dil) makas «\(makas.label)» dolar=\(dolar) yüzde=\(yuzde) kaydırma \(kaydirma) ===")
            XCTAssertFalse(yuzde, "makas yüzde basıyor — Server spread = ask − bid DOLAR")
            XCTAssertTrue(dolar, "makas $ taşımıyor")
        } else {
            print("=== MANIP237 \(dil) makas ölçülemedi (dolu defter yok — bayrak kapalı / OFFLINE / boş piyasa) ===")
        }
        kaydet("manip-defter", dil)
        app.terminate()
    }

    func testManipEN() { olc("en") }
    func testManipTR() { olc("tr") }
}
