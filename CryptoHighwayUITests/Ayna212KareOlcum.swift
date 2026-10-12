//
//  Ayna212KareOlcum.swift
//  CryptoHighwayUITests
//
//  AYNA 212 KARESİ — TR onay 4 (DENETIM-TR-ONAY-4 §L iOS), oyuncunun
//  gördüğü yoldan, EN + TR:
//   · Daily Challenge (`-uiProbe daily`): değiştirici çipi "MODIFIER" /
//     "DEĞİŞTİRİCİ" (G-2; eski TR "MODİFİYE")
//   · Fight Arena kapısı (`-uiProbe dojo`): oda kapısı "STANCE CHAMBER" /
//     "DURUŞ ODASI" (G-1; eski TR "STANCE CHAMBER")
//   · SOR-S (yalnız `SK_KARE_SORS=1`, hesapsız misafir sim): eşik ekranı →
//     "I have an account" / "Hesabım var" → resmi CH AuthOptions; ekranda
//     "siz" dilinin çizilip çizilmediği ölçülür (welcome_message).
//  Sahte veri YOK. Görünmeyen "ölçülemedi" diye günlüğe yazılır.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`)
//  dizinine `<dil>-<ad>.png`; ölçümler `=== AYNA212 …` satırlarında günlükte.
//

import XCTest

final class Ayna212KareOlcum: XCTestCase {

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

    private func baslat(_ dil: String, _ ek: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil] + ek
        app.launch()
        return app
    }

    private func oge(_ app: XCUIApplication, _ yuklem: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: yuklem)).firstMatch
    }

    private func olc(_ ad: String, _ dil: String, _ yeni: XCUIElement, _ eski: XCUIElement) {
        let y = yeni.exists ? "«\(yeni.label)»" : "ölçülemedi (öğe yok)"
        print("=== AYNA212 \(dil) \(ad): yeni \(y) · eski \(eski.exists ? "VAR «\(eski.label)»" : "yok") ===")
    }

    private var sors: Bool { ProcessInfo.processInfo.environment["SK_KARE_SORS"] == "1" }

    private func daily(_ dil: String) {
        let app = baslat(dil, ["-uiProbe", "daily"])
        Thread.sleep(forTimeInterval: 10)
        kaydet("daily-degistirici", dil)
        olc("daily-degistirici", dil,
            oge(app, dil == "tr" ? "label == 'DEĞİŞTİRİCİ'" : "label == 'MODIFIER'"),
            oge(app, "label ==[c] 'MODİFİYE'"))
        olc("daily-baslik", dil,
            oge(app, dil == "tr" ? "label CONTAINS 'Değiştiricisi'" : "label CONTAINS[c] 'Modifier'"),
            oge(app, "label CONTAINS 'Modifiyesi'"))
        app.terminate()
    }

    private func dojo(_ dil: String) {
        let app = baslat(dil, ["-uiProbe", "dojo"])
        Thread.sleep(forTimeInterval: 10)
        kaydet("dojo-kapi", dil)
        olc("dojo-oda-kapisi", dil,
            oge(app, dil == "tr" ? "label CONTAINS 'DURUŞ ODASI'" : "label CONTAINS 'STANCE CHAMBER'"),
            oge(app, dil == "tr" ? "label CONTAINS 'STANCE CHAMBER'" : "label CONTAINS 'DURUŞ ODASI'"))
        app.terminate()
    }

    private func sorS(_ dil: String) {
        let app = baslat(dil, [])
        Thread.sleep(forTimeInterval: 6)
        // Yeni kurulum: önce onboarding (Atla/Skip — hesap açmaz, misafir girişi yapmaz).
        let atla = oge(app, dil == "tr" ? "label == 'Atla'" : "label == 'Skip'")
        print("=== AYNA212 \(dil) sors-onboarding: \(atla.exists ? "var, atlandı" : "yok") ===")
        if atla.exists { atla.tap(); Thread.sleep(forTimeInterval: 4) }
        kaydet("sors-esik", dil)
        let gorunen = app.staticTexts.allElementsBoundByIndex.prefix(12).map { $0.label }
        print("=== AYNA212 \(dil) sors-esik-metin: \(gorunen) ===")
        let hesap = oge(app, dil == "tr" ? "label == 'Hesabım var'" : "label == 'I have an account'")
        print("=== AYNA212 \(dil) sors-esik-dugmesi: \(hesap.exists ? "«\(hesap.label)»" : "ölçülemedi (öğe yok)") ===")
        guard hesap.exists else { app.terminate(); return }
        hesap.tap()
        Thread.sleep(forTimeInterval: 3)
        kaydet("sors-authoptions", dil)
        let hosgeldin = oge(app, dil == "tr" ? "label CONTAINS 'Hoşgeldiniz'" : "label CONTAINS 'Welcome'")
        print("=== AYNA212 \(dil) sors-welcome: \(hosgeldin.exists ? "ÇİZİLİYOR «\(hosgeldin.label)»" : "yok") ===")
        app.terminate()
    }

    func testAyna212Kare() {
        for dil in ["en", "tr"] {
            if sors {
                sorS(dil)
            } else {
                daily(dil)
                dojo(dil)
            }
        }
    }
}
