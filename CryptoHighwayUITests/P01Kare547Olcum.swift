//
//  P01Kare547Olcum.swift
//  CryptoHighwayUITests
//
//  Brif 547 (R3 I5) — P01 kareleri oyuncunun yolundan: Train › LESSONS › P01 kartı › oynatıcı (büyük canlı fiyat,
//  grafik, 10 tur izi, bilet çubuğu, tuş metni, bekleyen karakter satırı). `SK_DIL` en|tr · `SK_ONIZLEME=1` →
//  DEBUG fikstür önizlemesi (`-sk_547_p01_onizleme`) · `SK_TUR_AC=1` → START ROUND n'e BİR KEZ basar (orkestra
//  onayıyla, yalnız yerel dev DB). Sahte veri canlı modda YOK; bulunamayan öğe «ölçülemedi». Satır
//  `=== P01-547 … ===`; kare `SK_KARE_DIZIN`.
//

import XCTest

final class P01Kare547Olcum: XCTestCase {

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = ad
        ek.lifetime = .keepAlways
        add(ek)
        guard let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
    }

    /// Sayfayı grafiğin DIŞINDAN, sol 4 pt kenar boşluğundan kaydırır (grafiğe değmez).
    private func kaydir(_ app: XCUIApplication, yukari: Bool = true) {
        let w = app.windows.firstMatch
        let x = 4 / max(1, w.frame.width)
        let a = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: yukari ? 0.80 : 0.20))
        let b = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: yukari ? 0.40 : 0.60))
        a.press(forDuration: 0.05, thenDragTo: b)
    }

    func testP01Kareleri() {
        let env = ProcessInfo.processInfo.environment
        let dil = env["SK_DIL"] ?? "en"
        let onizleme = env["SK_ONIZLEME"] == "1"
        let on = "p01-\(dil)\(onizleme ? "-oniz" : "")"
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk", "-app_language", dil]
            + (onizleme ? ["-sk_547_p01_onizleme"] : [])
        app.launch()
        sleep(4)
        // X19: `SK_MISAFIR=1` → temiz simde onboarding'i geçip misafir girer (yalnız ayrık ikinci API'nin DB'si).
        if env["SK_MISAFIR"] == "1" {
            let train0 = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
            let adlar = ["Try it", "I Understand", "Set Out", "Enter as guest — no account", "Skip", "Atla", "Get Started", "Next"]
            var m = 0
            while m < 20 {
                let d = adlar.lazy.map { app.buttons.matching(NSPredicate(format: "label BEGINSWITH[c] %@", $0)).firstMatch }
                    .first { $0.exists && $0.isHittable }
                if let d { kaydet("\(on)-0-giris-\(m)"); d.tap() } else if train0.exists && train0.isHittable { break }
                sleep(3); m += 1
            }
            kaydet("\(on)-0-misafir")
        }
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
        guard train.waitForExistence(timeout: 15) else { kaydet("\(on)-kok"); print("=== P01-547 ölçülemedi: Train sekmesi yok ==="); return }
        train.tap()
        sleep(3)
        let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
        if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
        let baslik = dil == "tr" ? "Çıkışlarını seç" : "Pick your exits"
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] %@", baslik)).firstMatch
        var n = 0
        while !kart.exists && n < 8 { kaydir(app); sleep(1); n += 1 }
        guard kart.exists else { kaydet("\(on)-liste"); print("=== P01-547 ölçülemedi: P01 kartı yok ==="); return }
        let yari = app.windows.firstMatch.frame.height * 0.6
        var k = 0
        while kart.frame.minY > yari && k < 6 { kaydir(app); sleep(1); k += 1 }
        while kart.frame.minY < 120 && k < 10 { kaydir(app, yukari: false); sleep(1); k += 1 }
        let tus = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT", "CONTINUE", "DEVAM", "DEVAM ET"]))
            .allElementsBoundByIndex
            .filter { $0.frame.minY > kart.frame.minY }.min(by: { $0.frame.minY < $1.frame.minY })
        if let tus { tus.tap() } else { kart.tap() }
        sleep(8)
        kaydet("\(on)-1-ust")
        kaydir(app)
        sleep(2)
        kaydet("\(on)-2-kart")
        kaydir(app)
        sleep(2)
        kaydet("\(on)-3-alt")
        if onizleme { return }
        // X19: `SK_SEFER_AC=1` → oynatıcıdaki sefer START'ına BİR KEZ basar (yalnız ayrık ikinci API; WS kapalıysa
        // Server 409 MARKET_OFFLINE döner, sefer açılmaz). Kare: OFFLINE rozeti + cevap satırı.
        if env["SK_SEFER_AC"] == "1" {
            kaydir(app, yukari: false); kaydir(app, yukari: false); sleep(1)
            let sefer = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT"])).firstMatch
            guard sefer.exists else { print("=== P01-547 ölçülemedi: sefer START yok ==="); return }
            print("=== P01-547 sefer START: \(sefer.label) ===")
            sefer.tap()
            sleep(4)
            kaydet("\(on)-x19-offline")
            sleep(6)
            kaydet("\(on)-x19-offline-10sn")
            return
        }
        if env["SK_TUR_AC"] == "1" {
            let bas = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@ OR label ENDSWITH %@", "START ROUND", "BAŞLAT"))
                .firstMatch
            guard bas.exists, bas.isEnabled else { print("=== P01-547 ölçülemedi: START ROUND tuşu yok/kapalı ==="); return }
            print("=== P01-547 tur açılıyor: \(bas.label) ===")
            bas.tap()
            sleep(10)
            kaydet("\(on)-4-acik")
            kaydir(app, yukari: false)
            sleep(2)
            kaydet("\(on)-5-acik-ust")
            sleep(20)
            kaydet("\(on)-6-acik-sure")
        }
        // X17: `SK_KAPANIS_BEKLE=1` → uygulama önde, tur kapanana dek bekler (en çok `SK_BEKLE_SN`, varsayılan 1200). Kapanış = sıradaki
        // START ROUND tuşunun yeniden görünmesi; ses yolu (`gecisiSoyle`) yalnız ön planda tetiklenir.
        if env["SK_KAPANIS_BEKLE"] == "1" {
            let sinir = Int(env["SK_BEKLE_SN"] ?? "") ?? 1200
            let sonraki = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "START ROUND")).firstMatch
            var t = 0
            while !(sonraki.exists && sonraki.isEnabled) && t < sinir { sleep(5); t += 5 }
            guard sonraki.exists else { kaydet("\(on)-7-kapanmadi"); print("=== P01-547 ölçülemedi: tur \(sinir) sn'de kapanmadı ==="); return }
            print("=== P01-547 tur kapandı: +\(t) sn · \(Date()) · sıradaki \(sonraki.label) ===")
            kaydet("\(on)-7-kapandi")
            kaydir(app, yukari: false)
            sleep(1)
            kaydet("\(on)-8-kapandi-ust")
            kaydir(app)
            kaydir(app)
            sleep(1)
            kaydet("\(on)-9-kapandi-alt")
        }
    }
}
