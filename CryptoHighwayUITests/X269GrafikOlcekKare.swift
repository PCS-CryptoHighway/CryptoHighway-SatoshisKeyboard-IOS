//
//  X269GrafikOlcekKare.swift
//  CryptoHighwayUITests
//
//  X269 KARESİ (TF 2017 öncesi): SK Terminal'de Fun 1,0× LONG açıkken grafik okunur mu, EN + TR.
//  Akış: Terminal → (önceki koşudan açık pozisyon kaldıysa KAPAT) → pozisyonsuz grafik → TEMİNAT 50 →
//  Tamam → LONG → grafik (GİRİŞ çizgisi, LİK ölçek dışı) → satır → KAPAT → pozisyonsuz grafik.
//  Sahne GERÇEK (yerel API, test hesabı, canlı fiyat); pozisyon test sonunda HER durumda kapatılır.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`) dizinine
//  `<dil>-<etiket>-<ad>.png`; etiket `TEST_RUNNER_SK_KARE_ETIKET` (önce / sonra). Ölçümler `=== X269 …`.
//

import XCTest

final class X269GrafikOlcekKare: XCTestCase {

    private var etiket: String { ProcessInfo.processInfo.environment["SK_KARE_ETIKET"] ?? "kare" }

    private func kaydet(_ ad: String, _ dil: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(dil)-\(etiket)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(etiket)-\(ad).png"))
        }
    }

    private func bul(_ app: XCUIApplication, _ yuklem: NSPredicate, kez: Int = 8, yukari: Bool = true) -> XCUIElement? {
        // Alt kapsül (Fun · Train · … · Pro) ekranın dibini örter: XCUITest arkasındaki tuşu yine «hittable»
        // sayar, dokunuş kapsüle düşer (ilk koşu: KAPAT → Pro sekmesi). Yalnız üst bar ile kapsül arası bant.
        let boy = app.frame.height
        for _ in 0...kez {
            if let e = app.descendants(matching: .any).matching(yuklem).allElementsBoundByIndex.first(where: {
                $0.exists && $0.isHittable && $0.frame.minY > boy * 0.17 && $0.frame.maxY < boy * 0.80
            }) {
                return e
            }
            if yukari { app.swipeUp(velocity: .slow) } else { app.swipeDown(velocity: .slow) }
            Thread.sleep(forTimeInterval: 1)
        }
        return nil
    }

    private func basaDon(_ app: XCUIApplication) {
        for _ in 0..<6 { app.swipeDown(velocity: .fast) }
        Thread.sleep(forTimeInterval: 3)
    }

    private func kapatTusu(_ dil: String) -> NSPredicate {
        NSPredicate(format: "elementType == %d AND label ==[c] %@", XCUIElement.ElementType.button.rawValue, dil == "tr" ? "KAPAT" : "CLOSE")
    }

    private func kapat(_ app: XCUIApplication, _ dil: String) -> Bool {
        guard let k = bul(app, kapatTusu(dil), kez: 10) else { return false }
        k.tap()
        Thread.sleep(forTimeInterval: 6)
        return true
    }

    private func grafikOlc(_ app: XCUIApplication, _ dil: String, _ ad: String) {
        let w = app.webViews.firstMatch
        print("=== X269 \(dil) \(etiket) \(ad) grafik çerçeve \(w.exists ? "\(Int(w.frame.minY))…\(Int(w.frame.maxY))" : "yok") ===")
    }

    private func kos(_ dil: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-kabukProbe", "-sk_kabuk", "sk", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-sk_dunya", "terminal"]
        app.launch()
        Thread.sleep(forTimeInterval: 12)
        for ad in ["TRY IT", "DENE"] where app.buttons[ad].exists { app.buttons[ad].tap(); Thread.sleep(forTimeInterval: 2) }

        let long = NSPredicate(format: "elementType == %d AND label BEGINSWITH[c] 'LONG'", XCUIElement.ElementType.button.rawValue)
        guard bul(app, long, kez: 10) != nil else {
            print("=== X269 \(dil) \(etiket) LONG tuşu yok: ölçülemedi ===")
            kaydet("long-yok", dil)
            app.terminate()
            return
        }
        if app.descendants(matching: .any).matching(kapatTusu(dil)).firstMatch.exists {
            print("=== X269 \(dil) \(etiket) önceki koşudan açık pozisyon → kapatıldı: \(kapat(app, dil)) ===")
        }
        basaDon(app)
        grafikOlc(app, dil, "pozisyonsuz")
        kaydet("1-pozisyonsuz", dil)

        guard let alan = bul(app, NSPredicate(format: "elementType == %d", XCUIElement.ElementType.textField.rawValue), kez: 10) else {
            print("=== X269 \(dil) \(etiket) TEMİNAT alanı yok: ölçülemedi ===")
            app.terminate()
            return
        }
        alan.tap()
        Thread.sleep(forTimeInterval: 1)
        alan.typeText("50")
        let tamam = app.buttons[dil == "tr" ? "Tamam" : "Done"]
        if tamam.waitForExistence(timeout: 4) { tamam.tap() }
        Thread.sleep(forTimeInterval: 3)
        guard let ac = bul(app, long, kez: 6), ac.isEnabled else {
            print("=== X269 \(dil) \(etiket) LONG kapalı (canlı fiyat / sunucu?): ölçülemedi ===")
            kaydet("long-kapali", dil)
            app.terminate()
            return
        }
        ac.tap()
        Thread.sleep(forTimeInterval: 8)
        let satir = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'LONG' AND label CONTAINS 'x'")).allElementsBoundByIndex
            .filter { $0.exists && $0.elementType != .button }.prefix(3).map(\.label)
        print("=== X269 \(dil) \(etiket) pozisyon satırı: \(satir.joined(separator: " | ")) ===")
        basaDon(app)
        Thread.sleep(forTimeInterval: 4)
        grafikOlc(app, dil, "long")
        kaydet("2-long-grafik", dil)
        Thread.sleep(forTimeInterval: 20)   // canlı tik: ölçek yeni mumlarla da okunur kalır mı
        kaydet("3-long-grafik-20sn", dil)

        let kapandi = kapat(app, dil)
        print("=== X269 \(dil) \(etiket) pozisyon kapatıldı: \(kapandi) ===")
        kaydet("4-kapanis", dil)
        basaDon(app)
        let kalan = app.descendants(matching: .any).matching(kapatTusu(dil)).firstMatch.exists
        print("=== X269 \(dil) \(etiket) açık pozisyon kalan: \(kalan ? "VAR" : "yok") ===")
        kaydet("5-sonra-pozisyonsuz", dil)
        app.terminate()
        XCTAssertTrue(kapandi && !kalan, "pozisyon kapanmadı — elle kapatılmalı")
    }

    func testX269EN() { kos("en") }

    func testX269TR() { kos("tr") }
}
