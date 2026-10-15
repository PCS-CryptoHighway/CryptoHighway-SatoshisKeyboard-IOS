//
//  Probe262KareOlcum.swift
//  CryptoHighwayUITests
//
//  PROBE 262 — `-uiProbe` GÖRÜNÜR YIĞIN NÖBETİ (Blok 253 bulgusu).
//  253'te `-uiProbe dayledger|sefer` izi `main=1 mainSon=dayLedger` dedi ama
//  ekran Activity kökünde kaldı: itiş yığına girdi, oyuncunun GÖRDÜĞÜ yere
//  değil. Bu test izi değil EKRANI ölçer: probe'dan sonra beklenen başlık
//  ekranda mı. `LeverageWarningSheet` için `-uiProbe leverage` sheet'i
//  gerçek sunum yolundan (Market › kaldıraç etkileşimi) açmalı.
//  İki kabukta da koşar: Classic (bayraksız) ve SK (`-kabukProbe -sk_kabuk sk`).
//  Sahte veri YOK; kare `SK_KARE_DIZIN`e `<kabuk>-<dil>-<ad>.png`.
//

import XCTest

final class Probe262KareOlcum: XCTestCase {

    override func setUp() { continueAfterFailure = true }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = ad
        ek.lifetime = .keepAlways
        add(ek)
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
        }
    }

    private func baslat(_ kabuk: String, _ dil: String, _ rota: String) -> XCUIApplication {
        let app = XCUIApplication()
        var a = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                 "-noAchievementPop", "-app_language", dil, "-uiProbe", rota]
        if kabuk == "sk" { a = ["-kabukProbe", "-sk_kabuk", "sk"] + a }
        app.launchArguments = a
        app.launch()
        return app
    }

    /// Başlık EN'de [K] değil; TR tabloları kendi sözünü basar. Ölçüt: EN
    /// başlık ya da TR karşılığı ekranda — ikisi de yoksa probe görünür
    /// yığına inmedi.
    private func olc(_ kabuk: String, _ dil: String, _ rota: String, _ basliklar: [String]) {
        let app = baslat(kabuk, dil, rota)
        let yuklem = NSPredicate(format: "label IN %@", basliklar)
        let oge = app.descendants(matching: .any).matching(yuklem).firstMatch
        let var_ = oge.waitForExistence(timeout: 14)
        kaydet("\(kabuk)-\(dil)-\(rota)")
        print("=== PROBE262 \(kabuk) \(dil) \(rota): \(var_ ? "GÖRÜNÜR «\(oge.label)»" : "YOK — ekran beklenen yüzey değil") ===")
        XCTAssertTrue(var_, "\(kabuk) \(dil) -uiProbe \(rota): beklenen başlık \(basliklar) ekranda yok")
        app.terminate()
    }

    private let gunDefteri = ["THE DAY LEDGER", "GÜN DEFTERİ"]
    private let sefer = ["THE OUTBOUND", "SEFER"]
    private let kaldirac = ["Power Multiplier Warning", "Güç Çarpanı Uyarısı"]

    func testClassicDayLedger() { for d in ["en", "tr"] { olc("classic", d, "dayledger", gunDefteri) } }
    func testClassicSefer()     { for d in ["en", "tr"] { olc("classic", d, "sefer", sefer) } }
    func testClassicLeverage()  { for d in ["en", "tr"] { olc("classic", d, "leverage", kaldirac) } }
    func testSKDayLedger()      { for d in ["en", "tr"] { olc("sk", d, "dayledger", gunDefteri) } }
    func testSKSefer()          { for d in ["en", "tr"] { olc("sk", d, "sefer", sefer) } }
    func testSKLeverage()       { for d in ["en", "tr"] { olc("sk", d, "leverage", kaldirac) } }
}
