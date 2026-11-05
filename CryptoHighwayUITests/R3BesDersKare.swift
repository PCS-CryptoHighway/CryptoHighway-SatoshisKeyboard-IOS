//
//  R3BesDersKare.swift
//  CryptoHighwayUITests
//
//  R3 kapanış — beş Train dersinin (P01–P05) oynatıcı karesi, pilotla yan yana kıyas için. Oyuncunun yolundan:
//  Train › LESSONS › kartın START'ı (yalnız oynatıcıyı iter; sefer AÇMAZ). Oynatıcıda HİÇBİR tuşa basılmaz:
//  sefer yoksa tanıtım ekranı, varsa açık tur çekilir. `SK_DIL` en|tr · kare `SK_KARE_DIZIN`
//  (`prod-Pnn-<dil>-1` oynatıcı başı, `-2` bir sayfa aşağı). Bulunamayan ders «ölçülemedi».
//

import XCTest

final class R3BesDersKare: XCTestCase {

    private static let basliklar: [(String, String, String)] = [
        ("P01", "Pick your exits", "Çıkışlarını seç"),
        ("P02", "Pick your risk", "Riskini seç"),
        ("P03", "Time your entry", "Girişini zamanla"),
        ("P04", "Draw zones", "Bölge çiz"),
        ("P05", "Enter or let go", "Gir ya da bırak"),
    ]

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        guard let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
    }

    /// Sayfayı sol 4 pt kenar boşluğundan kaydırır (grafiğe değmez).
    private func kaydir(_ app: XCUIApplication, yukari: Bool = true) {
        let w = app.windows.firstMatch
        let x = 4 / max(1, w.frame.width)
        let a = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: yukari ? 0.80 : 0.20))
        let b = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: yukari ? 0.40 : 0.60))
        a.press(forDuration: 0.05, thenDragTo: b)
    }

    func testBesDers() {
        let env = ProcessInfo.processInfo.environment
        let dil = env["SK_DIL"] ?? "en"
        // S-P04k: `SK_DERSLER` (ör. «P04») yalnız o dersler · `SK_YALNIZ_KART=1` kartın süre satırı karesi, START'a basılmaz.
        let secili = (env["SK_DERSLER"] ?? "").split(separator: ",").map(String.init).filter { !$0.isEmpty }
        for (kod, en, tr) in Self.basliklar where secili.isEmpty || secili.contains(kod) {
            let on = "prod-\(kod)-\(dil)"
            let app = XCUIApplication()
            app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk", "-app_language", dil]
            app.launch()
            sleep(4)
            let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
            guard train.waitForExistence(timeout: 15) else { kaydet("\(on)-kok"); print("=== R3 \(kod) ölçülemedi: Train sekmesi yok ==="); continue }
            train.tap()
            sleep(3)
            let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
            if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
            let baslik = dil == "tr" ? tr : en
            let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] %@", baslik)).firstMatch
            var n = 0
            while !kart.exists && n < 8 { kaydir(app); sleep(1); n += 1 }
            guard kart.exists else { kaydet("\(on)-liste"); print("=== R3 \(kod) ölçülemedi: kart yok ==="); continue }
            var k = 0
            while kart.frame.minY > app.windows.firstMatch.frame.height * 0.55 && k < 8 { kaydir(app); sleep(1); k += 1 }
            if env["SK_YALNIZ_KART"] == "1" {
                kaydet("\(on)-kart")
                print("=== R3 \(kod) kart karesi \(kart.label) ===")
                continue
            }
            let tus = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT", "CONTINUE", "DEVAM", "DEVAM ET"]))
                .allElementsBoundByIndex
                .filter { $0.frame.minY > kart.frame.minY }.min(by: { $0.frame.minY < $1.frame.minY })
            guard let tus else { kaydet("\(on)-liste"); print("=== R3 \(kod) ölçülemedi: kart tuşu yok ==="); continue }
            print("=== R3 \(kod) kart \(kart.label) · tuş \(tus.label) ===")
            tus.tap()
            sleep(8)
            kaydet("\(on)-1")
            kaydir(app)
            sleep(2)
            kaydet("\(on)-2")
            print("=== R3 \(kod) çekildi ===")
        }
    }
}
