//
//  Ad296KareOlcum.swift
//  CryptoHighwayUITests
//
//  AD 296 KARESİ — KARAR 105 L3 (eşya adı Server kataloğundan), EN + TR,
//  oyuncunun gördüğü yoldan:
//   · Activity (`-uiProbe activity`): LFA rozet kartı set çipleri — sunucu
//     adı ("Omegatsu Master"), sabit bitişik ad ("OmegatsuMaster",
//     "AtackMaster") yok. Kart yalnız kuşanılı eşya varsa çizilir.
//   · Mağaza (`-uiProbe store` / `packs`): Starter kartı + dinamik raf; ekranda
//     koddan üretilmiş ad ("Itm 001", "Refinement Boost Scroll") yok.
//   · Terminal Caravan (`-uiProbe caravan`): Genesis kurucu satırı (teklif
//     sunucuda açıksa çizilir).
//  Sahte veri YOK; görünmeyen "ölçülemedi" diye günlüğe yazılır.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`)
//  dizinine `<dil>-<ad>.png`; ölçümler `=== AD296 …` satırlarında günlükte.
//

import XCTest

final class Ad296KareOlcum: XCTestCase {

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

    private func etiketler(_ app: XCUIApplication, _ yuklem: String) -> [String] {
        app.descendants(matching: .any).matching(NSPredicate(format: yuklem))
            .allElementsBoundByIndex.prefix(20).map(\.label)
    }

    /// Ekrandaki eşya adı ölçümü: sunucu adı ↔ koddan/sabitten üretilmiş ad.
    private func olc(_ ad: String, _ dil: String, _ app: XCUIApplication) {
        let master = etiketler(app, "label CONTAINS 'Master'")
        let uretilmis = etiketler(app, "label CONTAINS 'Itm ' OR label CONTAINS 'OmegatsuMaster' OR label CONTAINS 'AtackMaster' OR label CONTAINS 'APSMaster' OR label CONTAINS 'UltimateMaster' OR label CONTAINS '3x Boost + 3x Copy'")
        let scroll = etiketler(app, "label CONTAINS 'Scroll' OR label CONTAINS 'SCROLL'")
        print("=== AD296 \(dil) \(ad): Master \(master.isEmpty ? "ölçülemedi (öğe yok)" : "\(master)") · Scroll \(scroll.isEmpty ? "yok" : "\(scroll)") · üretilmiş/sabit ad \(uretilmis.isEmpty ? "yok" : "VAR \(uretilmis)") ===")
    }

    private func activity(_ dil: String) {
        let app = baslat(dil, ["-uiProbe", "activity"])
        Thread.sleep(forTimeInterval: 10)
        kaydet("activity-1", dil)
        olc("activity-1", dil, app)
        // Sade Activity: LFA rozet kartı `MORE ›` / `DAHASI ›` arkasında.
        let daha = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == 'MORE' OR label == 'DAHASI'")).firstMatch
        print("=== AD296 \(dil) activity-more: \(daha.exists ? "var, açıldı" : "ölçülemedi (öğe yok)") ===")
        if daha.exists { daha.tap(); Thread.sleep(forTimeInterval: 3) }
        let rozet = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == 'SET BONUS' OR label == 'SET BONUSU' OR label CONTAINS 'Badge'")).firstMatch
        print("=== AD296 \(dil) activity-rozet: \(rozet.exists ? "«\(rozet.label)»" : "ölçülemedi (öğe yok)") ===")
        for i in 2...6 {
            app.swipeUp()
            Thread.sleep(forTimeInterval: 2)
            kaydet("activity-\(i)", dil)
            olc("activity-\(i)", dil, app)
        }
        app.terminate()
    }

    private func magaza(_ dil: String, _ yol: String) {
        let app = baslat(dil, ["-uiProbe", yol])
        Thread.sleep(forTimeInterval: 10)
        kaydet("\(yol)-1", dil)
        olc("\(yol)-1", dil, app)
        for i in 2...3 {
            app.swipeUp()
            Thread.sleep(forTimeInterval: 2)
            kaydet("\(yol)-\(i)", dil)
            olc("\(yol)-\(i)", dil, app)
        }
        app.terminate()
    }

    func testAd296Kare() {
        for dil in ["en", "tr"] {
            activity(dil)
            magaza(dil, "packs")
            magaza(dil, "caravan")
        }
    }
}
