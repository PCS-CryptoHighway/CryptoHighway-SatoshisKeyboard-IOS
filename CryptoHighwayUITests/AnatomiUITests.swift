//
//  AnatomiUITests.swift
//  CryptoHighwayUITests
//
//  🔴 NİYE VAR: anatomi iki kez "oldu" diye teslim edildi ve iki kez çalışmadı.
//  İkisinde de kanıt bir EKRAN KARESİYDİ — kare "çizildi"yi kanıtlar,
//  "çalışıyor"u kanıtlamaz. Buradaki her test GERÇEKTEN BASAR.
//
//  Ölçtüğü sözleşme: anatomi-tuvali/SPEC.md §1 (matruşka) + §2.1 (tek tuş).
//      EV → ODA → TERMİNAL → MARKET, geri katman katman.
//

import XCTest

final class AnatomiUITests: XCTestCase {

    private var app: XCUIApplication!
    private let bekleme: TimeInterval = 30

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        // 🔴 GİRİŞSİZ KABUK (2026-09-04 geri kondu). `-uiProbe kabuk` satırı
        // 297fce8a'da gerekçesiz silinmişti; 08-31 11:13 koşusu bir sim'in
        // KALICI OTURUMUNA yaslandı (iPhone 17 Pro). Taze sim'de giriş
        // ekranı gelir ve 7 test "EV kökü BULUNAMADI" ile kör düşer; normal
        // yol ayrıca `DisclaimerModal`i (opak tam-ekran) doğurabilir = sahte
        // sağırlık. Testin ölçtüğü şey KABUK, giriş değil.
        app.launchArguments = ["-uiProbe", "kabuk"]
        app.launch()
    }

    private func bekle(_ e: XCUIElement, _ ad: String,
                       file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(e.waitForExistence(timeout: bekleme),
                      "BULUNAMADI: \(ad)", file: file, line: line)
    }

    private var ev: XCUIElement { app.otherElements["ev.root"] }
    private var oda: XCUIElement { app.otherElements["oda.root"] }
    private var terminal: XCUIElement { app.otherElements["terminal.root"] }
    private var market: XCUIElement { app.otherElements["market.root"] }
    private var vitrin: XCUIElement { app.otherElements["vitrin.root"] }
    private var madalyon: XCUIElement { app.buttons["esc.medallion"] }

    // ① İNİŞ EV Mİ?
    func testEVKokOlarakIniyor() {
        bekle(ev, "EV kökü")
        bekle(madalyon, "ESC madalyonu")
    }

    // ② EV → ODA (matruşkanın ilk halkası)
    func testEVdenOdayaGirilir() {
        bekle(ev, "EV kökü")
        app.buttons["ev.enterRoom"].tap()
        bekle(oda, "ODA — EV'in kapısı açmadı")
    }

    // ③ ODA → TERMİNAL (üst bardaki `TERMINAL ▸`)
    func testOdadanTerminaleDelinir() {
        bekle(ev, "EV kökü")
        app.buttons["ev.enterRoom"].tap()
        bekle(oda, "ODA")
        app.buttons["halka.ileri"].tap()
        bekle(terminal, "TERMİNAL — ODA'nın ileri kapısı açmadı")
    }

    // ④ TERMİNAL → MARKET (TEK KAPI: alttaki CRYPTOMARKET barı)
    func testMarketeYalnizTerminaldenGirilir() {
        bekle(ev, "EV kökü")
        app.buttons["ev.enterRoom"].tap()
        bekle(oda, "ODA")
        app.buttons["halka.ileri"].tap()
        bekle(terminal, "TERMİNAL")
        let kapi = app.buttons["market.kapisi"]
        bekle(kapi, "CRYPTOMARKET kapısı (Terminal'in tek kapısı)")
        kapi.tap()
        bekle(market, "MARKET — Terminal'in tek kapısı açmadı")
    }

    // ⑤ GERİ KATMAN KATMAN (SPEC §2.4 — atlama yok)
    func testGeriKatmanKatmanCikar() {
        bekle(ev, "EV kökü")
        app.buttons["ev.enterRoom"].tap()
        bekle(oda, "ODA")
        app.buttons["halka.ileri"].tap()
        bekle(terminal, "TERMİNAL")
        app.buttons["halka.geri"].tap()
        bekle(oda, "geri: TERMİNAL → ODA")
        app.buttons["halka.geri"].tap()
        bekle(ev, "geri: ODA → EV")
    }

    // ⑥ TEK TUŞ — EV ↔ VİTRİN
    func testMadalyonVitrineCevirir() {
        bekle(ev, "EV kökü")
        madalyon.tap()
        bekle(vitrin, "VİTRİN — tuş çevirmedi")
        madalyon.tap()
        bekle(ev, "EV — tuş geri çevirmedi")
    }

    // ⑦ TEK TUŞ her ekranda EV'e döner (ESC kuralı)
    func testTekTusHerEkrandanEVeDoner() {
        bekle(ev, "EV kökü")
        app.buttons["ev.enterRoom"].tap()
        bekle(oda, "ODA")
        madalyon.tap()
        bekle(ev, "ESC kuralı: ODA'dan EV'e dönmedi")
    }
}
