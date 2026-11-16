//
//  X321Olcum.swift
//  CryptoHighwayUITests
//
//  X321 (TF 2017 son doğrulama · Ajan P) — oyuncunun yolundan, yalnız yerel dev API, SANAL $. Pozisyon AÇILMAZ.
//    · testY7Yon     — taze açılış × `SK_DENEME` (varsayılan 10): Pro › ilk basış (`SK_ILK` r = REINFORCE · a = ATTACK ·
//                      s = sırayla), sayfanın gönderim tuşu LONG mu SHORT mu okunur, sayfa kapatılır, öteki tuş basılır,
//                      okunur. Her basış «=== X321 Y7 …» satırı; ilk denemenin iki sayfası kare.
//    · testY1Aralik  — Pro'da `SK_DENEME` (varsayılan 20) kez 1GÜN → hemen Tümü; 4 sn sonra kare (eksen etiketi karede).
//    · testY2Piyasa  — `-uiProbe market` (CryptoMarket): açılış karesi + bir adım aşağı kaydırma karesi.
//  `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_ETIKET` (sonra|once). Perf YOK.
//

import XCTest

final class X321Olcum: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] != "en" }
    private var dil: String { tr ? "tr" : "en" }
    private var etiket: String { env["SK_ETIKET"] ?? "sonra" }
    private var deneme: Int { Int(env["SK_DENEME"] ?? "") ?? 0 }

    private func iz(_ s: String) { print("=== X321 \(etiket) \(dil) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(etiket)-\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(etiket)-\(dil)-\(ad).png"))
    }

    private func baslat(_ ek: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", dil] + ek
        app.launch()
        return app
    }

    private func kaydir(_ app: XCUIApplication, yukari: Bool, adim: CGFloat = 0.25) {
        let w = app.windows.firstMatch
        let x = 6 / max(1, w.frame.width)
        let bas: CGFloat = yukari ? 0.70 : 0.30
        w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas))
            .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas + (yukari ? -adim : adim))))
    }

    // MARK: Y7

    /// Aksiyon tuşu: erişilebilirlik adı «Reinforce — …» / «Attack — …» (pro.zone.*.a11y). Canlı akış gelene dek kapalı.
    private func tus(_ app: XCUIApplication, _ r: Bool) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", r ? "Reinforce —" : "Attack —")).firstMatch
    }

    /// Sayfanın gönderim tuşu (etiket.long / etiket.short), örtülmemiş olanı.
    private func sayfaYonu(_ app: XCUIApplication) -> String {
        for _ in 0..<16 {
            for ad in ["LONG", "SHORT"] {
                let q = app.buttons.matching(NSPredicate(format: "label == %@", ad)).allElementsBoundByIndex
                if q.contains(where: { $0.exists && $0.isHittable }) { return ad }
            }
            usleep(250_000)
        }
        return "ölçülemedi"
    }

    private func sayfaKapat(_ app: XCUIApplication) {
        let w = app.windows.firstMatch
        w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.08))
            .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95)), withVelocity: .fast,
                   thenHoldForDuration: 0)
        sleep(2)
    }

    private func bas(_ app: XCUIApplication, _ r: Bool, _ n: Int, _ sira: String) -> String {
        let t = tus(app, r)
        var k = 0
        while !(t.exists && t.isHittable && t.isEnabled) && k < 12 {
            if t.exists && t.frame.minY > app.windows.firstMatch.frame.height * 0.8 { kaydir(app, yukari: true, adim: 0.15) }
            sleep(1); k += 1
        }
        guard t.exists && t.isHittable else { iz("Y7 \(n) \(sira) \(r ? "REINFORCE" : "ATTACK") → ölçülemedi (tuş yok)"); return "ölçülemedi" }
        t.tap()
        let y = sayfaYonu(app)
        let beklenen = r ? "LONG" : "SHORT"
        iz("Y7 \(n) \(sira) \(r ? "REINFORCE" : "ATTACK") → \(y) \(y == beklenen ? "DOĞRU" : (y == "ölçülemedi" ? "" : "YANLIŞ"))")
        if n == 1 { kaydet("y7-\(n)-\(sira)-\(r ? "reinforce" : "attack")") }
        sayfaKapat(app)
        return y
    }

    func testY7Yon() {
        let toplam = deneme > 0 ? deneme : 10
        let ilk = env["SK_ILK"] ?? "r"
        var dogru = 0, yanlis = 0, olcul = 0
        for n in 1...toplam {
            let app = baslat(["-sk_dunya", "pro"])
            sleep(6)
            let rIlk = ilk == "r" || (ilk == "s" && n % 2 == 1)
            for (sira, r) in [("ilk", rIlk), ("ikinci", !rIlk)] {
                let y = bas(app, r, n, sira)
                if y == "ölçülemedi" { olcul += 1 } else if y == (r ? "LONG" : "SHORT") { dogru += 1 } else { yanlis += 1 }
            }
            app.terminate()
        }
        iz("Y7 TOPLAM \(toplam) açılış · doğru \(dogru) · yanlış \(yanlis) · ölçülemedi \(olcul)")
    }

    // MARK: Y1

    func testY1Aralik() {
        let toplam = deneme > 0 ? deneme : 20
        let app = baslat(["-sk_dunya", "pro"])
        sleep(10)
        let gun = app.buttons.matching(NSPredicate(format: "label == %@", tr ? "1GÜN" : "1D")).firstMatch
        let tumu = app.buttons.matching(NSPredicate(format: "label == %@", tr ? "Tümü" : "All")).firstMatch
        guard gun.waitForExistence(timeout: 10), tumu.exists else { iz("Y1 ölçülemedi: çip yok"); kaydet("y1-cip-yok"); return }
        let g = gun.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let t = tumu.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        for n in 1...toplam {
            let bas = Date()
            g.tap()
            t.tap()
            iz("Y1 \(n) 1GÜN→Tümü arası ≤ \(String(format: "%.2f", Date().timeIntervalSince(bas))) sn · \(Date())")
            sleep(4)
            kaydet(String(format: "y1-%02d", n))
        }
        app.terminate()
    }

    // MARK: Y2

    func testY2Piyasa() {
        let app = baslat(["-uiProbe", "market"])
        sleep(12)
        kaydet("y2-piyasa")
        kaydir(app, yukari: true, adim: 0.18)
        sleep(2)
        kaydet("y2-piyasa-kaydirilmis")
        app.terminate()
    }
}
