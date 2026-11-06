//
//  T4T6Kare.swift
//  CryptoHighwayUITests
//
//  TF 2015 kapısı T4–T6 kanıt kareleri (orkestra 938ef051). Sefer AÇMAZ, karar VERMEZ; yalnız bakar.
//    · Train kökü (Bugünün Dersi) — giriş tuşu sözü.
//    · LESSONS listesi — açık seferli kartın tuşu (T6) ve durum rozeti.
//    · `SK_DERSLER` (vars. «Read your liquidation line in time|…») — her dersin oynatıcısının üstü: şerit sayacı (T5) +
//      aralık etiketi (T4).
//  `SK_DIL` en|tr · `SK_KARE_DIZIN`. Bulunamayan öğe «=== T4T6 ölçülemedi: … ===».
//

import XCTest

final class T4T6Kare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }

    private func iz(_ s: String) { print("=== T4T6 \(s) \(Date()) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        iz("kare \(ad)")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
    }

    private func kaydir(_ app: XCUIApplication, yukari: Bool = true, adim: CGFloat = 0.30) {
        let w = app.windows.firstMatch
        let x = 4 / max(1, w.frame.width)
        let bas: CGFloat = yukari ? 0.78 : 0.22
        w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas))
            .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas + (yukari ? -adim : adim))))
    }

    private func basa(_ app: XCUIApplication) {
        for _ in 0..<8 { kaydir(app, yukari: false); usleep(250_000) }
    }

    private func ac(_ app: XCUIApplication) -> Bool {
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", tr ? "tr" : "en"]
        app.launch()
        sleep(4)
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
        guard train.waitForExistence(timeout: 20) else { return false }
        train.tap()
        sleep(4)
        return true
    }

    private func dersler(_ app: XCUIApplication) {
        basa(app)
        let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
            .filter { $0.isHittable }
        if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
    }

    func testKareler() {
        let app = XCUIApplication()
        guard ac(app) else { kaydet("acilis"); iz("ölçülemedi: Train açılamadı"); return }
        basa(app)
        kaydet("0-train-ust")
        kaydir(app); sleep(1)
        kaydet("0-train-bugun")
        dersler(app)
        kaydet("1-dersler-00")
        for i in 1...5 { kaydir(app, adim: 0.45); sleep(1); kaydet(String(format: "1-dersler-%02d", i)) }

        let basliklar = (env["SK_DERSLER"] ?? (tr ? "Likidasyon çizgini vaktinde oku|Riskini seç, 30 işleme dayan"
                                                   : "Read your liquidation line in time|Pick your risk, survive 30 trades"))
            .split(separator: "|").map(String.init)
        for (i, baslik) in basliklar.enumerated() {
            dersler(app)
            let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] %@", baslik)).firstMatch
            var n = 0
            while !kart.exists && n < 16 { kaydir(app); sleep(1); n += 1 }
            guard kart.exists else { iz("ölçülemedi: kart yok «\(baslik)»"); continue }
            var k = 0
            while kart.frame.minY > app.windows.firstMatch.frame.height * 0.55 && k < 8 { kaydir(app); sleep(1); k += 1 }
            kaydet("2-kart-\(i)")
            guard let t = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT", "CONTINUE", "DEVAM", "DEVAM ET"]))
                .allElementsBoundByIndex.filter({ $0.frame.minY > kart.frame.minY }).min(by: { $0.frame.minY < $1.frame.minY })
            else { iz("ölçülemedi: kart tuşu yok «\(baslik)»"); continue }
            iz("kart tuşu «\(t.label)» · \(baslik)")
            t.tap()
            sleep(6)
            // Oynatıcı: şerit sayacı görünene dek aşağı (sefer başlatılmaz).
            let sayac = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", tr ? "TUR" : "ROUND")).firstMatch
            var m = 0
            while !(sayac.exists && sayac.isHittable) && m < 20 { kaydir(app, adim: 0.2); usleep(600_000); m += 1 }
            if sayac.exists {
                iz("şerit sayaç «\(sayac.label)»")
                let h = app.windows.firstMatch.frame.height
                var j = 0
                while sayac.frame.minY > h * 0.35 && j < 6 { kaydir(app, adim: 0.15); usleep(500_000); j += 1 }
            } else { iz("ölçülemedi: şerit yok (sefer yok olabilir) «\(baslik)»") }
            kaydet("3-serit-\(i)")
            app.terminate()
            guard ac(app) else { return }
        }
    }
}
