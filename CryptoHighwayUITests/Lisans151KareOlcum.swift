//
//  Lisans151KareOlcum.swift
//  CryptoHighwayUITests
//
//  X151 KARESİ — açık kaynak lisansları, EN + TR: (1) SK çekmecesi açık (`-sk_cekmece`),
//  LOOK · SETTINGS bölümünde TERMS'ten sonra LICENSES; (2) sayfa (`-sk_yol openSourceLicenses`):
//  başlık + tek giriş cümlesi + paketteki `lisanslar.html`; (3) sayfada ilk bileşen açılmış.
//  Kare `SK_KARE_DIZIN` dizinine `<dil>-<ad>.png`; ölçümler `=== LISANS151 …` satırlarında.
//  Hiçbir şey yazmaz; sahte veri yok, görünmeyen "ölçülemedi".
//

import XCTest

final class Lisans151KareOlcum: XCTestCase {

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

    private func ac(_ dil: String, _ ek: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-kabukProbe", "-sk_kabuk", "sk", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil] + ek
        app.launch()
        Thread.sleep(forTimeInterval: 12)
        return app
    }

    private func olc(_ dil: String, baslik: String, giris: String, satirAdi: String, komsu: String) {
        // (1) çekmece
        var app = ac(dil, ["-sk_cekmece"])
        let satir = app.staticTexts[satirAdi].firstMatch
        // Çekmecenin kendi kaydırma görünümü (arkadaki kabuk değil): satırı taşıyan scrollView.
        let liste = app.scrollViews.containing(.staticText, identifier: satirAdi).firstMatch
        var kaydirma = 0
        while !(satir.exists && satir.isHittable && satir.frame.maxY < app.frame.maxY * 0.85) && kaydirma < 12 {
            (liste.exists ? liste : app).swipeUp(velocity: .fast)
            Thread.sleep(forTimeInterval: 0.8)
            kaydirma += 1
        }
        let terms = app.staticTexts[komsu].firstMatch
        print("=== LISANS151 \(dil) çekmece \(satirAdi) \(satir.exists ? "\(satir.frame)" : "ölçülemedi (öğe yok)") · \(komsu) \(terms.exists ? "\(terms.frame)" : "yok") · kaydırma \(kaydirma) ===")
        kaydet("cekmece", dil)
        if satir.exists && satir.isHittable {
            satir.tap()
            Thread.sleep(forTimeInterval: 3)
            let b = app.staticTexts[baslik].firstMatch
            print("=== LISANS151 \(dil) çekmeceden dokunuş → başlık \(b.exists ? "var" : "YOK") ===")
            kaydet("cekmeceden", dil)
        }
        app.terminate()

        // (2) sayfa
        app = ac(dil, ["-sk_yol", "openSourceLicenses"])
        Thread.sleep(forTimeInterval: 2)
        let b = app.staticTexts[baslik].firstMatch
        let g = app.staticTexts[giris].firstMatch
        let web = app.webViews.firstMatch
        print("=== LISANS151 \(dil) sayfa başlık \(b.exists ? "\(b.frame)" : "YOK") · giriş \(g.exists ? "\(g.frame)" : "YOK") · webView \(web.exists ? "\(web.frame)" : "YOK") ===")
        let ilk = web.staticTexts["app-check"].firstMatch
        print("=== LISANS151 \(dil) sayfa ilk bileşen «\(ilk.exists ? ilk.label : "ölçülemedi")» ===")
        kaydet("sayfa", dil)

        // Kaydırıcı WebView'un kendisi (SwiftUI ScrollView yok): liste yukarı kayar, başlık yerinde kalır.
        if web.exists {
            web.swipeUp(velocity: .fast)
            web.swipeUp(velocity: .fast)
            Thread.sleep(forTimeInterval: 1.0)
            print("=== LISANS151 \(dil) kaydırma sonrası başlık \(b.exists ? "\(b.frame)" : "YOK") ===")
            kaydet("kaydir", dil)
        }

        // (3) bir bileşen açılır (details) — lisans metni İngilizce
        if ilk.exists && ilk.isHittable {
            ilk.tap()
            Thread.sleep(forTimeInterval: 1.5)
            let metin = web.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Apache")).firstMatch
            print("=== LISANS151 \(dil) açılan bileşen metni \(metin.exists ? "var" : "ölçülemedi") ===")
            kaydet("acik", dil)
        }
        app.terminate()
    }

    func testLisansEN() {
        olc("en", baslik: "Open Source Licenses",
            giris: "This app includes open-source software. Each component's license and copyright notice are listed below.",
            satirAdi: "LICENSES", komsu: "TERMS")
    }

    func testLisansTR() {
        olc("tr", baslik: "Açık Kaynak Lisansları",
            giris: "Bu uygulama açık kaynak yazılım içerir. Her bileşenin lisansı ve telif hakkı bildirimi aşağıda yer alır.",
            satirAdi: "LİSANSLAR", komsu: "ŞARTLAR")
    }
}
