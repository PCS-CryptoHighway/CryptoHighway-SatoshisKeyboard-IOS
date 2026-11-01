//
//  P01Faz547bOlcum.swift
//  CryptoHighwayUITests
//
//  547-b — P01 açık tur dairesi ile oynatıcı LIVE rozetinin AYNI fazda attığının kanıtı. Oyuncunun yolundan:
//  Train › LESSONS › P01 kartı › oynatıcı. `SK_DIL` en|tr · `SK_TUR_AC=1` → START ROUND n'e BİR KEZ basar
//  (orkestra onayıyla, yalnız yerel dev DB). Sonra `SK_FAZ_KARE` (vars. 12) kare çeker; kare adları ve
//  zaman damgası `=== FAZ … ===`, rozet ve iz çerçeveleri `=== CERCEVE … ===` satırıyla (piksel okuması
//  `tools/perf/faz_parlaklik_547b.swift`). Bulunamayan öğe «ölçülemedi». Kare `SK_KARE_DIZIN`.
//

import XCTest

final class P01Faz547bOlcum: XCTestCase {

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

    func testFaz() {
        let env = ProcessInfo.processInfo.environment
        let dil = env["SK_DIL"] ?? "en"
        let on = "faz-\(dil)"
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk", "-app_language", dil]
        app.launch()
        sleep(4)
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
        guard train.waitForExistence(timeout: 15) else { kaydet("\(on)-kok"); print("=== FAZ ölçülemedi: Train sekmesi yok ==="); return }
        train.tap()
        sleep(3)
        let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
        if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
        let baslik = dil == "tr" ? "Çıkışlarını seç" : "Pick your exits"
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] %@", baslik)).firstMatch
        var n = 0
        while !kart.exists && n < 8 { kaydir(app); sleep(1); n += 1 }
        guard kart.exists else { kaydet("\(on)-liste"); print("=== FAZ ölçülemedi: P01 kartı yok ==="); return }
        var k = 0
        while kart.frame.minY > app.windows.firstMatch.frame.height * 0.6 && k < 6 { kaydir(app); sleep(1); k += 1 }
        let tus = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT", "CONTINUE", "DEVAM", "DEVAM ET"]))
            .allElementsBoundByIndex
            .filter { $0.frame.minY > kart.frame.minY }.min(by: { $0.frame.minY < $1.frame.minY })
        print("=== FAZ kart \(kart.elementType.rawValue) \(kart.frame) · tus \(tus.map { "\($0.label) \($0.frame)" } ?? "yok") ===")
        if let tus { tus.tap() } else { kart.tap() }
        sleep(8)
        kaydet("\(on)-1-oynatici")
        // `SK_SEFER_AC=1` → sefer yoksa oynatıcının START'ına BİR KEZ basar (orkestra onayıyla, yalnız yerel dev DB).
        if env["SK_SEFER_AC"] == "1" {
            let sefer = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT"])).firstMatch
            if sefer.exists, sefer.isEnabled {
                print("=== FAZ sefer açılıyor: \(sefer.label) ===")
                sefer.tap()
                sleep(8)
                kaydet("\(on)-1b-sefer")
            } else {
                print("=== FAZ sefer START yok/kapalı ===")
            }
        }
        if env["SK_TUR_AC"] == "1" {
            let bas = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@ OR label ENDSWITH %@", "START ROUND", "BAŞLAT"))
                .firstMatch
            if bas.exists, bas.isEnabled {
                print("=== FAZ tur açılıyor: \(bas.label) ===")
                bas.tap()
                sleep(10)
            } else {
                print("=== FAZ START ROUND yok/kapalı (açık tur olabilir) ===")
            }
        }
        kaydet("\(on)-2-acik")
        let rozet = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label IN %@", ["Live prices", "Canlı fiyatlar"])).firstMatch
        let iz = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label MATCHES %@", "(ROUND|TUR) [0-9]+ / [0-9]+"))
            .allElementsBoundByIndex.filter { $0.frame.height < 30 && $0.frame.width > 100 }.first
        guard rozet.exists, let iz else { print("=== FAZ ölçülemedi: rozet \(rozet.exists) · iz \(iz != nil) ==="); return }
        let r = rozet.frame, i = iz.frame
        print("=== CERCEVE rozet \(r.minX) \(r.minY) \(r.width) \(r.height) · iz \(i.minX) \(i.minY) \(i.width) \(i.height) · \(iz.label) ===")
        let adet = Int(env["SK_FAZ_KARE"] ?? "") ?? 12
        // Rozet ile iz 725 pt arayla durur; aynı karede ikisi birden görünmez. Faz kanıtı iki settir:
        // A (iz görünür) ve B (sayfa başı, rozet görünür); damga MUTLAK duvar saati
        // (`timeIntervalSinceReferenceDate`, fabrikanın faz kaynağı), beklenen faz `(t − 0,75P) mod P`.
        func set(_ ad: String) {
            for j in 0..<adet {
                let t1 = Date().timeIntervalSinceReferenceDate
                let ss = XCUIScreen.main.screenshot()
                let t2 = Date().timeIntervalSinceReferenceDate
                if let dizin = env["SK_KARE_DIZIN"] {
                    try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent(String(format: "\(on)-\(ad)-%02d.png", j)))
                }
                print(String(format: "=== FAZ \(ad) %02d T1=%.3f T2=%.3f ===", j, t1, t2))
                usleep(120_000)
            }
        }
        var u = 0
        while iz.frame.minY > 650 && u < 6 { kaydir(app); sleep(1); u += 1 }
        let i2 = iz.frame
        print("=== CERCEVE-A iz \(i2.minX) \(i2.minY) \(i2.width) \(i2.height) ===")
        set("A")
        var m = 0
        while rozet.frame.minY < 120 && m < 6 { kaydir(app, yukari: false); sleep(1); m += 1 }
        let r2 = rozet.frame
        print("=== CERCEVE-B rozet \(r2.minX) \(r2.minY) \(r2.width) \(r2.height) ===")
        set("B")
    }
}
