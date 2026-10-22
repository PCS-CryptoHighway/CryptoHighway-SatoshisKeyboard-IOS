//
//  Baslik403KareOlcum.swift
//  CryptoHighwayUITests
//
//  BAŞLIK 403 — KARAR 122 iOS dilimi: Classic üst çubuğun ZİNCİR BAŞLIĞI.
//  TR'de eşleşme anahtarı çevrilmiş başlıktan üretildiği için LFA Teçhizatı,
//  Crypto Teçhizatı ve coin detayında zincir düşüyordu. Bu ölçüm kareyi alır
//  ve ekranda "LFA" ile başlayan başlık etiketini basar; hüküm kareye bakan
//  kurar (önce/sonra aynı test). Sahte veri YOK; kare `SK_KARE_DIZIN`e
//  `classic-<dil>-<ekran>.png`.
//

import XCTest

final class Baslik403KareOlcum: XCTestCase {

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

    /// `rota == nil` → probe yok, açılış ekranı (Terminal).
    private func olc(_ dil: String, _ ad: String, _ rota: String?) {
        let app = XCUIApplication()
        var a = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                 "-noAchievementPop", "-app_language", dil]
        if let rota { a += ["-uiProbe", rota] }
        app.launchArguments = a
        app.launch()
        // Başlık yüklenmesini bekle: etiketinde "LFA" geçen ilk öğe.
        let yuklem = NSPredicate(format: "label BEGINSWITH[c] %@", "LFA")
        let oge = app.descendants(matching: .any).matching(yuklem).firstMatch
        let var_ = oge.waitForExistence(timeout: 20)
        sleep(2)
        kaydet("classic-\(dil)-\(ad)")
        let etiketler = app.descendants(matching: .any).matching(yuklem).allElementsBoundByIndex
            .prefix(4).map(\.label)
        print("=== BASLIK403 \(dil) \(ad): \(var_ ? "LFA-etiket \(etiketler)" : "LFA ile başlayan etiket YOK") ===")
        app.terminate()
    }

    private let ekranlar: [(String, String?)] = [
        ("terminal", nil), ("equip", "equip"), ("forge", "forge"),
        ("cryptoequip", "cryptoequip"), ("coinbtc", "coinbtc"),
    ]

    func testEN() { for (ad, rota) in ekranlar { olc("en", ad, rota) } }
    func testTR() { for (ad, rota) in ekranlar { olc("tr", ad, rota) } }
}
