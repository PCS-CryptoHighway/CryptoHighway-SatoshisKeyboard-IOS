//
//  Kucukler2017Kare.swift
//  CryptoHighwayUITests
//
//  TF 2017 öncesi küçükler (Ajan U) — kareler + dokunuş izi. Yalnız yerel dev API, oyuncunun yolundan; her adım bir
//  kare + «=== K2017 …» satırı (metinler erişilebilirlik ağacından okunur, uydurma yok).
//    · testG6   — Onay 287 G6: Rehberler sayfasının yapışkan LFA kartı + Mod Seç sayfası mod adını tablodan okur
//                 (TR «LFA Bilgileri», EN «LFA Information»). `TEST_RUNNER_SK_DIL` en|tr → `-app_language`.
//    · testX328 — Dil sayfası: satırın ADINA dokunuş dili seçer (daireye değil), sonra BAYRAĞA dokunuş başlangıç dilini
//                 geri kurar. `-app_language` KULLANILMAZ (argüman alanı `app_language`'ı ezer; X321T2Kare notu).
//                 Dil değişince kök yeniden kurulur: her adım yeni süreçte `-sk_yol chooseLanguage` ile açılır.
//  `TEST_RUNNER_SK_KARE_DIZIN` · `TEST_RUNNER_SK_ETIKET`. Perf YOK.
//

import XCTest

final class Kucukler2017Kare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var etiket: String { env["SK_ETIKET"] ?? "sonra" }
    private var dil: String { tr ? "tr" : "en" }

    private func iz(_ s: String) { print("=== K2017 \(etiket) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(etiket)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        iz("kare \(ad) \(Self.saat())")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(etiket)-\(ad).png"))
    }

    private static func saat() -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f.string(from: Date())
    }

    private func baslat(_ ek: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk"] + ek
        app.launch()
        sleep(7)
        return app
    }

    private func etiketler(_ app: XCUIApplication, _ adlar: [String]) -> [XCUIElement] {
        app.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", adlar)).allElementsBoundByIndex
            .filter { $0.exists }
    }

    // MARK: - G6

    func testG6() {
        let app = baslat(["-app_language", dil, "-sk_yol", "tutorials"])
        let ad = ["LFA Bilgileri", "LFA Information"]
        let kart = etiketler(app, ad)
        iz("\(dil) Rehberler mod adı: " + (kart.isEmpty ? "ölçülemedi (yok)" : kart.map { "«\($0.label)» y\(Int($0.frame.minY))" }
            .joined(separator: " | ")))
        kaydet("\(dil)-g6-rehberler-ust")
        if let e = kart.first(where: { $0.isHittable }) {
            e.tap()
            sleep(2)
            let liste = etiketler(app, ad)
            iz("\(dil) Mod Seç mod adı: " + (liste.isEmpty ? "ölçülemedi (yok)" : liste.map { "«\($0.label)» y\(Int($0.frame.minY))" }
                .joined(separator: " | ")))
            kaydet("\(dil)-g6-mod-sec")
            XCTAssertTrue(liste.contains { $0.label == (tr ? "LFA Bilgileri" : "LFA Information") })
        } else {
            iz("\(dil) kart dokunulamadı: Mod Seç ölçülemedi")
        }
        XCTAssertTrue(kart.contains { $0.label == (tr ? "LFA Bilgileri" : "LFA Information") })
        app.terminate()
    }

    // MARK: - X328

    /// Sayfa başlığından dil: «Dil» → tr, «Language» → en.
    private func sayfaDili(_ app: XCUIApplication) -> String? {
        if !etiketler(app, ["Dil"]).isEmpty { return "tr" }
        if !etiketler(app, ["Language"]).isEmpty { return "en" }
        return nil
    }

    /// Satırın ADI (aynı metin açıklamada da geçebilir: en üstteki satır adıdır).
    private func satirAdi(_ app: XCUIApplication, _ hedef: String) -> XCUIElement? {
        let adi = hedef == "tr" ? "Türkçe" : "English"
        return app.staticTexts.matching(NSPredicate(format: "label == %@", adi)).allElementsBoundByIndex
            .filter { $0.exists }.min(by: { $0.frame.minY < $1.frame.minY })
    }

    func testX328() {
        var app = baslat(["-sk_yol", "chooseLanguage"])
        guard let ilk = sayfaDili(app) else {
            kaydet("x328-olculemedi"); XCTFail("dil sayfası başlığı yok"); app.terminate(); return
        }
        let ikinci = ilk == "tr" ? "en" : "tr"
        iz("başlangıç dili \(ilk) (sayfa başlığından)")
        kaydet("x328-1-\(ilk)-dil-sayfasi")

        // 1) Satırın ADINA dokun (metnin ortası: sağdaki dairenin çok solunda).
        guard let e = satirAdi(app, ikinci) else { XCTFail("satır adı yok"); app.terminate(); return }
        let w = app.windows.firstMatch
        iz("ada dokunuş «\(e.label)» x\(Int(e.frame.midX)) y\(Int(e.frame.midY)) · pencere genişliği \(Int(w.frame.width)) \(Self.saat())")
        e.tap()
        sleep(6)
        app.terminate()
        app = baslat(["-sk_yol", "chooseLanguage"])
        let sonra = sayfaDili(app)
        iz("ada dokunuş sonrası dil \(sonra ?? "ölçülemedi") (beklenen \(ikinci))")
        kaydet("x328-2-\(ikinci)-ada-dokunus-sonrasi")
        XCTAssertEqual(sonra, ikinci, "satırın adına dokunuş dili seçmedi")

        // 2) Başlangıç dilinin BAYRAĞINA dokun (satırın sol ucu, adın solunda) → geri kurulur.
        if let a = satirAdi(app, ilk) {
            let bayrak = a.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0.5)).withOffset(CGVector(dx: -35, dy: 6))
            iz("bayrağa dokunuş (ad x\(Int(a.frame.minX)) solu) \(Self.saat())")
            bayrak.tap()
            sleep(6)
        }
        app.terminate()
        app = baslat(["-sk_yol", "chooseLanguage"])
        let son = sayfaDili(app)
        iz("bayrak dokunuşu sonrası dil \(son ?? "ölçülemedi") (beklenen \(ilk))")
        kaydet("x328-3-\(ilk)-bayrak-dokunus-sonrasi")
        XCTAssertEqual(son, ilk, "bayrağa dokunuş dili geri kurmadı")
        if son != ilk, let a = satirAdi(app, ilk) {
            // Güvenlik ağı: başlangıç dili her koşulda geri kurulur (sağdaki daire, eski tek yol).
            let w2 = app.windows.firstMatch
            w2.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: w2.frame.maxX - 30, dy: a.frame.midY + 8)).tap()
            sleep(6)
            iz("güvenlik ağı: daire ile \(ilk) geri kuruldu")
        }
        app.terminate()
    }
}
