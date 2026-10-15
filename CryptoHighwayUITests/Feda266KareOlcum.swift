//
//  Feda266KareOlcum.swift
//  CryptoHighwayUITests
//
//  FEDA 266 KARESİ — KARAR 96: Reforge'da yakılan eşyanın TR sözü «feda».
//  Oyuncunun yolundan, gerçek dokunuşla (`-uiProbe` yığın kusuru Blok 262'de;
//  ona dayanılmaz): Pro › TUTORIALS/REHBERLER çipi → rehber merkezi →
//  Quantum Reforge rehberi · Tier Sistemi rehberi. Her rehber aşağı
//  kaydırılarak karelenir; ekrandaki metinde «kurban» · «feda» · «buton» ·
//  «düğme» (KARAR 99, 266 eki) sayılır ve günlüğe yazılır. Sahte veri YOK; görünmeyen "ölçülemedi".
//
//  Kare `SK_KARE_DIZIN` (runner ortamı) dizinine `<dil>-<ad>-<n>.png`;
//  ölçümler `=== FEDA266 …` satırlarında.
//

import XCTest

final class Feda266KareOlcum: XCTestCase {

    private var dil = "tr"

    private func baslat(_ dil: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                               "-sk_kabuk", "sk", "-app_language", dil]
        app.launch()
        return app
    }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(ad).png"))
        }
    }

    private func surukle(_ app: XCUIApplication, _ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat) {
        app.coordinate(withNormalizedOffset: CGVector(dx: x0, dy: y0))
            .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: x1, dy: y1)),
                   withVelocity: .slow, thenHoldForDuration: 0.3)
    }

    private func ekranda(_ app: XCUIApplication, _ d: XCUIElement) -> Bool {
        guard d.exists else { return false }
        let f = d.frame
        return f.width > 0 && f.minX >= 0 && f.maxX <= app.frame.width
    }

    /// Görünen metinde «kurban» ve «feda» satırları.
    private func olc(_ app: XCUIApplication, _ ad: String) {
        let metin = app.staticTexts.allElementsBoundByIndex.map(\.label)
        let tr = Locale(identifier: "tr")
        func say(_ s: String) -> [String] { metin.filter { $0.lowercased(with: tr).contains(s) } }
        let kurban = say("kurban"), feda = say("feda"), buton = say("buton"), dugme = say("düğme")
        print("=== FEDA266 \(dil) \(ad): kurban \(kurban.count) \(kurban) · feda \(feda.count) · buton \(buton.count) \(buton) · düğme \(dugme.count) \(dugme) ===")
    }

    private func rehber(_ satir: [String], _ ad: String) {
        let app = baslat(dil)
        Thread.sleep(forTimeInterval: 12)
        let pro = app.buttons["Pro"]
        guard pro.waitForExistence(timeout: 10) else { print("=== FEDA266 \(dil) \(ad): ölçülemedi (Pro yok) ==="); return }
        pro.tap()
        Thread.sleep(forTimeInterval: 3)
        let cip = app.buttons.matching(NSPredicate(format: "label IN %@", ["TUTORIALS", "REHBERLER"])).firstMatch
        var i = 0
        while !ekranda(app, cip) && i < 12 { surukle(app, 0.85, 0.136, 0.35, 0.136); i += 1 }
        guard ekranda(app, cip) else { print("=== FEDA266 \(dil) \(ad): ölçülemedi (rehber çipi yok) ==="); return }
        cip.tap()
        Thread.sleep(forTimeInterval: 3)
        let hedef = app.descendants(matching: .any)
            .matching(NSCompoundPredicate(orPredicateWithSubpredicates:
                satir.map { NSPredicate(format: "label BEGINSWITH %@", $0) })).firstMatch
        var j = 0
        while !(hedef.exists && hedef.isHittable) && j < 6 { surukle(app, 0.5, 0.75, 0.5, 0.4); j += 1 }
        guard hedef.exists, hedef.isHittable else { print("=== FEDA266 \(dil) \(ad): ölçülemedi (satır yok \(satir)) ==="); kaydet("\(ad)-hub"); return }
        hedef.tap()
        Thread.sleep(forTimeInterval: 3)
        for n in 0..<7 {
            kaydet("\(ad)-\(n)")
            olc(app, "\(ad)-\(n)")
            surukle(app, 0.5, 0.8, 0.5, 0.3)
            Thread.sleep(forTimeInterval: 1.2)
        }
        app.terminate()
    }

    func testFeda266Kare() {
        for d in ["tr", "en"] {
            dil = d
            rehber(["Quantum Reforge"], "forge-rehberi")
            rehber(["Tier Sistemi", "Tier System"], "tier-rehberi")
        }
    }
}
