//
//  Trial175KareOlcum.swift
//  CryptoHighwayUITests
//
//  DENEME ⓘ KARESİ (iOS Blok 175 · web 173 aynası) — Forge "Eşya Seç"
//  sayfasındaki SK seçicisi, oyuncunun dokunduğu yoldan, EN + TR:
//   · KEYBOARDS / KLAVYELER başlığı; liste deneme klavyesi tutuyorsa sağda
//     TRIAL ⓘ / DENEME ⓘ (`forge.trial`), tutmuyorsa yok
//   · ⓘ varsa dokunulur → sayfa başlığı «Reforge trial and trial keyboard» /
//     «Reforge denemesi ve deneme klavyesi»
//  Sahte veri YOK: hesap ne taşıyorsa o görünür; görünmeyen "ölçülemedi"
//  diye günlüğe yazılır. Hiçbir şey yazmaz.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` dizinine `<dil>-<ad>.png`; ölçümler
//  `=== TRIAL175 …` satırlarında günlükte. Önkoşul: oturumlu sim klonu
//  (SK-m1c emsali), yerel API.
//

import XCTest

final class Trial175KareOlcum: XCTestCase {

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

    private func oge(_ app: XCUIApplication, _ etiket: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", etiket)).firstMatch
    }

    private func olc(_ ad: String, _ dil: String, _ deger: String) {
        print("=== TRIAL175 \(dil) \(ad): \(deger) ===")
    }

    private func secici(_ dil: String) {
        let tr = dil == "tr"
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-uiProbe", "forge"]
        app.launch()
        Thread.sleep(forTimeInterval: 16)
        let sec = oge(app, tr ? "Eşya Seç" : "Choose Item")
        guard sec.waitForExistence(timeout: 10) else {
            olc("esya-sec", dil, "ölçülemedi (düğme yok)"); kaydet("forge", dil); app.terminate(); return
        }
        sec.tap()
        Thread.sleep(forTimeInterval: 4)
        let baslik = oge(app, tr ? "KLAVYELER" : "KEYBOARDS")
        olc("klavyeler-basligi", dil, baslik.exists ? "«\(baslik.label)»" : "ölçülemedi (SK seçici çizilmedi — hesapta SK eşyası yok ya da servis hazır değil)")
        let rozet = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@", tr ? "DENEME" : "TRIAL"))
        olc("deneme-sozu-sayisi", dil, "\(rozet.count)")
        // ⓘ düğmeleri aynı etiketi taşır ("What is this?"); hint sorgulanamaz →
        // sayı: deneme klavyesi yokken seçicide 1 (forge.master), varken 2.
        let bilgiler = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@", tr ? "Bu ne?" : "What is this?"))
        olc("bilgi-dugmesi-sayisi", dil, "\(bilgiler.count)")
        let bilgi = bilgiler.element(boundBy: max(0, bilgiler.count - 1))
        olc("forge-trial-bilgi", dil, rozet.count > 0 && bilgiler.count >= 2 ? "VAR" : "yok")
        kaydet("secici", dil)
        if rozet.count > 0 && bilgi.exists && bilgi.isHittable {
            bilgi.tap()
            Thread.sleep(forTimeInterval: 2)
            let sayfa = oge(app, tr ? "Reforge denemesi ve deneme klavyesi" : "Reforge trial and trial keyboard")
            olc("forge-trial-sayfasi", dil, sayfa.exists ? "«\(sayfa.label)»" : "ölçülemedi (başlık görünmedi)")
            kaydet("forge-trial-sayfasi", dil)
        }
        app.terminate()
    }

    func testSeciciEN() { secici("en") }
    func testSeciciTR() { secici("tr") }
}
