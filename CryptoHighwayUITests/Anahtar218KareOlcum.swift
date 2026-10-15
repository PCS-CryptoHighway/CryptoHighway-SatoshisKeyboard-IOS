//
//  Anahtar218KareOlcum.swift
//  CryptoHighwayUITests
//
//  ANAHTAR 218 KARESİ — iOS Blok 218, oyuncunun gördüğü yoldan, EN + TR:
//   · Arkadaşlar (`-uiProbe friends`): ilk arkadaş satırının silme düğmesi →
//     onay sayfası gövdesi `friends.remove.body` — EN "You'll no longer see
//     this player in your friends list." (düz kesme) / TR "Artık bu oyuncuyu
//     arkadaş listende görmeyeceksin." (SOR-S S37).
//  Hesapta arkadaş yoksa sayfa açılmaz → "ölçülemedi" diye günlüğe yazılır.
//  Sahte veri YOK; silme ONAYLANMAZ (sayfa açılır, kare alınır, uygulama kapanır).
//
//  Kare `SK_KARE_DIZIN` dizinine `<dil>-<ad>.png`; ölçümler `=== ANAHTAR218 …` satırlarında.
//

import XCTest

final class Anahtar218KareOlcum: XCTestCase {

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

    private func arkadas(_ dil: String) {
        let app = baslat(dil, ["-uiProbe", "friends"])
        // Yük altında (load > 200) sayfa geçişi 10 sn'de bitmiyordu; ilk kare karanlık geçişte alındı.
        _ = oge(app, "label CONTAINS[c] 'FRIENDS' OR label CONTAINS[c] 'ARKADAŞ'").waitForExistence(timeout: 40)
        Thread.sleep(forTimeInterval: 4)
        kaydet("friends-liste", dil)
        let sil = app.buttons.matching(NSPredicate(format: "label ==[c] 'XThin' OR identifier ==[c] 'XThin'")).firstMatch
        guard sil.exists else {
            print("=== ANAHTAR218 \(dil) friends-silme: ölçülemedi (hesapta arkadaş satırı yok) ===")
            app.terminate()
            return
        }
        sil.tap()
        Thread.sleep(forTimeInterval: 2)
        kaydet("friends-silme", dil)
        let yeni = oge(app, dil == "tr" ? "label CONTAINS 'arkadaş listende görmeyeceksin'"
                                        : "label CONTAINS \"You'll no longer see this player\"")
        let eski = oge(app, "label CONTAINS 'listenizde' OR label CONTAINS 'You’ll no longer'")
        print("=== ANAHTAR218 \(dil) friends-silme: yeni \(yeni.exists ? "«\(yeni.label)»" : "ölçülemedi (öğe yok)") · eski \(eski.exists ? "VAR «\(eski.label)»" : "yok") ===")
        app.terminate()
    }

    func testEN() { arkadas("en") }
    func testTR() { arkadas("tr") }
}
