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
//    · testSonRotalar      — denetim (DENETIM-TUR5 § 1 · madde 4): hedef dünya açılmış → başka dünya → çekmece ›
//                            DERSLER · USTALIK DERSİ · İLERLEME · SİNYAL PANOSU · MANİPÜLASYON · CANLI AKIŞ.
//    · testAyniSekme       — ikinci denetim: aynı sekmede aynı satır sayfayı yeniden kurmaz (seçili süzgeç kalır).
//    · testKaydirma        — madde 1: DERSLER açık + aşağı kaydırılmış → Fun → çekmece › DERSLER: sayfa tepeden mi.
//    · testTrueMind        — madde 2: Train açılmış → Fun → çekmece › TRUE MIND: Activity karta kayıyor mu.
//    · testTablolar        — madde 3: Train'den çekmece › TABLOLAR (Fun yığınına itilen satır): veri geliyor mu.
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

    private func an() -> String { String(format: "%.3f", Date().timeIntervalSince1970) }

    /// Üst bölgenin çerçeveleri: menü düğmesi (üst çubuk görünür mü) + y > 150'deki ilk 10 metin.
    private func ustOlc(_ app: XCUIApplication, _ ad: String) {
        let menu = app.buttons[tr ? "Menü" : "Menu"].firstMatch
        let m = menu.exists ? "\(Int(menu.frame.minY))" : "yok"
        let metin = app.staticTexts.allElementsBoundByIndex.prefix(60)
            .filter { !$0.label.isEmpty && $0.frame.minY > 150 && $0.frame.minY < 900 }
            .prefix(10).map { "\($0.label.prefix(28))@\(Int($0.frame.minY))" }
        iz("\(ad) menü.y=\(m) · \(Array(metin))")
    }

    private func kaydirAsagi(_ app: XCUIApplication, _ kez: Int) {
        let w = app.windows.firstMatch
        for _ in 0..<kez {
            w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.8))
                .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)))
            sleep(1)
        }
    }

    /// Madde 4: hedef dünya açılmış → başka dünya → çekmece satırı (dokunuş anı `t=` sunucu günlüğüyle eşlenir).
    func testSonRotalar() {
        let vakalar: [([String], String, String, String)] = [
            (["Train", "Fun"], "DERSLER", "LESSONS", "son-dersler"),
            (["Train", "Fun"], "USTALIK DERSİ", "MASTERCLASS", "son-ustalik"),
            (["Train", "Fun"], "İLERLEME", "PROGRESS", "son-ilerleme"),
            (["Signal", "Fun"], "SİNYAL PANOSU", "SIGNAL BOARD", "son-sinyal-panosu"),
            (["Train"], "MANİPÜLASYON", "MANIPULATION", "son-manipulasyon"),
            (["Signal", "Fun"], "CANLI AKIŞ", "LIVE FLOW", "son-canli-akis"),
        ]
        let yalniz = env["SK_X331_VAKA"]
        for (dunyalar, trAd, enAd, kare) in vakalar where yalniz == nil || kare.contains(yalniz!) {
            let app = baslat(["-sk_dunya", "terminal"])
            for d in dunyalar { dunyaTusu(app, d) }
            iz("\(kare) dokunuş t=\(an())")
            cekmeceSatiri(app, tr ? trAd : enAd, kare)
            app.terminate()
        }
    }

    /// Madde 1: DERSLER açık ve aşağı kaydırılmış → Fun → çekmece › DERSLER.
    func testKaydirma() {
        let app = baslat(["-sk_dunya", "terminal"])
        dunyaTusu(app, "Train")
        cekmeceSatiri(app, tr ? "DERSLER" : "LESSONS", "kaydirma-ilk")
        kaydirAsagi(app, 2)
        ustOlc(app, "kaydirma-asagida")
        kaydet("kaydirma-asagida")
        dunyaTusu(app, "Fun")
        cekmeceSatiri(app, tr ? "DERSLER" : "LESSONS", "kaydirma-donus")
        ustOlc(app, "kaydirma-donus")
        app.terminate()
    }

    /// İkinci denetim (DENETIM-TUR6 § A-1): AYNI sekmede DERSLER'in yerel durumu (seçili yol süzgeci, `@State yol`)
    /// varken çekmece › DERSLER — sayfa yeniden kurulmaz, süzgeç seçili kalır (taban davranışı). Kaydırma ölçülemez:
    /// çubuk (☰) kaydırılmış sayfada gizli, çekmeceye yalnız tepeden ulaşılır.
    private func seciliSuzgec(_ app: XCUIApplication) -> String {
        app.buttons.matching(NSPredicate(format: "selected == true")).allElementsBoundByIndex
            .filter { $0.frame.minY > 170 && $0.frame.minY < 280 }.map(\.label).joined(separator: "|")
    }

    func testAyniSekme() {
        let app = baslat(["-sk_dunya", "terminal"])
        dunyaTusu(app, "Train")
        cekmeceSatiri(app, tr ? "DERSLER" : "LESSONS", "ayni-ilk")
        let suzgecler = app.buttons.allElementsBoundByIndex.filter { $0.frame.minY > 170 && $0.frame.minY < 280 && $0.isHittable }
        iz("ayni süzgeçler \(suzgecler.map(\.label))")
        // HEPSİ dışındaki ilk yol süzgeci (ⓘ «Bu ne?» düğmesi süzgeç değil).
        guard let yolSuzgeci = suzgecler.first(where: { !$0.label.hasPrefix(tr ? "HEPSİ" : "ALL") && $0.label != (tr ? "Bu ne?" : "What is this?") && !$0.isSelected })
        else { iz("ayni süzgeç ölçülemedi (yok)"); return }
        yolSuzgeci.tap(); sleep(3)
        let once = seciliSuzgec(app)
        durumOlc(app, "ayni-suzgec")
        iz("ayni süzgeç önce «\(once)»")
        kaydet("ayni-suzgec")
        cekmeceSatiri(app, tr ? "DERSLER" : "LESSONS", "ayni-donus")
        let sonra = seciliSuzgec(app)
        iz("ayni süzgeç sonra «\(sonra)» · yerinde=\(once == sonra && !once.isEmpty)")
        ustOlc(app, "ayni-donus")
        app.terminate()
    }

    /// Madde 2: Train açılmış → Fun → çekmece › TRUE MIND (Train · DERSLER bölümündeki satır).
    func testTrueMind() {
        let app = baslat(["-sk_dunya", "terminal"])
        dunyaTusu(app, "Train")
        dunyaTusu(app, "Fun")
        cekmeceSatiri(app, "TRUE MIND", "truemind")
        ustOlc(app, "truemind")
        app.terminate()
    }

    /// Madde 3: Train'den çekmece › TABLOLAR (MORE · SK, Fun yığınına itilir).
    func testTablolar() {
        let app = baslat(["-sk_dunya", "terminal"])
        dunyaTusu(app, "Train")
        iz("tablolar dokunuş t=\(an())")
        cekmeceSatiri(app, tr ? "TABLOLAR" : "BOARDS", "tablolar")
        ustOlc(app, "tablolar")
        app.terminate()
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
