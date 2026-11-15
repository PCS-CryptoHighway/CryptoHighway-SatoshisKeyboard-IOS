//
//  X304Kare.swift
//  CryptoHighwayUITests
//
//  X304 · X305 teyidi (TF 2017 son doğrulama) — XCUITest dokunuşu. Yalnız yerel dev API, oyuncunun yolundan;
//  her adım bir kare + «=== X304 …» satırı (çerçeveler erişilebilirlik ağacından okunur, uydurma yok).
//    · testBarbell — Signal'de Barbell anahtarı: dokunuş → kapatma onayı → bildirim; açma → bildirim. Hâl başta neyse sonda o
//                    (yalnız «Açık pozisyon yok» iken; kapatmak açık pozisyonları kapatır).
//    · testAralik  — Pro grafiğinin beş aralık çipi: her çipe XCUITest dokunuşu + kare (seçili çip karede okunur).
//  `TEST_RUNNER_SK_DIL` en|tr · `TEST_RUNNER_SK_KARE_DIZIN`. Perf YOK.
//

import XCTest

final class X304Kare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var dil: String { tr ? "tr" : "en" }

    private func iz(_ s: String) { print("=== X304 \(dil) \(s) ===") }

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

    private func kaydir(_ app: XCUIApplication, adim: CGFloat) {
        let w = app.windows.firstMatch
        w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.25))
            .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.25 + adim)))
    }

    private func barbellDokun(_ app: XCUIApplication, _ anahtar: XCUIElement, _ ad: String) {
        iz("\(ad) önce değer \(String(describing: anahtar.value)) · çerçeve \(anahtar.frame)")
        anahtar.tap()
        usleep(900_000)
        let onay = app.buttons.matching(NSPredicate(format: "label IN %@", ["Devam et", "Continue"])).firstMatch
        if onay.exists && onay.isHittable {
            iz("\(ad) onay penceresi «\(onay.label)»")
            kaydet("\(ad)-onay")
            onay.tap(); usleep(600_000)
        } else {
            iz("\(ad) onay penceresi yok")
        }
    }

    func testBarbell() {
        let app = baslat(["-sk_dunya", "signal"])
        let anahtar = app.switches.firstMatch
        var n = 0
        while !(anahtar.exists && anahtar.isHittable) && n < 8 { kaydir(app, adim: 0.2); usleep(600_000); n += 1 }
        let bos = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] %@", tr ? "Açık pozisyon yok" : "No open positions")).firstMatch.exists
        iz("barbell anahtarı: " + (anahtar.exists ? "değer \(String(describing: anahtar.value)) · pozisyon yok sözü \(bos)" : "ölçülemedi (yok)"))
        kaydet("barbell-0")
        guard anahtar.exists && anahtar.isHittable && bos else {
            iz("ölçülemedi: anahtar yok ya da açık pozisyon var"); app.terminate(); return
        }
        let bas = anahtar.value as? String
        for adim in ["1", "2"] {
            barbellDokun(app, anahtar, "barbell-\(adim)")
            kaydet("barbell-\(adim)")
            sleep(5)
            iz("barbell-\(adim) sonra değer \(String(describing: anahtar.value))")
        }
        if (anahtar.value as? String) != bas { barbellDokun(app, anahtar, "barbell-geri"); sleep(5) }
        iz("barbell anahtarı sonda: \(String(describing: anahtar.value)) (başta \(String(describing: bas)))")
        app.terminate()
    }

    func testAralik() {
        let app = baslat(["-sk_dunya", "pro"])
        let adlar = tr ? ["Süre", "1DK", "1GÜN", "7GÜN", "Tümü"] : ["Time", "1m", "1D", "1W", "All"]
        kaydet("aralik-0")
        for ad in adlar + [adlar[2]] {
            let cip = app.buttons.matching(NSPredicate(format: "label == %@", ad)).firstMatch
            guard cip.exists else { iz("çip «\(ad)» ölçülemedi (yok)"); continue }
            iz("çip «\(ad)» çerçeve \(cip.frame) · hittable \(cip.isHittable)")
            cip.tap()
            sleep(3)
            kaydet("aralik-\(ad)")
        }
        app.terminate()
    }

    /// X305 kök ölçümü: dokunuş çipin YAZISINA değil, çizilen çipin kenar boşluğuna (yazının 4 pt solu) iner — parmağın
    /// birkaç punto ıskalaması. Çip seçilirse kenar dokunulabilir; seçilmezse dokunma alanı yalnız yazı.
    func testAralikKenar() {
        let app = baslat(["-sk_dunya", "pro"])
        let adlar = tr ? ["Süre", "1DK", "7GÜN", "Tümü", "1GÜN"] : ["Time", "1m", "1W", "All", "1D"]
        for ad in adlar {
            let cip = app.buttons.matching(NSPredicate(format: "label == %@", ad)).firstMatch
            guard cip.exists else { iz("kenar «\(ad)» ölçülemedi (yok)"); continue }
            let f = cip.frame
            // Aynı mutlak nokta her iki build'de: yazının 4 pt solu. Onarımsız çerçeve = yazı (≈ 12 pt yüksek); onarımlı
            // çerçeve çizilen çip (6 pt yatay kenar boşluğu dahil, 16 pt yüksek) → yazının solu = minX + 6.
            let yaziSol = f.minX + (f.height > 14 ? 6 : 0)
            iz("kenar «\(ad)» çerçeve \(f) · dokunuş x\(yaziSol - 4) y\(f.midY)")
            app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: yaziSol - 4, dy: f.midY)).tap()
            sleep(3)
            kaydet("kenar-\(ad)")
        }
        app.terminate()
    }
}
