//
//  X442CekmeceKare.swift — sk-orkestra#442 (TF 2017 son tarama 7)
//
//  Classic kabukta çekmece (yan menü) → MOD anahtarı → SK dönüşü. `-uiProbe` YOK, `-sk_kabuk` YOK:
//  oyuncunun yolu SK ☰ › MOD › CLASSIC ile başlar, Classic'ten SK'ya dönüş yalnız dokunuşla.
//    1. SK ☰ (Menu/Menü) → MOD › CLASSIC.
//    2. Classic Activity: seçili «Activity» sekmesine iki kez tekrar dokun → çekmece AÇILMAZ (sekme `.main`,
//       ikinci dokunuş sayfayı tepeye alır, A11). Tarama 7'nin denediği yol; kayıt için ölçülür.
//    3. Classic Activity üst şeridine (ACTIVITY başlığı + durum kartı, `TopNavigatorBar` düğmesi) dokun → çekmece.
//    4. Çekmece › MOD › SATOSHI'S KEYBOARD → SK ☰ yeniden görünür.
//  Ortam: SK_DIL (tr|en) · SK_KATEGORI (UIContentSizeCategory adı; boşsa L) · SK_KARE_DIZIN · SK_ETIKET.
//

import XCTest

final class X442CekmeceKare: XCTestCase {
    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var dil: String { env["SK_DIL"] == "en" ? "en" : "tr" }
    private var etiket: String { env["SK_ETIKET"] ?? (env["SK_KATEGORI"] == nil ? "L" : "AX1") }

    private func iz(_ s: String) { print("=== X442 \(etiket) \(dil) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(dil)-\(etiket)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(etiket)-\(ad).png"))
    }

    private func modDugmesi(_ app: XCUIApplication, _ ad: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label ==[c] %@", ad)).firstMatch
    }

    func testClassicCekmeceSKDonusu() {
        continueAfterFailure = false
        let app = XCUIApplication()
        var arg = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-app_language", dil]
        if let k = env["SK_KATEGORI"] { arg += ["-UIPreferredContentSizeCategoryName", k] }
        app.launchArguments = arg
        app.launch()

        let menu = app.buttons[dil == "tr" ? "Menü" : "Menu"]
        XCTAssertTrue(menu.waitForExistence(timeout: 40), "SK ☰ yok (uygulama SK'da açılmadı)")
        sleep(2)
        kaydet("1-sk-acilis")
        menu.tap()
        let classic = modDugmesi(app, "CLASSIC")
        XCTAssertTrue(classic.waitForExistence(timeout: 10), "SK çekmecesinde MOD › CLASSIC yok")
        kaydet("2-sk-cekmece")
        classic.tap()

        // Classic kök: alt çubuk LFA | Activity | Pro.
        let activityTab = app.tabBars.buttons["Activity"]
        XCTAssertTrue(activityTab.waitForExistence(timeout: 20), "Classic alt çubuğu (Activity) yok")
        sleep(3)
        if !activityTab.isSelected { activityTab.tap(); sleep(2) }
        kaydet("3-classic-activity")

        // Tarama 7'nin yolu: seçili Activity'ye tekrar dokunuş.
        activityTab.tap(); sleep(1); activityTab.tap(); sleep(2)
        let skMod = modDugmesi(app, "SATOSHI'S KEYBOARD")
        iz("tekrar dokunuş sonrası çekmece: \(skMod.exists ? "AÇIK" : "kapalı")")
        kaydet("4-classic-activity-tekrar-dokunus")

        // Classic çekmece girişi: üst şerit (ACTIVITY başlığı).
        let baslik = app.staticTexts.matching(NSPredicate(format: "label ==[c] %@", "ACTIVITY"))
            .allElementsBoundByIndex.first { $0.frame.minY < 400 && $0.frame.minY > 0 }
        XCTAssertNotNil(baslik, "Classic Activity üst şeridinde ACTIVITY başlığı yok")
        baslik?.tap()
        XCTAssertTrue(skMod.waitForExistence(timeout: 10), "üst şerit dokunuşu çekmeceyi açmadı (MOD anahtarı yok)")
        sleep(1)
        iz("üst şerit → çekmece AÇIK")
        kaydet("5-classic-cekmece-ust-serit")

        skMod.tap()
        XCTAssertTrue(menu.waitForExistence(timeout: 20), "SATOSHI'S KEYBOARD sonrası SK ☰ yok (SK'ya dönülmedi)")
        sleep(2)
        iz("SK'ya dönüldü")
        kaydet("6-sk-donus")
    }
}
