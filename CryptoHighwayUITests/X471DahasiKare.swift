//
//  X471DahasiKare.swift — sk-orkestra#471 (TF 2017 son tarama 11)
//
//  Classic › Activity › «DAHASI ›» (sade düzen → bütün kartlar) → aşağı kaydırma. Debug'da `AmbientGate`
//  «KALICI İKİNCİ sürücü» assert'i uygulamayı düşürüyordu. Oyuncunun yolu: SK ☰ › MOD › CLASSIC (kabuk zaten
//  Classic'se doğrudan) → Activity → DAHASI → kaydır. Her tur ayrı süreç (sade düzen `@State`, açılışta kapalı).
//    · tur başına: DAHASI dokunuşu → 2 sn kaydırmasız bekleme (denetim 0,5 sn'de koşar) → 4 kaydırma → Pro sekmesi
//      → Activity sekmesine dönüş → 4 kaydırma. Her adımdan sonra süreç önde mi (`runningForeground`) ölçülür.
//  Ortam: SK_DIL (tr|en) · SK_KATEGORI (UIContentSizeCategory adı; boşsa L) · SK_TUR (varsayılan 3) ·
//  SK_KARE_DIZIN · SK_ETIKET. Perf YOK.
//

import XCTest

final class X471DahasiKare: XCTestCase {
    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var dil: String { env["SK_DIL"] == "en" ? "en" : "tr" }
    private var etiket: String { env["SK_ETIKET"] ?? (env["SK_KATEGORI"] == nil ? "L" : "AX1") }
    private var turSayisi: Int { Int(env["SK_TUR"] ?? "") ?? 3 }

    private func iz(_ s: String) { print("=== X471 \(etiket) \(dil) \(s) \(Self.saat()) ===") }

    private static func saat() -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss.SSS"
        return f.string(from: Date())
    }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(dil)-\(etiket)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(etiket)-\(ad).png"))
    }

    private func onde(_ app: XCUIApplication, _ adim: String) -> Bool {
        let ok = app.state == .runningForeground
        iz("\(adim): süreç \(ok ? "ÖNDE" : "DÜŞTÜ (state \(app.state.rawValue))")")
        return ok
    }

    private func classicActivity(_ app: XCUIApplication) -> XCUIElement {
        let activityTab = app.tabBars.buttons["Activity"]
        if !activityTab.waitForExistence(timeout: 25) {
            let menu = app.buttons[dil == "tr" ? "Menü" : "Menu"]
            XCTAssertTrue(menu.waitForExistence(timeout: 30), "ne Classic alt çubuğu ne SK ☰ var")
            menu.tap()
            let classic = app.buttons.matching(NSPredicate(format: "label ==[c] %@", "CLASSIC")).firstMatch
            XCTAssertTrue(classic.waitForExistence(timeout: 10), "SK çekmecesinde MOD › CLASSIC yok")
            classic.tap()
            XCTAssertTrue(activityTab.waitForExistence(timeout: 25), "Classic alt çubuğu (Activity) yok")
        }
        sleep(3)
        if !activityTab.isSelected { activityTab.tap(); sleep(2) }
        return activityTab
    }

    private func dahasi(_ app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label IN %@", ["Bütün kartları göster", "Show all cards"])).firstMatch
    }

    private func kaydir(_ app: XCUIApplication, _ n: Int) {
        let w = app.windows.firstMatch
        for _ in 0..<n {
            w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.75))
                .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.25)))
            usleep(400_000)
        }
    }

    private func kaydirYukari(_ app: XCUIApplication) {
        let w = app.windows.firstMatch
        w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
            .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7)))
        usleep(500_000)
    }

    func testDahasiKaydirmaVeDonus() {
        continueAfterFailure = false
        for tur in 1...turSayisi {
            let app = XCUIApplication()
            var arg = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-app_language", dil]
            if let k = env["SK_KATEGORI"] { arg += ["-UIPreferredContentSizeCategoryName", k] }
            app.launchArguments = arg
            app.launch()
            let activityTab = classicActivity(app)
            iz("tur \(tur): Classic Activity")

            let d = dahasi(app)
            var i = 0
            while !(d.exists && d.isHittable) && i < 14 { kaydir(app, 1); i += 1 }
            XCTAssertTrue(d.exists && d.isHittable, "tur \(tur): DAHASI düğmesi bulunamadı (\(i) kaydırma)")
            if tur == 1 { kaydet("t\(tur)-1-sade-dahasi") }
            iz("tur \(tur): DAHASI dokunuşu (\(i) kaydırma sonra)")
            d.tap()
            sleep(2)
            XCTAssertTrue(onde(app, "tur \(tur) DAHASI + 2 sn (kaydırmasız)"))
            kaydet("t\(tur)-2-dahasi-acik")
            kaydir(app, 4)
            sleep(2)
            XCTAssertTrue(onde(app, "tur \(tur) DAHASI + 4 kaydırma"))
            kaydet("t\(tur)-3-dahasi-kaydirma")

            // Geri dön, yeniden gir: Pro sekmesi → Activity sekmesi → kaydır.
            // Kaydırınca alt çubuk gizlenir: yukarı kaydırarak geri getir.
            let pro = app.tabBars.buttons["Pro"]
            var j = 0
            while !(pro.exists && pro.isHittable) && j < 8 { kaydirYukari(app); j += 1 }
            XCTAssertTrue(pro.waitForExistence(timeout: 5), "Pro sekmesi yok (\(j) geri kaydırma)")
            pro.tap(); sleep(2)
            XCTAssertTrue(onde(app, "tur \(tur) Pro sekmesi"))
            activityTab.tap(); sleep(2)
            XCTAssertTrue(onde(app, "tur \(tur) Activity'ye dönüş"))
            kaydir(app, 4)
            sleep(2)
            XCTAssertTrue(onde(app, "tur \(tur) dönüş + 4 kaydırma"))
            if tur == 1 { kaydet("t\(tur)-4-donus-kaydirma") }
            app.terminate()
        }
    }
}
