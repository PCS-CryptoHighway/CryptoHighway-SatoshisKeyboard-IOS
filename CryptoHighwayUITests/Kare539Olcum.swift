//
//  Kare539Olcum.swift
//  CryptoHighwayUITests
//
//  KARE 539 — TF 2013 kabulü DURUR düzeltmeleri, oyuncunun yolundan, EN + TR:
//  Train › ders kartı (`SK_DERS_EN` / `SK_DERS_TR` başlığı) › START › oynatıcı. Üst şerit (tur sayacı, D2) karesi,
//  sonra yavaş kaydırarak her ekran (P02 kesme satırı + KÂR AL D5/G3 · defter TP amber D1).
//  Sahte veri YOK: gerçek DB seferi (sim klonunun test hesabı). Bulunamayan öğe «ölçülemedi».
//  Kare `SK_KARE_DIZIN` dizinine `<dil>-<ders>-<n>.png`; ağaç `.txt`; sayaç `=== KARE539 …` satırı.
//

import XCTest

final class Kare539Olcum: XCTestCase {

    private func kaydet(_ app: XCUIApplication, _ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = ad
        ek.lifetime = .keepAlways
        add(ek)
        guard let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
        try? app.debugDescription.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).txt"),
                                        atomically: true, encoding: .utf8)
    }

    private func kos(_ dil: String) {
        let ortam = ProcessInfo.processInfo.environment
        let ders = ortam["SK_DERS"] ?? "P05"
        let baslikMetni = ortam[dil == "tr" ? "SK_DERS_TR" : "SK_DERS_EN"] ?? ders
        let adim = Int(ortam["SK_ADIM"] ?? "8") ?? 8
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                               "-sk_kabuk", "sk", "-app_language", dil]
        app.launch()
        sleep(4)
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train", "Eğitim", "Antrenman"])).firstMatch
        guard train.waitForExistence(timeout: 15) else {
            kaydet(app, "\(dil)-\(ders)-acilis"); print("=== KARE539 \(dil) \(ders) ölçülemedi: Train sekmesi yok ==="); return
        }
        train.tap()
        sleep(3)
        let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
        if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", baslikMetni)).firstMatch
        var n = 0
        while !kart.isHittable && n < 10 { app.swipeUp(); n += 1 }
        guard kart.exists else { kaydet(app, "\(dil)-\(ders)-liste"); print("=== KARE539 \(dil) \(ders) ölçülemedi: kart yok ==="); return }
        let tuslar = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT"])).allElementsBoundByIndex
        guard let basla = tuslar.filter({ $0.frame.minY > kart.frame.minY }).min(by: { $0.frame.minY < $1.frame.minY }),
              basla.frame.minY - kart.frame.minY < 120 else {
            kaydet(app, "\(dil)-\(ders)-liste"); print("=== KARE539 \(dil) \(ders) ölçülemedi: START yok ==="); return
        }
        basla.tap()
        sleep(6)
        kaydet(app, "\(dil)-\(ders)-0")
        let sayac = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@ OR label BEGINSWITH %@", "ROUND ", "TUR ")).firstMatch
        print("=== KARE539 \(dil) \(ders) sayaç: \(sayac.exists ? sayac.label : "ölçülemedi (yok)") ===")
        for i in 1...adim {
            app.swipeUp(velocity: .slow)
            sleep(2)
            kaydet(app, "\(dil)-\(ders)-\(i)")
        }
    }

    func testKareEN() { kos("en") }
    func testKareTR() { kos("tr") }
}
