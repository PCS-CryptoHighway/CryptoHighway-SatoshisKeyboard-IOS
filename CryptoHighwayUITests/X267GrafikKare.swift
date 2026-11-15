//
//  X267GrafikKare.swift
//  CryptoHighwayUITests
//
//  X267 (KARAR 97) · iki grafik kusurunun önce / sonra kareleri. Yalnız yerel dev API. Oyuncunun yolundan.
//    · testProTumu — Pro › «Tümü/All»: TR + EN, her dilde 3 deneme; her denemede 3 · 12 · 25 sn kare (son değer etiketi
//                    canlı fiyatı mı söylüyor, zamanlama mı, dil mi). Dil uygulama argümanıyla, deneme başına yeniden açılış.
//    · testP08Grafik — P08 pozisyon yokken şerit + perp mark grafiği (son değer etiketi soluk mu).
//  `SK_DIL` en|tr (yalnız P08) · `SK_KARE_DIZIN` · `SK_ETIKET` (once|sonra). Perf YOK.
//

import XCTest

final class X267GrafikKare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var etiket: String { env["SK_ETIKET"] ?? "kare" }

    private func iz(_ s: String) { print("=== X267 \(etiket) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        iz("kare \(ad) \(Date())")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(etiket)-\(ad).png"))
    }

    private func baslat(_ dil: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk", "-app_language", dil]
        app.launch()
        sleep(4)
        return app
    }

    /// Alt sekme: etiket rozet taşıyabilir («Train, 3») ve öğe her zaman `button` değil → en alttaki eşleşen öğe.
    private func sekme(_ app: XCUIApplication, _ ad: String) -> XCUIElement? {
        let l = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@ OR label BEGINSWITH %@", ad, ad + ","))
            .allElementsBoundByIndex.filter { $0.exists && $0.isHittable }
        return l.max(by: { $0.frame.minY < $1.frame.minY })
    }

    private func sekmeAc(_ app: XCUIApplication, _ ad: String) -> Bool {
        var w = 0
        while sekme(app, ad) == nil && w < 20 { sleep(1); w += 1 }
        guard let s = sekme(app, ad) else { return false }
        s.tap()
        return true
    }

    private func kaydir(_ app: XCUIApplication, yukari: Bool = true, adim: CGFloat = 0.30) {
        let w = app.windows.firstMatch
        let x = 4 / max(1, w.frame.width)
        let bas: CGFloat = yukari ? 0.78 : 0.22
        w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas))
            .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas + (yukari ? -adim : adim))))
    }

    func testProTumu() {
        for dil in ["tr", "en"] {
            for deneme in 1...3 {
                let app = baslat(dil)
                guard sekmeAc(app, "Pro") else { kaydet("pro-\(dil)-\(deneme)-olculemedi"); iz("ölçülemedi: Pro sekmesi yok"); continue }
                sleep(10)
                let tumu = app.buttons.matching(NSPredicate(format: "label IN %@", ["All", "Tümü"])).firstMatch
                guard tumu.waitForExistence(timeout: 5) else { kaydet("pro-\(dil)-\(deneme)-tumu-yok"); app.terminate(); continue }
                tumu.tap()
                for sn in [3, 12, 25] {
                    sleep(UInt32(sn == 3 ? 3 : (sn == 12 ? 9 : 13)))
                    let fiyat = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "BTC, $")).firstMatch
                    iz("pro-\(dil)-\(deneme)-\(sn)sn canlı: \(fiyat.exists ? "«\(fiyat.label)»" : "ölçülemedi")")
                    kaydet("pro-\(dil)-\(deneme)-\(sn)sn")
                }
                app.terminate()
            }
        }
    }

    func testP08Grafik() {
        let tr = env["SK_DIL"] == "tr"
        let app = baslat(tr ? "tr" : "en")
        guard sekmeAc(app, "Train") else { kaydet("p08-olculemedi"); return }
        sleep(3)
        let baslik = tr ? "Likidasyon çizgini vaktinde oku" : "Read your liquidation line in time"
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] %@", baslik)).firstMatch
        for _ in 0..<3 {
            for _ in 0..<8 { kaydir(app, yukari: false); usleep(250_000) }
            let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
                .filter { $0.isHittable }
            if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
            var n = 0
            while !kart.exists && n < 16 { kaydir(app); sleep(1); n += 1 }
            if kart.exists { break }
        }
        guard kart.exists else { kaydet("p08-\(tr ? "tr" : "en")-kart-yok"); return }
        var k = 0
        while kart.frame.minY > app.windows.firstMatch.frame.height * 0.55 && k < 8 { kaydir(app); sleep(1); k += 1 }
        guard let t = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT", "CONTINUE", "DEVAM", "DEVAM ET"]))
            .allElementsBoundByIndex.filter({ $0.frame.minY > kart.frame.minY }).min(by: { $0.frame.minY < $1.frame.minY })
        else { kaydet("p08-\(tr ? "tr" : "en")-devam-yok"); return }
        t.tap()
        sleep(10)
        let son = app.staticTexts.matching(NSPredicate(format: "label ENDSWITH %@", tr ? "· SON" : "· LAST")).firstMatch
        let h = app.windows.firstMatch.frame.height
        var n = 0
        while n < 14 && !(son.exists && son.frame.minY > 0 && son.frame.minY < h * 0.33) {
            kaydir(app, yukari: !(son.exists && son.frame.minY < 0), adim: 0.18); usleep(700_000); n += 1
        }
        sleep(2)
        kaydet("p08-\(tr ? "tr" : "en")-grafik")
        app.terminate()
    }
}
