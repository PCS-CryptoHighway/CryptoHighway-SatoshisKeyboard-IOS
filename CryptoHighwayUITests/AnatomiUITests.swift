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
        app.launchArguments = ["-uiProbe", "kabuk", "-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn"]
        app.launch()
    }

    private func bekle(_ e: XCUIElement, _ ad: String,
                       file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(e.waitForExistence(timeout: bekleme),
                      "BULUNAMADI: \(ad)", file: file, line: line)
    }

    /// Şerit yüzeyi İZLER (`AltSerit`, `safeAreaInset(.bottom)`; `.id` ile yeniden
    /// kurulmaz — YASAK 14). Madalyonun ETİKETİ yeni yüzeyi yansıtana kadar beklenir
    /// (EV'de hedef 'VİTRİN', odalarda 'EV'). Bu bir "settle" değil, kabuğun yüzeyi
    /// izlediğinin kendisi — düzeltmenin ölçüsü (2026-09-04'e kadar şerit hiç
    /// güncellenmiyordu; bkz. MainTabView `AltSerit` notu).
    private func madalyonEtiketi(_ etiket: String,
                                 file: StaticString = #filePath, line: UInt = #line) {
        let p = NSPredicate(format: "label == %@", etiket)
        let ok = app.buttons.matching(identifier: "esc.medallion").matching(p)
            .firstMatch.waitForExistence(timeout: bekleme)
        XCTAssertTrue(ok, "MADALYON ETİKETİ '\(etiket)' olmadı", file: file, line: line)
        // Etiket değiştiği anda madalyon 3B ÇEVRİLİYOR (`EscMedallion`
        // `.rotation3DEffect` + `.animation(RDLMotion.state)` ≈ 0.14 s). Dönüşün
        // ortasında hit alanı bir çizgiye iner ve dokunuş altındaki sekme
        // çubuğuna kaçar (ölçüldü: ⑦ TERMİNAL'de bitti). Oyuncu bu pencereye
        // yetişemez (yüzeyi kendi dokunuşuyla değiştirdi); alet yetişiyor.
        Thread.sleep(forTimeInterval: 0.35)
    }

    /// 🔴 ÖLÇÜLDÜ (2026-09-04, `GecisPenceresiSondaj` + 6 tam koşu): ODA→TERMİNAL
    /// varışından 0.3 s sonra basılan `halka.geri` KAYIP; 1.0 s SINIRDA
    /// (6 koşunun 2'sinde geçti, 4'ünde kayıp); 2 / 4 s sonra ÇALIŞIYOR
    /// (hittable=true hepsinde; dokunuş öncesi a11y ağacında örten öğe yok).
    /// Mekanizma ölçülmedi (odanın görünme işi / giriş töreni — oda gövdesi
    /// anatomide dokunulmaz). Bu bekleme pencereyi GİZLEMEZ, belgeler:
    /// pencere kapanırsa bu satır kalkar. Kalem: 00-INDEKS 7.x "geçiş penceresi".
    private func gecisPenceresi() { Thread.sleep(forTimeInterval: 2.0) }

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
        gecisPenceresi()
        app.buttons["halka.geri"].tap()
        bekle(oda, "geri: TERMİNAL → ODA")
        gecisPenceresi()
        app.buttons["halka.geri"].tap()
        bekle(ev, "geri: ODA → EV")
    }

    // ⑥ TEK TUŞ — EV ↔ VİTRİN
    func testMadalyonVitrineCevirir() {
        bekle(ev, "EV kökü")
        madalyonEtiketi("VİTRİN")
        madalyon.tap()
        bekle(vitrin, "VİTRİN — tuş çevirmedi")
        madalyonEtiketi("EV")
        madalyon.tap()
        bekle(ev, "EV — tuş geri çevirmedi")
    }

    // ⑦ TEK TUŞ her ekranda EV'e döner (ESC kuralı)
    func testTekTusHerEkrandanEVeDoner() {
        bekle(ev, "EV kökü")
        app.buttons["ev.enterRoom"].tap()
        bekle(oda, "ODA")
        madalyonEtiketi("EV")
        madalyon.tap()
        // 🔴 BEKLENEN KIRMIZI (2026-09-04, ölçüldü — 00-INDEKS 7.x "madalyon ×
        // tap-zone"): ODA'da madalyonun merkezi (≈210,837) LFA'nın TAP/SALDIR
        // tuşunun {167,780}-{253,840} İÇİNDE; oyun alanı `ignoresSafeArea` ve
        // dokunuş yüzeyi UIKit (`LFAMultiTouchSurface`) — hit-test'i o kazanır,
        // madalyon tuşu HİÇ tetiklenmez (iz: `[madalyon-tus]` yok). Tap-zone
        // DONUK; çözüm YERLEŞİM kararı (SKILL). Kusur kapanınca bu blok
        // "beklenmedik geçiş" diye bağırır — o gün kaldırılır.
        XCTExpectFailure("7.x madalyon × LFA tap-zone yerleşim çatışması (ODA)") {
            bekle(ev, "ESC kuralı: ODA'dan EV'e dönmedi")
        }
    }
}
