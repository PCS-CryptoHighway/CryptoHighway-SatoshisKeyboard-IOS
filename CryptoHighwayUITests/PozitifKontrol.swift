//
//  PozitifKontrol.swift — ALETİN KENDİSİNİ SINAR.
//
//  Bir test takımı, ÇALIŞAN bir etkileşimi yakalayabildiğini kanıtlamadan
//  "çalışmıyor" hükmü veremez. Bu dosya o kanıtı üretir: OYUNUN KENDİ
//  ekranına (ODA) inip OYUNUN KENDİ tuşuna basar.
//  Geçerse: alet çalışan dokunuşu görüyor → anatomi testlerinin kırmızısı GERÇEK.
//  Düşerse: alet kör → hiçbir kırmızı kanıt sayılmaz.
//
import XCTest

final class PozitifKontrol: XCTestCase {
    func testOyununKendiTusuCalisiyor() {
        let app = XCUIApplication()
        app.launchArguments = ["-uiProbe", "kabuk", "-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn", "-inis", "oda"]
        app.launch()
        XCTAssertTrue(app.otherElements["oda.root"].waitForExistence(timeout: 45), "ODA inmedi")
        Thread.sleep(forTimeInterval: 4)
        let once = app.buttons.count
        // Oyunun kendi tuşu, BİLİNEN etkiyle (2026-09-04): ODA'nın "LFA el
        // kitabı" tuşu bir sayfa açar → tuş sayısı değişir. Önceki hâli
        // "ilk dokunulabilir tuş"a basıyordu; hangi tuş olduğu oturumdan
        // oturuma değişiyor, etkisi de (m0: 16→24 · e3: 16→16) — alet
        // kendi kararsızlığını "kör" diye raporluyordu.
        let kitap = app.buttons["text.book.closed"]
        XCTAssertTrue(kitap.waitForExistence(timeout: 10), "oyunun kendi tusu (LFA el kitabi) bulunamadi")
        kitap.tap()
        Thread.sleep(forTimeInterval: 5)
        let sonra = app.buttons.count
        print("=== POZITIF KONTROL (ODA): once=\(once) sonra=\(sonra) ===")
        XCTAssertNotEqual(sonra, once, "ALET KÖR: oyunun kendi tuşu da bir şey değiştirmedi")
    }
}
