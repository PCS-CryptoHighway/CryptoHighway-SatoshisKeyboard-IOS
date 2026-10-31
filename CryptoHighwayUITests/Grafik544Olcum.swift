//
//  Grafik544Olcum.swift
//  CryptoHighwayUITests
//
//  GRAFİK 544 — R3 I2 (KARAR 142) Train grafiği, oyuncunun yolundan, EN + TR:
//  Train › DERSLER › ders kartı (`SK_DERS_EN` / `SK_DERS_TR`) › START › oynatıcı. Grafik ekranın üstünde:
//  kare `-0`, sonra grafik EKRANDA kalarak `SK_BEKLE` sn (varsayılan 40) canlı tik — Time Profiler bu
//  pencerede bağlanır (`=== GRAFIK544 bekleme …` satırı işarettir) — sonra kare `-1`.
//  Taban (a6812ae1, 1m alan) ile yeni (ders aralığında mum) AYNI test, aynı sim, aynı ekran.
//  Sahte veri YOK: gerçek DB seferi (sim klonunun test hesabı). Bulunamayan öğe «ölçülemedi».
//

import XCTest

final class Grafik544Olcum: XCTestCase {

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
        let ders = ortam["SK_DERS"] ?? "P01"
        let etiket = ortam["SK_ETIKET"] ?? "yeni"
        let ad = "\(etiket)-\(dil)-\(ders)"
        let baslikMetni = ortam[dil == "tr" ? "SK_DERS_TR" : "SK_DERS_EN"] ?? ders
        let bekle = UInt32(ortam["SK_BEKLE"] ?? "40") ?? 40
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                               "-sk_kabuk", "sk", "-app_language", dil]
        app.launch()
        sleep(4)
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train", "Eğitim", "Antrenman"])).firstMatch
        guard train.waitForExistence(timeout: 15) else {
            kaydet(app, "\(ad)-acilis"); print("=== GRAFIK544 \(ad) ölçülemedi: Train sekmesi yok ==="); return
        }
        train.tap()
        sleep(3)
        let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
        if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", baslikMetni)).firstMatch
        var n = 0
        while !kart.isHittable && n < 10 { app.swipeUp(); n += 1 }
        guard kart.exists else { kaydet(app, "\(ad)-liste"); print("=== GRAFIK544 \(ad) ölçülemedi: kart yok ==="); return }
        let tuslar = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT"])).allElementsBoundByIndex
        guard let basla = tuslar.filter({ $0.frame.minY > kart.frame.minY }).min(by: { $0.frame.minY < $1.frame.minY }),
              basla.frame.minY - kart.frame.minY < 120 else {
            kaydet(app, "\(ad)-liste"); print("=== GRAFIK544 \(ad) ölçülemedi: START yok ==="); return
        }
        basla.tap()
        sleep(8)
        kaydet(app, "\(ad)-0")
        // Yığında tek WKWebView kuralı (M3-MIMARI §6): ekrandaki web görünümü sayısı.
        print("=== GRAFIK544 \(ad) WKWebView \(app.webViews.count) ===")
        print("=== GRAFIK544 \(ad) bekleme başladı \(bekle) sn ===")
        sleep(bekle)
        print("=== GRAFIK544 \(ad) bekleme bitti ===")
        kaydet(app, "\(ad)-1")
    }

    func testGrafikEN() { kos("en") }
    func testGrafikTR() { kos("tr") }
}
