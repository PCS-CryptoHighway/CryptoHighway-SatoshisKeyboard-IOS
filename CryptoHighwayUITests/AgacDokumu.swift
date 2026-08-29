import XCTest

final class AgacDokumu: XCTestCase {
    func testKaydirmaCalisiyorMu() {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.otherElements["ev.root"].waitForExistence(timeout: 40))
        let d = { app.otherElements["debug.state"].label }
        print("=== ONCE: \(d()) ===")

        app.swipeLeft()
        Thread.sleep(forTimeInterval: 3)
        print("=== SWIPE SOLA SONRASI: \(d()) ===")

        // kart üstüne doğrudan koordinat dokunuşu (combo başlatmalı)
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.52)).tap()
        Thread.sleep(forTimeInterval: 3)
        print("=== KART KOORDINAT SONRASI: \(d()) ===")

        // madalyon koordinatı
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.918)).tap()
        Thread.sleep(forTimeInterval: 3)
        print("=== MADALYON KOORDINAT SONRASI: \(d()) ===")
    }
}
