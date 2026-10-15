//
//  Grafik258KareOlcum.swift
//  CryptoHighwayUITests
//
//  GRAFİK 258 KARESİ — KARAR 97 (DENETIM-GRAFIK-CEVRIMDISI §D), oyuncunun
//  gördüğü yoldan, EN + TR:
//   · SK Fun › Terminal: besleme OFFLINE iken grafik katmanı "son görülen
//     <fiyat> · <yaş> önce" der; başlıkta iz kodu FK6JTC1W tek başına kalmaz.
//   · SK Fun › ARCADE: Tur Masası kıvılcım izi canlı değilken "OFFLINE" işareti.
//  Sahne GERÇEK: yerel API'nin `/market/chart` verisi ve WS hâli neyse o.
//  Sahte veri YOK. Görünmeyen "ölçülemedi" diye günlüğe yazılır.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`)
//  dizinine `<dil>-<ad>.png`; ölçümler `=== GRAFIK258 …` satırlarında günlükte.
//

import XCTest

final class Grafik258KareOlcum: XCTestCase {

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

    private func baslat(_ dil: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil]
        app.launch()
        return app
    }

    private func oge(_ app: XCUIApplication, _ yuklem: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: yuklem)).firstMatch
    }

    private func olc(_ ad: String, _ dil: String, _ e: XCUIElement) {
        print("=== GRAFIK258 \(dil) \(ad): \(e.exists ? "«\(e.label)»" : "ölçülemedi (öğe yok)") ===")
    }

    private func kos(_ dil: String) {
        let app = baslat(dil)
        // Bağlanma penceresi en çok 8 sn; grafik isteği geri çekilmeyle yeniden dener
        // (yük altında ilk istekler zaman aşımına düşer — 25 sn'lik ilk koşu TR'de
        // mumsuz kaldı, 70 sn'de doldu; ölçüldü 10-15).
        Thread.sleep(forTimeInterval: 70)
        kaydet("terminal", dil)
        olc("rozet", dil, oge(app, dil == "tr" ? "label == 'ÇEVRİMDIŞI'" : "label == 'OFFLINE'"))
        olc("katman-son-gorulen", dil, oge(app, dil == "tr" ? "label BEGINSWITH 'ÇEVRİMDIŞI · son görülen'"
                                                             : "label BEGINSWITH 'OFFLINE · last seen'"))
        olc("baslik-son-gorulen", dil, oge(app, dil == "tr" ? "label BEGINSWITH 'son görülen'"
                                                             : "label BEGINSWITH 'last seen'"))
        olc("katman-eski-soz", dil, oge(app, dil == "tr" ? "label == 'ÇEVRİMDIŞI · canlı fiyat yok'"
                                                          : "label == 'OFFLINE · no live price'"))
        olc("iz-kodu", dil, oge(app, "label CONTAINS 'FK6JTC1W'"))
        let arcade = oge(app, "label == 'ARCADE'")
        print("=== GRAFIK258 \(dil) arcade-sekmesi: \(arcade.exists ? "var" : "ölçülemedi (öğe yok)") ===")
        if arcade.exists {
            arcade.tap()
            Thread.sleep(forTimeInterval: 10)
            kaydet("arcade", dil)
            olc("arcade-isaret", dil, oge(app, dil == "tr" ? "label == 'ÇEVRİMDIŞI'" : "label == 'OFFLINE'"))
        }
        app.terminate()
    }

    func testGrafik258EN() { kos("en") }
    func testGrafik258TR() { kos("tr") }
}
