//
//  Basis543UzunOlcum.swift
//  CryptoHighwayUITests
//
//  543-T8 d1 (Fable K1) — UZUN BASIŞ bir dokunuş = bir ateş, oyuncunun yolundan: Train › LESSONS › P01 START ›
//  TAKE-PROFIT katının «+» tuşu (`SKAksiyonTusu`, para göndermez: yalnız ızgarada bir sonraki ATR değeri).
//  `press(forDuration:)` 0,2 / 1,5 / 3 sn; her basıştan önce ve sonra değer okunur, ızgara sırası en çok 1 artmalı
//  (iki ateş = 2 adım). Sahte veri YOK: gerçek açık P01 seferi. Bulunamayan öğe «ölçülemedi».
//  Satır: `=== BASIS543 <süre> önce=<…> sonra=<…> adım=<n> ===`; kare `SK_KARE_DIZIN`.
//

import XCTest

final class Basis543UzunOlcum: XCTestCase {

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = ad
        ek.lifetime = .keepAlways
        add(ek)
        guard let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
    }

    /// TP satırının değeri: «… ATR» biçimli ilk metin (TP satırı SL'den önce çizilir).
    private func tpDegeri(_ app: XCUIApplication) -> String? {
        let atr = app.staticTexts.matching(NSPredicate(format: "label ENDSWITH %@", " ATR")).allElementsBoundByIndex
        return atr.min(by: { $0.frame.minY < $1.frame.minY })?.label
    }

    func testUzunBasis() {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk", "-app_language", "en"]
        app.launch()
        sleep(4)
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
        guard train.waitForExistence(timeout: 15) else { print("=== BASIS543 ölçülemedi: Train sekmesi yok ==="); return }
        train.tap()
        sleep(3)
        let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS"])).allElementsBoundByIndex
        if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", "Pick your exits")).firstMatch
        guard kart.waitForExistence(timeout: 10) else { kaydet("basis543-liste"); print("=== BASIS543 ölçülemedi: P01 kartı yok ==="); return }
        let basla = app.buttons.matching(NSPredicate(format: "label == %@", "START")).allElementsBoundByIndex
            .filter { $0.frame.minY > kart.frame.minY }.min(by: { $0.frame.minY < $1.frame.minY })
        guard let basla else { print("=== BASIS543 ölçülemedi: START yok ==="); return }
        basla.tap()
        sleep(6)
        // TP «+» tuşu: TP değerinin satırındaki en sağdaki düğme.
        var n = 0
        while tpDegeri(app) == nil && n < 8 { app.swipeUp(velocity: .slow); sleep(1); n += 1 }
        guard let ilk = tpDegeri(app) else { kaydet("basis543-oynatici"); print("=== BASIS543 ölçülemedi: TP katı yok (tur açık olabilir) ==="); return }
        let tpMetin = app.staticTexts.matching(NSPredicate(format: "label == %@", ilk)).firstMatch
        // Alt kapsül (yüzen sekme çubuğu) satırı örtmesin: TP satırı ekranın üst yarısına gelene kadar kaydır.
        let yari = app.windows.firstMatch.frame.height * 0.5
        var k = 0
        while tpMetin.exists && tpMetin.frame.midY > yari && k < 8 { app.swipeUp(velocity: .slow); sleep(1); k += 1 }
        // Değer değişince etiketi de değişir: «+» her seferinde GÜNCEL değer metninin satırından bulunur.
        func arti() -> XCUIElement? {
            guard let deger = tpDegeri(app) else { return nil }
            let metin = app.staticTexts.matching(NSPredicate(format: "label == %@", deger)).firstMatch
            guard metin.exists else { return nil }
            let m = metin.frame
            return app.buttons.allElementsBoundByIndex
                .filter { abs($0.frame.midY - m.midY) < 12 && $0.frame.minX > m.maxX - 4 && $0.isHittable }
                .max(by: { $0.frame.minX < $1.frame.minX })
        }
        guard arti() != nil else { kaydet("basis543-tp"); print("=== BASIS543 ölçülemedi: TP + tuşu yok ==="); return }
        kaydet("basis543-once")
        for sure in [0.2, 1.5, 3.0] {
            guard let tus = arti(), tus.isEnabled, let once = tpDegeri(app) else {
                print("=== BASIS543 \(sure) ölçülemedi: + kapalı (ızgaranın ucu) ==="); continue
            }
            tus.press(forDuration: sure)
            sleep(2)
            let sonra = tpDegeri(app) ?? "?"
            print("=== BASIS543 \(sure) önce=\(once) sonra=\(sonra) ===")
            kaydet("basis543-\(sure)")
        }
    }
}
