//
//  T3GirisKare.swift
//  CryptoHighwayUITests
//
//  X95 T3 (blok 562) giriş formu kareleri. Hesapsız sim; misafir girişine ve
//  hesap açan düğmeye DOKUNULMAZ, form gönderilmez. Tur:
//    eşik ekranı → «Sign in» → form → e-posta alanı odakta → şifre alanı odakta
//    → «Forgot password?» → e-posta formu.
//  Tema `SK_TEMA` (pro|default|simple|focus), kare `SK_KARE_DIZIN`e
//  `giris-<n>-<ad>-<tema>.png`. Bulunamayan öğe «=== T3GIRIS ölçülemedi: … ===».
//  Kare yalnız ekran içindir; a11y sorgusu süre ölçümüne katılmaz.
//

import XCTest

final class T3GirisKare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tema: String { env["SK_TEMA"] ?? "default" }

    private func iz(_ s: String) { print("=== T3GIRIS \(tema) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        iz("kare \(ad)")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("giris-\(ad)-\(tema).png"))
    }

    private func dokun(_ app: XCUIApplication, _ oge: XCUIElement, _ ad: String) -> Bool {
        guard oge.waitForExistence(timeout: 12) else { iz("ölçülemedi: \(ad) yok"); return false }
        oge.tap()
        sleep(2)
        return true
    }

    func testGirisFormu() {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                               "-sk_tema", tema, "-app_language", "en"]
        app.launch()
        sleep(6)
        kaydet("0-esik")
        let girisDugmesi = app.buttons.matching(NSPredicate(format: "label ==[c] 'Sign in'")).firstMatch
        guard dokun(app, girisDugmesi, "Sign in düğmesi") else { return }
        sleep(1)
        kaydet("1-form")
        if dokun(app, app.textFields.firstMatch, "e-posta alanı") { kaydet("2-eposta-odak") }
        if dokun(app, app.secureTextFields.firstMatch, "şifre alanı") { kaydet("3-sifre-odak") }
        let unuttum = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Forgot'")).firstMatch
        if dokun(app, unuttum, "Forgot password") { sleep(1); kaydet("4-unuttum") }
        app.terminate()
    }
}
