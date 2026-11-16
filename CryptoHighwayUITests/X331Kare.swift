//
//  X331Kare.swift
//  CryptoHighwayUITests
//
//  X331 (TF 2017 doğrulama 79c36e7e · Ajan T3) — çekmeceden BAŞKA bir dünyanın dünya içi çipi açılınca sayfa
//  verisini gerçekten istiyor mu. Kusurun yolu (s8): taze açılış → Train (pil DŌJŌ) → Keyboard → Signal → Pro → Fun
//  → çekmece › DERSLER: liste istenmiyor, kart BAĞLANIYOR → ÇEVRİMDIŞI. Yalnız yerel dev API, oyuncunun yolundan;
//  her adım bir kare + «=== X331 …» satırı. Kartın hâli erişilebilirlik ağacından okunur: BAĞLANIYOR / ÇEVRİMDIŞI
//  satırı var mı, kaç ders kartı (START) var.
//    · testDerslerZiyaret  — s8 yolu → DERSLER (kusurun yolu).
//    · testDerslerTaze     — taze açılış, Train hiç açılmamış: Fun'dan ve DŌJŌ'dan → DERSLER.
//    · testRolZiyaret      — aynı kalıp: ziyaret edilmiş dünyaya çekmeceden dünya içi çip (PATİKALAR · ETKİNLİKLER ·
//                            UYARILAR · KONSEY).
//  `TEST_RUNNER_SK_DIL` en|tr · `TEST_RUNNER_SK_KARE_DIZIN`. Perf YOK.
//

import XCTest

final class X331Kare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var dil: String { tr ? "tr" : "en" }

    private func iz(_ s: String) { print("=== X331 \(dil) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "xcui-\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        iz("kare \(ad)")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("xcui-\(dil)-\(ad).png"))
    }

    private func baslat(_ ek: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", dil, "-sk_pil", "train:dojo"] + ek
        app.launch()
        sleep(6)
        return app
    }

    private var baglaniyor: String { tr ? "BAĞLANIYOR…" : "CONNECTING…" }
    private var cevrimdisi: String { tr ? "ÇEVRİMDIŞI · BAĞLI DEĞİL" : "OFFLINE · NOT CONNECTED" }

    /// Kartın hâli: durum satırları + START sayısı (ders kartı) + görünen metinlerin ilk 18'i.
    private func durumOlc(_ app: XCUIApplication, _ ad: String) {
        let bag = app.staticTexts[baglaniyor].exists
        let off = app.staticTexts[cevrimdisi].exists
        let start = app.buttons.matching(NSPredicate(format: "label BEGINSWITH[c] %@", tr ? "BAŞLA" : "START")).count
        let metin = app.staticTexts.allElementsBoundByIndex.prefix(40).map(\.label).filter { !$0.isEmpty }.prefix(18)
        iz("\(ad) bağlanıyor=\(bag) çevrimdışı=\(off) start=\(start) · metin \(Array(metin))")
    }

    /// Alt kapsülün dünya tuşu (ad: Fun · Train · Keyboard · Signal · Pro).
    private func dunyaTusu(_ app: XCUIApplication, _ ad: String) {
        let h = app.windows.firstMatch.frame.height
        let tus = app.buttons.matching(NSPredicate(format: "label == %@", ad)).allElementsBoundByIndex.first(where: { $0.frame.minY > h - 160 })
            ?? app.staticTexts.matching(NSPredicate(format: "label == %@", ad)).allElementsBoundByIndex.first(where: { $0.frame.minY > h - 160 })
        guard let tus else { iz("dünya tuşu «\(ad)» ölçülemedi (yok)"); return }
        tus.tap(); sleep(2)
        iz("dünya «\(ad)»")
    }

    /// Menü → satır (çekmece kaydırılarak bulunur) → 2 sn ve 9 sn (bağlanma sınırı 8 sn) ölç + kare.
    private func cekmeceSatiri(_ app: XCUIApplication, _ ad: String, _ kare: String) {
        let menu = app.buttons[tr ? "Menü" : "Menu"].firstMatch
        guard menu.exists else { iz("menü düğmesi ölçülemedi (yok)"); return }
        menu.tap(); sleep(2)
        let genislik = app.windows.firstMatch.frame.width
        func bul() -> XCUIElement? {
            app.buttons.matching(NSPredicate(format: "label == %@ OR label BEGINSWITH %@", ad, ad + ",")).allElementsBoundByIndex
                .first(where: { $0.exists && $0.isHittable && $0.frame.minY > 150 && $0.frame.maxX < genislik * 0.85 })
        }
        var satir = bul()
        var n = 0
        while satir == nil && n < 8 {
            let w = app.windows.firstMatch
            w.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.75))
                .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.40)))
            usleep(700_000); n += 1
            satir = bul()
        }
        guard let satir else {
            let adlar = app.buttons.allElementsBoundByIndex.prefix(120).map(\.label).filter { !$0.isEmpty }
            iz("satır «\(ad)» ölçülemedi (yok / dokunulamaz) · düğmeler \(adlar)")
            kaydet(kare + "-yok")
            return
        }
        iz("satır «\(ad)» çerçeve \(satir.frame) · \(n) kaydırma")
        satir.tap()
        sleep(2)
        durumOlc(app, kare + "-2sn")
        sleep(7)
        durumOlc(app, kare + "-9sn")
        kaydet(kare)
    }

    /// Kusurun yolu (s8): Train (DŌJŌ) → Keyboard → Signal → Pro → Fun → çekmece › DERSLER.
    func testDerslerZiyaret() {
        let app = baslat(["-sk_dunya", "terminal"])
        for d in ["Train", "Keyboard", "Signal", "Pro", "Fun"] { dunyaTusu(app, d) }
        cekmeceSatiri(app, tr ? "DERSLER" : "LESSONS", "dersler-ziyaret")
        app.terminate()
    }

    /// Taze açılış, Train kökü hiç açılmamış: Fun'dan ve Train DŌJŌ'dan → çekmece › DERSLER.
    func testDerslerTaze() {
        var app = baslat(["-sk_dunya", "terminal"])
        cekmeceSatiri(app, tr ? "DERSLER" : "LESSONS", "dersler-taze-fun")
        app.terminate()
        app = baslat(["-sk_dunya", "train"])
        cekmeceSatiri(app, tr ? "DERSLER" : "LESSONS", "dersler-taze-dojo")
        app.terminate()
    }

    /// Aynı rol: ziyaret edilmiş dünyaya çekmeceden dünya içi çip.
    func testRolZiyaret() {
        let vakalar: [([String], String, String, String)] = [
            (["Train", "Fun"], "PATİKALAR", "PATHS", "patikalar"),
            (["Train"], "ETKİNLİKLER", "EVENTS", "etkinlikler"),
            (["Signal", "Fun"], "UYARILAR", "ALERTS", "uyarilar"),
            (["Keyboard", "Fun"], "KONSEY", "COUNCIL", "konsey"),
        ]
        for (dunyalar, trAd, enAd, kare) in vakalar {
            let app = baslat(["-sk_dunya", "terminal"])
            for d in dunyalar { dunyaTusu(app, d) }
            cekmeceSatiri(app, tr ? trAd : enAd, "rol-\(kare)")
            app.terminate()
        }
    }
}
