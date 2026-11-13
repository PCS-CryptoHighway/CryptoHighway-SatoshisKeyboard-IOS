//
//  Lisans197KareOlcum.swift
//  CryptoHighwayUITests
//
//  X197 KARESİ (Onay 279) — açık kaynak lisansları sayfasında köken etiketi uygulamanın dilinde, EN + TR:
//  sayfa (`-sk_yol openSourceLicenses`) açılır; `<summary>` erişilebilirlik öğesi bileşen adı + sürüm/lisans +
//  köken etiketini tek satır okur («Inter OFL-1.1 GÖMÜLÜ»). Gömülü iki bileşen (Inter · Lightweight Charts) ve
//  bir SPM bileşeni (Kingfisher) için etiket metni ve öğe yüksekliği (tek satır mı, alta mı indi) yazılır; TR'de
//  noktasız «GOMULU»/«BILDIRIM» ve İngilizce «BUNDLED» aranır. Kare `SK_KARE_DIZIN`e `<dil>-<ad>.png`;
//  ölçümler `=== LISANS197 …` satırlarında. Hiçbir şey yazmaz; öğe bulunamazsa «ölçülemedi».
//

import XCTest

final class Lisans197KareOlcum: XCTestCase {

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

    private func ac(_ dil: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-kabukProbe", "-sk_kabuk", "sk", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-sk_yol", "openSourceLicenses"]
        app.launch()
        Thread.sleep(forTimeInterval: 12)
        for ad in ["TRY IT", "DENE"] where app.buttons[ad].exists {
            app.buttons[ad].tap()
            Thread.sleep(forTimeInterval: 2)
        }
        return app
    }

    private func olc(_ dil: String) {
        let app = ac(dil)
        let web = app.webViews.firstMatch
        print("=== LISANS197 \(dil) webView \(web.exists ? "\(web.frame)" : "ölçülemedi (yok)") ===")
        kaydet("sayfa", dil)
        var tumu: [String] = []
        for ad in ["Inter", "Lightweight Charts", "Kingfisher"] {
            let oge = web.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", ad + " ")).firstMatch
            if oge.exists {
                tumu.append(oge.label)
                print("=== LISANS197 \(dil) \(ad) «\(oge.label)» · çerçeve \(oge.frame) · webView içinde \(web.frame.contains(oge.frame) ? "evet" : "HAYIR (taşıyor/görünmüyor)") ===")
            } else {
                print("=== LISANS197 \(dil) \(ad) ölçülemedi (öğe ağacında yok) ===")
            }
        }
        let birlesik = tumu.joined(separator: " | ")
        let yasak = dil == "tr" ? ["GOMULU", "BILDIRIM", "BUNDLED", "bundled"] : ["GÖMÜLÜ"]
        let bulunan = yasak.filter { birlesik.contains($0) }
        print("=== LISANS197 \(dil) okunan \(tumu.count)/3 · yasak söz \(tumu.isEmpty ? "ölçülemedi" : (bulunan.isEmpty ? "0" : bulunan.joined(separator: ","))) ===")
        app.terminate()
    }

    func testLisans197EN() { olc("en") }

    func testLisans197TR() { olc("tr") }
}
