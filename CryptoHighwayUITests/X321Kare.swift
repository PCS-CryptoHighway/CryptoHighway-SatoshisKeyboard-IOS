//
//  X321Kare.swift
//  CryptoHighwayUITests
//
//  X321 Ajan K (TF 2017 son doğrulama Y4 · Y6 · G19 kalanı) — XCUITest dokunuşu + kare. Yalnız yerel dev API,
//  oyuncunun yolundan; her adım bir kare + «=== X321 …» satırı (çerçeveler erişilebilirlik ağacından okunur).
//    · testRay      — Fun › EVENTS, Train › MASTERCLASS, Keyboard › INVENTORY → KEYBOARD, çekmece › EVENTS:
//                     mod anahtarının («Mode» kabı) ve seçili çipin çerçevesi pencereye göre (tam görünür mü).
//    · testCuzdan   — çekmece › SK WALLET ve SK INVENTORY: varış ekranının başlığı (CÜZDAN / ENVANTER) sayılır.
//    · testYapiskan — Pro › STREAK, Train › LFA EQUIPMENT (+ LFA LASER, TUTORIALS): dinlenme + kaydırma karesi.
//  `TEST_RUNNER_SK_DIL` en|tr · `TEST_RUNNER_SK_KARE_DIZIN`. Perf YOK.
//

import XCTest

