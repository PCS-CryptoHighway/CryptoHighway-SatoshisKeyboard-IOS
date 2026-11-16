//
//  K162Kare.swift
//  CryptoHighwayUITests
//
//  KARAR 162 kanıt karesi — Classic geçmiş kartı («Entry / Close», «Filled at» satırı) dolum okur. Yalnız yerel dev API,
//  oyuncunun yolundan: SK kabuğu › Pro › History şeridi; kart(lar) karede, kartların erişilebilirlik metni «=== K162 …»
//  satırına yazılır (uydurma yok). Sunucu bugün `exitPrice` taşımaz → kart `closePrice` basar (önceki hâlle aynı);
//  dolum farkı `k162_kapanis_dolum_guard` D/K yasalarında kanıtlanır. Emir YOK, pozisyon açılmaz / kapanmaz.
//  `TEST_RUNNER_SK_DIL` en|tr · `TEST_RUNNER_SK_KARE_DIZIN`. Perf YOK.
//

import XCTest

final class K162Kare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var dil: String { tr ? "tr" : "en" }

    private func iz(_ s: String) { print("=== K162 \(dil) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "xcui-\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        iz("kare \(ad)")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("xcui-\(dil)-\(ad).png"))
    }

    private func kaydir(_ app: XCUIApplication, oran: CGFloat) {
        let w = app.windows.firstMatch
        let bas: CGFloat = oran >= 0 ? 0.80 : 0.25
        w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: bas))
            .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: bas - oran)))
        usleep(900_000)
    }

    func testGecmisKarti() {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-sk_dunya", "pro", "-app_language", dil]
        app.launch()
        sleep(8)
        kaydet("0-pro")
        let gecmis = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'History' OR label CONTAINS[c] 'Geçmiş'")).firstMatch
        var n = 0
        while !(gecmis.exists && gecmis.isHittable) && n < 6 { kaydir(app, oran: 0.35); n += 1 }
        guard gecmis.exists && gecmis.isHittable else {
            iz("ölçülemedi: History şeridi yok"); kaydet("0-seritsiz"); app.terminate(); return
        }
        iz("şerit «\(gecmis.label)» çerçeve \(gecmis.frame)")
        gecmis.tap()
        sleep(4)
        kaydir(app, oran: 0.30)
        sleep(2)
        let giris = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Entry' OR label BEGINSWITH 'Giriş'"))
        iz("Entry / Close etiketi \(giris.count) kart")
        for i in 0..<min(giris.count, 4) { iz("etiket \(i): «\(giris.element(boundBy: i).label)»") }
        let degerler = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH '$' AND label CONTAINS ' / $'"))
        for i in 0..<min(degerler.count, 4) { iz("giriş / kapanış \(i): «\(degerler.element(boundBy: i).label)»") }
        let dolum = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Filled at' OR label CONTAINS 'fiyatından gerçekleşti'"))
        for i in 0..<min(dolum.count, 4) { iz("dolum satırı \(i): «\(dolum.element(boundBy: i).label)»") }
        kaydet("1-gecmis")
        kaydir(app, oran: 0.45)
        kaydet("2-gecmis-alt")
        app.terminate()
    }
}
