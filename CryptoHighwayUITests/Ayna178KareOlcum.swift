//
//  Ayna178KareOlcum.swift
//  CryptoHighwayUITests
//
//  AYNA 178 KARESİ (iOS Blok 178 · Server 166) — dokunulan yüzeyler, oyuncunun
//  açtığı rotadan, EN + TR:
//   · Sefer (`-uiProbe sefer`): yuva adları "FIRST SLOT" / "BİRİNCİ YUVA"
//   · envanter (`-uiProbe inventory`): Classic klavye adı (sunucudan; TR "Klavye")
//   · market (`-uiProbe market`): pozisyon kartı klavye adı (`item.cins.keyboard`)
//   · terminal (`-uiProbe terminal`): ekran (ⓘ terminal.equip/battery metni aynada)
//  Sahte veri YOK: hesap ne taşıyorsa o görünür; görünmeyen "ölçülemedi".
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` dizinine `<dil>-<ad>.png`; ölçümler
//  `=== AYNA178 …` satırlarında günlükte. Hiçbir şey yazmaz.
//

import XCTest

final class Ayna178KareOlcum: XCTestCase {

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

    private func ac(_ rota: String, _ dil: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-uiProbe", rota]
        app.launch()
        Thread.sleep(forTimeInterval: 14)
        return app
    }

    /// Etiketinde `parca` geçen öğelerin etiketleri (ilk 6).
    private func olc(_ app: XCUIApplication, _ ad: String, _ dil: String, _ parcalar: [String]) {
        for p in parcalar {
            let q = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", p))
            let n = q.count
            let ornek = (0..<min(n, 6)).map { "«\(q.element(boundBy: $0).label)»" }.joined(separator: " ")
            print("=== AYNA178 \(dil) \(ad) '\(p)': \(n == 0 ? "ölçülemedi (öğe yok)" : "\(n) · \(ornek)") ===")
        }
    }

    private func rota(_ r: String, _ dil: String, _ parcalar: [String]) {
        let app = ac(r, dil)
        olc(app, r, dil, parcalar)
        kaydet(r, dil)
        if r == "sefer" {
            app.swipeUp()
            Thread.sleep(forTimeInterval: 2)
            olc(app, "sefer-alt", dil, parcalar)
            kaydet("sefer-alt", dil)
        }
        app.terminate()
    }

    func testSeferEN() { rota("sefer", "en", ["SLOT", "hour without it", "hours without it"]) }
    func testSeferTR() { rota("sefer", "tr", ["YUVA", "SLOT", "saat onsuz"]) }
    func testEnvanterEN() { rota("inventory", "en", ["Keyboard"]) }
    func testEnvanterTR() { rota("inventory", "tr", ["Klavye", "Keyboard"]) }
    func testMarketEN() { rota("market", "en", ["Keyboard"]) }
    func testMarketTR() { rota("market", "tr", ["Klavye", "Keyboard"]) }
    func testTerminalEN() { rota("terminal", "en", ["Quantum Reforge"]) }
    func testTerminalTR() { rota("terminal", "tr", ["Quantum Reforge"]) }
}