final class X321Kare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var dil: String { tr ? "tr" : "en" }

    private func iz(_ s: String) { print("=== X321 \(dil) \(s) ===") }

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

    private func baslat(_ ek: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", dil] + ek
        app.launch()
        sleep(6)
        return app
    }

    // ── Y4 · ray ─────────────────────────────────────────────────────────────

    /// Mod anahtarı + seçili çip ölçümü: ikisi de pencerenin içinde mi (kenardan pay).
    private func rayOlc(_ app: XCUIApplication, _ ad: String) {
        let w = app.windows.firstMatch.frame
        let mod = app.otherElements.matching(NSPredicate(format: "label == %@", tr ? "Mod" : "Mode")).firstMatch
        let secili = app.buttons.matching(NSPredicate(format: "selected == true")).allElementsBoundByIndex.filter { $0.frame.minY < 200 }
        let m = mod.exists ? mod.frame : .null
        let modTam = mod.exists && m.minX >= 0 && m.maxX <= w.maxX
        iz("\(ad) pencere \(w.width) · mod \(m) tam=\(modTam)")
        for c in secili {
            let f = c.frame
            iz("\(ad) seçili «\(c.label)» \(f) · sol pay \(f.minX - (m.isNull ? 0 : m.maxX)) · sağ pay \(w.maxX - f.maxX) · tam=\(f.minX >= (m.isNull ? 0 : m.maxX) && f.maxX <= w.maxX)")
        }
        if secili.isEmpty { iz("\(ad) seçili çip yok (kök ya da çipsiz ray)") }
        kaydet("ray-\(ad)")
    }

    private func cipDokun(_ app: XCUIApplication, _ ad: String) -> Bool {
        guard let c = app.buttons.matching(NSPredicate(format: "label == %@", ad)).allElementsBoundByIndex.first(where: { $0.frame.minY < 200 }) else {
            iz("çip «\(ad)» ölçülemedi (yok)"); return false
        }
        let pw = app.windows.firstMatch.frame.width
        let gorunur = c.frame.minX >= 0 && c.frame.maxX <= pw
        iz("çip «\(ad)» önce \(c.frame) ekranda \(gorunur)")
        if gorunur { c.tap() } else {
            // Ray kabının dışında (sağda) kalan çip: kabı sola kaydırıp yeniden dene.
            let r = app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0))
                .withOffset(CGVector(dx: 0, dy: c.frame.midY))
            r.press(forDuration: 0.05, thenDragTo: r.withOffset(CGVector(dx: -200, dy: 0)))
            usleep(600_000)
            c.tap()
        }
        sleep(3)
        return true
    }

    func testRay() {
        var app = baslat(["-sk_dunya", "terminal"])
        if cipDokun(app, tr ? "ETKİNLİKLER" : "EVENTS") { rayOlc(app, "fun-events") }
        app.terminate()

        app = baslat(["-sk_dunya", "train"])
        if cipDokun(app, tr ? "USTALIK DERSİ" : "MASTERCLASS") { rayOlc(app, "train-masterclass") }
        app.terminate()
    }

    func testRayKeyboardCekmece() {
        var app = baslat(["-sk_dunya", "keyboard"])
        if cipDokun(app, tr ? "ENVANTER" : "INVENTORY") { rayOlc(app, "keyboard-inventory") }
        if cipDokun(app, "KEYBOARD") { rayOlc(app, "keyboard-kok") }
        app.terminate()

        // Çekmece yolu: Fun › EVENTS satırı (çekmece kapanınca ray çipi seçili gelir).
        app = baslat(["-sk_dunya", "pro"])
        let menu = app.buttons[tr ? "Menü" : "Menu"].firstMatch
        if menu.exists {
            menu.tap(); sleep(2)
            let satir = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", tr ? "ETKİNLİKLER" : "EVENTS")).allElementsBoundByIndex
                .first(where: { $0.frame.minY > 200 && $0.frame.maxY < app.windows.firstMatch.frame.height - 100 })
            if let satir { satir.tap(); sleep(4); rayOlc(app, "cekmece-events") }
            else { iz("çekmece EVENTS satırı ölçülemedi (yok / dokunulamaz)") }
        } else { iz("menü düğmesi ölçülemedi (yok)") }
        app.terminate()
    }

    // ── Y6 · çekmece › SK WALLET ─────────────────────────────────────────────

    private func cekmeceSatiri(_ app: XCUIApplication, _ ad: String, _ kare: String) {
        let menu = app.buttons[tr ? "Menü" : "Menu"].firstMatch
        guard menu.exists else { iz("menü düğmesi ölçülemedi (yok)"); return }
        menu.tap(); sleep(2)
        let satir = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", ad)).firstMatch
        var n = 0
        while !(satir.exists && satir.isHittable) && n < 6 {
            let w = app.windows.firstMatch
            w.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.75))
                .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.35)))
            usleep(700_000); n += 1
        }
        guard satir.exists && satir.isHittable else {
            let adlar = app.buttons.allElementsBoundByIndex.prefix(80).map(\.label).filter { !$0.isEmpty }
            iz("satır «\(ad)» ölçülemedi (yok / dokunulamaz) · görünen düğmeler: \(adlar)")
            kaydet(kare + "-yok")
            return
        }
        iz("satır «\(ad)» çerçeve \(satir.frame) · \(n) kaydırma")
        satir.tap()
        sleep(4)
        let cuzdan = app.staticTexts[tr ? "CÜZDAN" : "WALLET"].exists
        let envanter = app.staticTexts[tr ? "ENVANTER" : "INVENTORY"].exists
        let koleksiyon = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] %@", tr ? "KOLEKSİYON" : "COLLECTION")).firstMatch.exists
        iz("satır «\(ad)» varış: cüzdan başlığı \(cuzdan) · envanter başlığı \(envanter) · koleksiyon \(koleksiyon)")
        kaydet(kare)
    }

    func testCuzdan() {
        var app = baslat(["-sk_dunya", "terminal"])
        cekmeceSatiri(app, tr ? "SK CÜZDANI" : "SK WALLET", "cekmece-sk-cuzdan")
        app.terminate()
        app = baslat(["-sk_dunya", "terminal"])
        cekmeceSatiri(app, tr ? "SK ENVANTERİ" : "SK INVENTORY", "cekmece-sk-envanter")
        app.terminate()
    }

    // ── G19 kalanı · yapışkan kart ───────────────────────────────────────────

    private func kaydir(_ app: XCUIApplication, _ dy: CGFloat) {
        let w = app.windows.firstMatch
        w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
            .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7 - dy)))
        sleep(2)
    }

    func testYapiskan() {
        for (dunya, yol, ad) in [("pro", "streakHub", "streak"), ("train", "lfaEquipment", "lfa-techizat"),
                                  ("train", "lfaLaser", "lfa-laser"), ("train", "tutorials", "tutorials")] {
            let app = baslat(["-sk_dunya", dunya, "-sk_yol", yol])
            sleep(2)
            kaydet("yapiskan-\(ad)-dinlenme")
            kaydir(app, 0.25)
            kaydet("yapiskan-\(ad)-kaydirma")
            kaydir(app, 0.2)
            kaydet("yapiskan-\(ad)-kaydirma2")
            app.terminate()
        }
    }
}
