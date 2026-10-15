//
//  Siz224KareOlcum.swift
//  CryptoHighwayUITests
//
//  SOR-S 224 KARESİ — DENETIM-SOR-S-2026-10-15 §L (6) / N4: resmi CH hesap
//  ekranları SK build'inde açılıyor mu, açılıyorsa TR "sen" mi? Hesapsız
//  boş sim; misafir girişine ve hesap açan düğmeye DOKUNULMAZ.
//   · onboarding son sayfa düğmesi (S15 "Get Started" / "Başla")
//   · eşik ekranı (S04 welcome_message)
//   · `-authProbe` (yalnız DEBUG, AppCoordinator) ile auth zincirinin
//     ekranları: signIn · createAccount · createPassword · resetPassword ·
//     verifyEmail · createName · createUsername
//  Sahte veri YOK. Görünmeyen "ölçülemedi" diye günlüğe yazılır.
//
//  Dil `SK_KARE_DIL` (en|tr; boşsa ikisi), kare `SK_KARE_DIZIN`e
//  `<dil>-<ad>.png`; ölçümler `=== SIZ224 …` satırlarında. Onboarding yalnız
//  ilk açılışta görünür → her dil temiz kurulumla (uygulama kaldırılarak) koşulur.
//

import XCTest

final class Siz224KareOlcum: XCTestCase {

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
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                               "-app_language", dil] + ek
        app.launch()
        return app
    }

    private func oge(_ app: XCUIApplication, _ yuklem: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: yuklem)).firstMatch
    }

    private func metinler(_ app: XCUIApplication) -> [String] {
        app.staticTexts.allElementsBoundByIndex.prefix(16).map { $0.label }.filter { !$0.isEmpty }
    }

    private func onboarding(_ dil: String) {
        let app = baslat(dil, [])
        Thread.sleep(forTimeInterval: 6)
        let ileri = oge(app, dil == "tr" ? "label == 'İleri'" : "label == 'Next'")
        let son = oge(app, dil == "tr" ? "label == 'Başla'" : "label == 'Get Started'")
        var adim = 0
        while ileri.exists && !son.exists && adim < 8 {
            ileri.tap(); adim += 1
            Thread.sleep(forTimeInterval: 1.2)
        }
        if son.exists {
            kaydet("onboarding-son", dil)
            print("=== SIZ224 \(dil) onboarding-son: «\(son.label)» (\(adim) ileri) ===")
            son.tap()
            Thread.sleep(forTimeInterval: 4)
        } else {
            print("=== SIZ224 \(dil) onboarding-son: ölçülemedi (son düğme yok; \(adim) ileri) · eski «Başlayın» \(oge(app, "label == 'Başlayın'").exists ? "VAR" : "yok") ===")
        }
        kaydet("esik", dil)
        print("=== SIZ224 \(dil) esik: \(metinler(app)) ===")
        app.terminate()
    }

    private func authEkrani(_ probe: String, _ dil: String) {
        let app = baslat(dil, ["-authProbe", probe])
        Thread.sleep(forTimeInterval: 5)
        kaydet("auth-\(probe)", dil)
        let siz = metinler(app).filter { m in
            let k = m.lowercased()
            return k.range(of: "n[ıiuü]z", options: .regularExpression) != nil
                && !k.contains("henüz") && !k.contains("yalnız")
        }
        print("=== SIZ224 \(dil) auth-\(probe): \(metinler(app)) · siz-kalıbı \(siz.isEmpty ? "0" : "\(siz)") ===")
        app.terminate()
    }

    func testSiz224Kare() {
        let ortam = ProcessInfo.processInfo.environment["SK_KARE_DIL"] ?? ""
        for dil in (ortam.isEmpty ? ["en", "tr"] : [ortam]) {
            onboarding(dil)
            for p in ["signIn", "createAccount", "createPassword", "resetPassword",
                      "verifyEmail", "createName", "createUsername"] {
                authEkrani(p, dil)
            }
        }
    }
}
