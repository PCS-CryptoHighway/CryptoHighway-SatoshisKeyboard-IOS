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
        app.launchArguments = ["-uiProbe", "kabuk", "-inis", "oda"]
        app.launch()
        XCTAssertTrue(app.otherElements["oda.root"].waitForExistence(timeout: 45), "ODA inmedi")
        Thread.sleep(forTimeInterval: 4)
        let once = app.buttons.count
        // Oyunun kendi tuşlarından biri (benim eklediklerim değil).
        var basildi = false
        for i in 0..<app.buttons.count {
            let b = app.buttons.element(boundBy: i)
            let id = b.identifier
            if id.hasPrefix("halka.") || id.hasPrefix("esc.") || id.hasPrefix("market.") { continue }
            if b.exists && b.isHittable { b.tap(); basildi = true; break }
        }
        XCTAssertTrue(basildi, "oyunun kendi tusu bulunamadi")
        Thread.sleep(forTimeInterval: 5)
        let sonra = app.buttons.count
        print("=== POZITIF KONTROL (ODA): once=\(once) sonra=\(sonra) ===")
        XCTAssertNotEqual(sonra, once, "ALET KÖR: oyunun kendi tuşu da bir şey değiştirmedi")
    }
}
