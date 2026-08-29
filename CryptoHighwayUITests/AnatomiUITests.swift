//
//  AnatomiUITests.swift
//  CryptoHighwayUITests
//
//  🔴 NİYE VAR — USTANIN HÜKMÜ (2026-08-29/30):
//  Anatomi iki kez "oldu" diye teslim edildi ve iki kez ÇALIŞMADI. İkisinde de
//  elimdeki tek kanıt bir EKRAN KARESİYDİ: ekran çiziliyordu, ama hiçbir kapı
//  açılmıyordu — çünkü hiç BASMAMIŞTIM. Kare "çizildi"yi kanıtlar, "çalışıyor"u
//  kanıtlamaz. Bu dosya o farkı kapatır: buradaki her test GERÇEKTEN BASAR.
//
//  Testler `-uiProbe kabuk` ile açılır: oyun kabuğu oturum açmadan doğar
//  (`AppCoordinator.start`). Giriş ekranının arkasında kalan anatomi ölçülemez.
//
//  KAPSANAN KUSUR (bir daha sessizce geri gelmesin diye):
//  Görünen kök `.ev` iken yönlendiricinin `activeTab`i `.main`de kalmıştı;
//  her kapı Terminal'in GÖRÜNMEYEN yığınına itiyordu. Aşağıdaki
//  `testOdayaGirOdayiAcar` tam olarak o kusurun üstüne basar.
//

import XCTest

final class AnatomiUITests: XCTestCase {

    private var app: XCUIApplication!

    /// Cihaz/simülatör yavaşsa ilk kare gecikebilir; bekleme cömert tutulur —
    /// yanlış-kırmızı bir test, kırmızı olmayan bir testten daha zararlıdır.
    private let bekleme: TimeInterval = 25

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uiProbe", "kabuk"]
        app.launch()
    }

    // MARK: - Yardımcılar

    private func bekle(_ e: XCUIElement, _ ad: String,
                       _ sure: TimeInterval? = nil,
                       file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(
            e.waitForExistence(timeout: sure ?? bekleme),
            "BULUNAMADI: \(ad)", file: file, line: line
        )
    }

    private var ev: XCUIElement { app.otherElements["ev.root"] }
    private var oda: XCUIElement { app.otherElements["oda.root"] }
    private var vitrin: XCUIElement { app.otherElements["vitrin.root"] }
    private var terminal: XCUIElement { app.otherElements["terminal.root"] }
    private var madalyon: XCUIElement { app.buttons["esc.medallion"] }
    private var odayaGir: XCUIElement { app.buttons["ev.enterRoom"] }
    private var avatar: XCUIElement { app.buttons["ev.avatar"] }

    // MARK: - ① İNİŞ EV Mİ?

    func testEVKokOlarakIniyor() {
        bekle(ev, "EV kökü")
        bekle(madalyon, "ESC madalyonu")
        XCTAssertTrue(madalyon.isHittable, "Madalyon ekranda ama BASILAMIYOR")
    }

    // MARK: - ② ODAYA GİR GERÇEKTEN ODAYI AÇIYOR MU?
    // Ustanın "hiçbir şey açılmıyor" dediği kusurun tam üstü.

    func testOdayaGirOdayiAcar() {
        bekle(ev, "EV kökü")
        bekle(odayaGir, "ODAYA GİR kapısı")
        odayaGir.tap()
        bekle(oda, "ODA (LFA) — kapı açılmadıysa push GÖRÜNMEYEN yığına gitti")
    }

    // MARK: - ③ TEK TUŞ EV ↔ VİTRİN ÇEVİRİYOR MU?

    func testMadalyonVitrineCevirirVeGeriGetirir() {
        bekle(ev, "EV kökü")
        madalyon.tap()
        bekle(vitrin, "VİTRİN — tuş çevirmedi")
        madalyon.tap()
        bekle(ev, "EV — tuş geri çevirmedi")
    }

    // MARK: - ④ ÇEKMECE ODALARA GÖTÜRÜYOR MU?
    // Sekme çubuğu kalktığı için odaların ana yolu burası.

    func testCekmecedenTerminalAcilir() {
        bekle(ev, "EV kökü")
        bekle(avatar, "Avatar (çekmece kapısı)")
        avatar.tap()

        let satir = app.buttons["menu.itemTerminal"]
        bekle(satir, "Çekmecede Item-Terminal satırı")
        satir.tap()
        bekle(terminal, "TERMİNAL — çekmece satırı hiçbir yere götürmedi")
    }

    // MARK: - ⑤ DŌJŌ KİLİDİ GERÇEKTEN KİLİTLİYOR MU?

    func testDojoKilidiGezinmeyiDurdurur() {
        bekle(ev, "EV kökü")
        madalyon.press(forDuration: 0.9)          // kilitle

        madalyon.tap()                             // kilitliyken bas
        XCTAssertFalse(
            vitrin.waitForExistence(timeout: 3),
            "KİLİT SIZDIRIYOR: kilitliyken tuş yine de VİTRİN'e geçirdi"
        )

        madalyon.press(forDuration: 0.9)          // çöz
        madalyon.tap()
        bekle(vitrin, "Kilit çözüldükten sonra tuş yine çalışmalı")
    }
}
