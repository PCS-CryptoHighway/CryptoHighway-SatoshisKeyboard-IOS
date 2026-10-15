//
//  Kesme253KareOlcum.swift
//  CryptoHighwayUITests
//
//  KESME 253 KARESİ — Server 216 düz kesme aynası (KARAR 91), oyuncunun
//  gördüğü yoldan, EN + TR:
//   · Day Ledger (`-uiProbe dayledger`): saat satırları «UTC'de döner» /
//     «season's end date» düz ' (eski ’)
//   · Sefer (`-uiProbe sefer`): boş durum «LFA'da düşen» düz ' (parça varsa
//     boş durum çizilmez → ölçülemedi)
//  Kaldıraç uyarısı (LeverageWarningSheet) uygulamada rota taşımıyor
//  (yalnız #Preview) → kare alınamaz; L1/L2 nöbetle ölçülür.
//  Sahte veri YOK. Görünmeyen "ölçülemedi" diye günlüğe yazılır.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`)
//  dizinine `<dil>-<ad>.png`; ölçümler `=== KESME253 …` satırlarında günlükte.
//

import XCTest

final class Kesme253KareOlcum: XCTestCase {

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

    private func baslat(_ dil: String, _ ek: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil] + ek
        app.launch()
        return app
    }

    private func oge(_ app: XCUIApplication, _ yuklem: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: yuklem)).firstMatch
    }

    /// Ekranda düz ' ve kıvrık ’ taşıyan etiketleri sayar (yalnız harf'harf).
    private func kesmeSay(_ app: XCUIApplication, _ ad: String, _ dil: String) {
        let duz = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label MATCHES %@", ".*\\\\w'\\\\w.*")).count
        let kivrik = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label MATCHES %@", ".*\\\\w\u{2019}\\\\w.*")).count
        print("=== KESME253 \(dil) \(ad): düz ' \(duz) · kıvrık ’ \(kivrik) ===")
    }

    private func olc(_ ad: String, _ dil: String, _ yeni: XCUIElement, _ eski: XCUIElement) {
        let y = yeni.exists ? "«\(yeni.label)»" : "ölçülemedi (öğe yok)"
        print("=== KESME253 \(dil) \(ad): yeni \(y) · eski \(eski.exists ? "VAR «\(eski.label)»" : "yok") ===")
    }

    private func dayLedger(_ dil: String) {
        let app = baslat(dil, ["-uiProbe", "dayledger"])
        Thread.sleep(forTimeInterval: 10)
        kaydet("dayledger", dil)
        if dil == "tr" {
            olc("dayledger-saat", dil, oge(app, "label CONTAINS \"UTC'de döner\""),
                oge(app, "label CONTAINS \"UTC\u{2019}de döner\""))
        } else {
            olc("dayledger-sezon", dil, oge(app, "label CONTAINS \"season's end date\""),
                oge(app, "label CONTAINS \"season\u{2019}s end date\""))
        }
        kesmeSay(app, "dayledger", dil)
        app.swipeUp()
        Thread.sleep(forTimeInterval: 2)
        kaydet("dayledger-alt", dil)
        kesmeSay(app, "dayledger-alt", dil)
        app.terminate()
    }

    private func sefer(_ dil: String) {
        let app = baslat(dil, ["-uiProbe", "sefer"])
        Thread.sleep(forTimeInterval: 10)
        kaydet("sefer", dil)
        if dil == "tr" {
            olc("sefer-bos", dil, oge(app, "label CONTAINS \"LFA'da düşen\""),
                oge(app, "label CONTAINS \"LFA\u{2019}da düşen\""))
        }
        kesmeSay(app, "sefer", dil)
        app.terminate()
    }

    func testKesme253Kareleri() {
        for dil in ["en", "tr"] {
            dayLedger(dil)
            sefer(dil)
        }
    }
}
