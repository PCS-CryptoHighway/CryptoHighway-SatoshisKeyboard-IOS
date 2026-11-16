//
//  Onay288SozKare.swift
//  CryptoHighwayUITests
//
//  ONAY 287 + 288 SÖZ DİLİMİ — «sonra» kareleri, TR + EN, oyuncunun gördüğü
//  yoldan (`-uiProbe <ekran>`). Sahte veri YOK: bir yüzey bu hesapta
//  çizilmiyorsa günlüğe «ölçülemedi» yazılır.
//
//  Kare `SK_KARE_DIZIN` (runner ortamında `TEST_RUNNER_SK_KARE_DIZIN`)
//  dizinine `<dil>-<ad>.png`; ölçümler `=== O288 …` satırlarında günlükte.
//

import XCTest

final class Onay288SozKare: XCTestCase {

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

    /// Ekranda aranan sözlerin hangisi göründü — görünmeyen «ölçülemedi».
    private func olc(_ app: XCUIApplication, _ dil: String, _ ad: String, _ sozler: [String]) {
        for s in sozler {
            let e = app.descendants(matching: .any)
                .matching(NSPredicate(format: "label CONTAINS[c] %@", s)).firstMatch
            print("=== O288 \(dil) \(ad): «\(s)» \(e.exists ? "GÖRÜNDÜ «\(e.label)»" : "ölçülemedi (öğe yok)") ===")
        }
    }

    private func ekran(_ dil: String, _ probe: String, _ sozler: [String], kaydir: Int = 2, bekle: Double = 9,
                       dokun: String? = nil) {
        let app = baslat(dil, ["-uiProbe", probe])
        Thread.sleep(forTimeInterval: bekle)
        if let d = dokun {
            let e = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] %@", d)).firstMatch
            print("=== O288 \(dil) \(probe) dokun «\(d)»: \(e.exists ? "var" : "ölçülemedi (öğe yok)") ===")
            if e.exists { e.tap(); Thread.sleep(forTimeInterval: 3) }
        }
        kaydet("\(probe)-1", dil)
        olc(app, dil, "\(probe)-1", sozler)
        if kaydir > 0 {
            for i in 2...(kaydir + 1) {
                app.swipeUp()
                Thread.sleep(forTimeInterval: 2)
                kaydet("\(probe)-\(i)", dil)
                olc(app, dil, "\(probe)-\(i)", sozler)
            }
        }
        app.terminate()
    }

    func testOnay288SozKare() {
        // Hesap kilidi ≤ 6 dk: dil başına ayrı koşu (`TEST_RUNNER_SK_KARE_DIL=tr|en`); yoksa ikisi.
        let diller = ProcessInfo.processInfo.environment["SK_KARE_DIL"].map { [$0] } ?? ["tr", "en"]
        for dil in diller {
            // 288 G22 · Oyunlar kartı (kapalı hâl «DÖVÜLÜYOR»; açık hâl yalnız modül açık hesapta)
            ekran(dil, "gameshub", ["BTC FALL", "MERGEFALL"], kaydir: 2)
            // 288 G17 yan · ÜÇ ORDER
            ekran(dil, "orderhub", ["ÜÇ ORDER", "THE THREE ORDERS", "TARİKAT"], kaydir: 3)
            // 287 G15 · envanter süzgeci + künye
            ekran(dil, "inventory", ["Tümü", "All", "REFORGE EDİLMEMİŞ", "NOT REFORGED", "REFORGE EDİLDİ", "REFORGED"], kaydir: 2)
            // 287 G11 · yuva satırı + yük kartı başlığı
            ekran(dil, "equip", ["Yuva", "Slot", "OYNA NE YÜKLÜYOR", "WHAT PLAY LOADS"], kaydir: 3)
            ekran(dil, "cryptoequip", ["Yuva", "Slot"], kaydir: 1)
            // 287 G13 · Classic mağaza başlığı + paket başlığı
            ekran(dil, "store", ["Mağaza", "Store"], kaydir: 1)
            ekran(dil, "packs", ["MAĞAZA PAKETLERİ", "STORE BUNDLES"], kaydir: 2)
            // 287 G4 · Streak Geçmişi (True Mind)
            ekran(dil, "activity", ["STREAK GEÇMİŞİ", "STREAK HISTORY"], kaydir: 4)
            // 288 G12 / G17 · 287 G29 · çekmece satırları
            ekran(dil, "sidemenu", ["CARAVAN", "KAZANIM DOLABI", "LOCKER", "SİCİL", "PROOF SHELF"], kaydir: 3)
        }
    }
}
