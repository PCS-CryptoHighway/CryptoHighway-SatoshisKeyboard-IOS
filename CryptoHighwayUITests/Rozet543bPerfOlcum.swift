//
//  Rozet543bPerfOlcum.swift
//  CryptoHighwayUITests
//
//  543-b — canlı rozet + ortam nefesi perf, ÖNCE ↔ SONRA aynı akış, aynı sim:
//    · `testP02` Train › LESSONS › P02 kartı › START › oynatıcı (LIVE nabzı başlıkta, ekranda)
//    · `testTerminal` Fun › Terminal (grafik başlığındaki LIVE nabzı ekranda)
//    · `testP02Kaydirma` aynı P02 oynatıcısı, pencerede 0,6 sn'de bir dikey kaydırma (548 akışının eşdeğeri);
//      kaydırma koordinatla sentezlenir (ağaç sorgusu yok), yön her adımda değişir — içerik uçta takılmaz.
//  Gezinme erişilebilirlik sorgusuyla yapılır; ÖLÇÜM PENCERESİ SORGUSUZDUR: işaret satırı + damga dosyası,
//  sonra yalnız `sleep(SK_BEKLE)` (varsayılan 40 sn) — Time Profiler bu pencerede bağlıdır, test süreci
//  uygulamanın ağacını hiç sorgulamaz (sorgu = uygulamada a11y anlık görüntüsü = yığına sızan iş).
//  Kare: `<etiket>-<yüzey>-0` (pencere öncesi) · `-1` (sonrası), yalnız ekran görüntüsü (ağaç dökümü yok).
//  Sahte veri YOK: gerçek DB seferi, canlı besleme. Bulunamayan öğe «ölçülemedi».
//

import XCTest

final class Rozet543bPerfOlcum: XCTestCase {

    private var ortam: [String: String] { ProcessInfo.processInfo.environment }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = ad
        ek.lifetime = .keepAlways
        add(ek)
        guard let dizin = ortam["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
    }

    /// İşaret: hem günlük satırı hem damga dosyası (xcodebuild günlüğü tamponlu; betik dosyayı izler).
    private func damga(_ ad: String, _ olay: String) {
        print("=== ROZET543B \(ad) \(olay) ===")
        guard let dizin = ortam["SK_KARE_DIZIN"] else { return }
        try? "\(olay) \(Date().timeIntervalSince1970)\n"
            .write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad)-damga.txt"), atomically: true, encoding: .utf8)
    }

    private func pencere(_ ad: String) {
        let bekle = UInt32(ortam["SK_BEKLE"] ?? "40") ?? 40
        kaydet("\(ad)-0")
        damga(ad, "basla")
        sleep(bekle)
        damga(ad, "bitti")
        kaydet("\(ad)-1")
    }

    /// Kaydırmalı pencere (548 eşdeğeri): koordinatlar pencereden önce bir kez kurulur, döngüde ağaç sorgusu yok.
    private func kaydirmaPenceresi(_ ad: String, _ app: XCUIApplication) {
        let bekle = TimeInterval(ortam["SK_BEKLE"] ?? "40") ?? 40
        let ust = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.35))
        let alt = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.70))
        kaydet("\(ad)-0")
        damga(ad, "basla")
        let son = Date().addingTimeInterval(bekle)
        var asagi = true
        while Date() < son {
            let t0 = Date()
            (asagi ? alt : ust).press(forDuration: 0.02, thenDragTo: asagi ? ust : alt,
                                      withVelocity: .default, thenHoldForDuration: 0)
            asagi.toggle()
            let kalan = 0.6 - Date().timeIntervalSince(t0)
            if kalan > 0 { Thread.sleep(forTimeInterval: kalan) }
        }
        damga(ad, "bitti")
        kaydet("\(ad)-1")
    }

    private func uygulama(_ dil: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                               "-sk_kabuk", "sk", "-app_language", dil]
        app.launch()
        sleep(4)
        return app
    }

    func testP02() {
        let ad = "\(ortam["SK_ETIKET"] ?? "olcum")-p02"
        let app = uygulama("en")
        if p02Ac(app, ad) { pencere(ad) }
    }

    func testP02Kaydirma() {
        let ad = "\(ortam["SK_ETIKET"] ?? "olcum")-p02kaydirma"
        let app = uygulama("en")
        if p02Ac(app, ad) { kaydirmaPenceresi(ad, app) }
    }

    private func p02Ac(_ app: XCUIApplication, _ ad: String) -> Bool {
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
        guard train.waitForExistence(timeout: 15) else { kaydet("\(ad)-acilis"); print("=== ROZET543B \(ad) ölçülemedi: Train yok ==="); return false }
        train.tap()
        sleep(3)
        let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS"])).allElementsBoundByIndex
        if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", "Pick your risk")).firstMatch
        var n = 0
        while !kart.isHittable && n < 10 { app.swipeUp(); n += 1 }
        guard kart.exists else { kaydet("\(ad)-liste"); print("=== ROZET543B \(ad) ölçülemedi: P02 kartı yok ==="); return false }
        let tuslar = app.buttons.matching(NSPredicate(format: "label == %@", "START")).allElementsBoundByIndex
        guard let basla = tuslar.filter({ $0.frame.minY > kart.frame.minY }).min(by: { $0.frame.minY < $1.frame.minY }),
              basla.frame.minY - kart.frame.minY < 120 else {
            kaydet("\(ad)-liste"); print("=== ROZET543B \(ad) ölçülemedi: START yok ==="); return false
        }
        basla.tap()
        sleep(8)
        return true
    }

    func testTerminal() {
        let ad = "\(ortam["SK_ETIKET"] ?? "olcum")-terminal"
        let app = uygulama("en")
        let fun = app.buttons.matching(NSPredicate(format: "label IN %@", ["Fun"])).firstMatch
        guard fun.waitForExistence(timeout: 15) else { kaydet("\(ad)-acilis"); print("=== ROZET543B \(ad) ölçülemedi: Fun yok ==="); return }
        fun.tap()
        sleep(10)
        pencere(ad)
    }
}
