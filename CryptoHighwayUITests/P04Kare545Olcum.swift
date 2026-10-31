//
//  P04Kare545Olcum.swift
//  CryptoHighwayUITests
//
//  Brif 545 (R3 I3 · KARAR 143) — P04 kareleri oyuncunun yolundan: Train › LESSONS › P04 START/aç › grafik + bant,
//  liste, K3 odak, döndürme (bant hizası, K1). `SK_DIL` en|tr · `SK_ONIZLEME=1` → DEBUG fikstür önizlemesi
//  (`-sk_545_onizleme`: 6 sn'de bir değme olayı → tost + vuruş, 0,4 sn aralıklı kare serisi). Sahte veri canlı modda YOK; bulunamayan
//  öğe «ölçülemedi». Satır: `=== P04-545 … ===`; kare `SK_KARE_DIZIN`.
//

import XCTest

final class P04Kare545Olcum: XCTestCase {

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = ad
        ek.lifetime = .keepAlways
        add(ek)
        guard let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
    }

    /// Sayfayı grafiğin DIŞINDAN kaydırır: grafik P04'te çizim yüzeyidir, üstünde sürükleme `POST /tur` atar (ilk
    /// koşu 19:33: 3 istek, 400 TUR_DOLU). Sürükleme ekranın sol 4 pt'lik kenar boşluğundan (oynatıcının 12 pt iç
    /// boşluğu, grafik dışı) yapılır — dikey her konumda grafiğe değmez.
    private func kaydir(_ app: XCUIApplication, yukari: Bool = true) {
        let w = app.windows.firstMatch
        let x = 4 / max(1, w.frame.width)
        let a = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: yukari ? 0.80 : 0.20))
        let b = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: yukari ? 0.40 : 0.60))
        a.press(forDuration: 0.05, thenDragTo: b)
    }

    func testP04Kareleri() {
        let env = ProcessInfo.processInfo.environment
        let dil = env["SK_DIL"] ?? "en"
        let onizleme = env["SK_ONIZLEME"] == "1"
        // `SK_KIP` kilit|bos → DEBUG `-sk_545_kilit` (OFFLINE örtüsü) · `-sk_545_bos` (boş liste); yalnız kare.
        let kip = env["SK_KIP"] ?? ""
        let on = "p04-\(dil)\(onizleme ? "-oniz" : "")\(kip.isEmpty ? "" : "-" + kip)"
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk", "-app_language", dil,
                               "-sk_545_kopru_olcum"] + (onizleme ? ["-sk_545_onizleme"] : [])
            + (kip.isEmpty ? [] : ["-sk_545_\(kip)"])
        app.launch()
        sleep(4)
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
        guard train.waitForExistence(timeout: 15) else { kaydet("\(on)-kok"); print("=== P04-545 ölçülemedi: Train sekmesi yok ==="); return }
        train.tap()
        sleep(3)
        let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
        if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
        let baslik = dil == "tr" ? "Bölge çiz" : "Draw zones"
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", baslik)).firstMatch
        var n = 0
        while !kart.exists && n < 8 { kaydir(app); sleep(1); n += 1 }
        guard kart.exists else { kaydet("\(on)-liste"); print("=== P04-545 ölçülemedi: P04 kartı yok ==="); return }
        let yari = app.windows.firstMatch.frame.height * 0.6
        var k = 0
        while kart.frame.minY > yari && k < 6 { kaydir(app); sleep(1); k += 1 }
        let tus = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT"])).allElementsBoundByIndex
            .filter { $0.frame.minY > kart.frame.minY }.min(by: { $0.frame.minY < $1.frame.minY })
        if let tus { tus.tap() } else { kart.tap() }
        sleep(onizleme ? 5 : 8)
        kaydet("\(on)-1-grafik")
        if kip == "karne" {
            // K4 fikstür kartı odak kartının altında: iki kaydırmada ekranın ortasına gelir.
            for i in 1...4 { kaydir(app); sleep(1); kaydet("\(on)-\(i)") }
            return
        }
        if !kip.isEmpty {
            kaydet("\(on)-1")
            kaydir(app)
            sleep(1)
            kaydet("\(on)-2")
            kaydir(app)
            sleep(1)
            kaydet("\(on)-3")
            return
        }
        if onizleme {
            // Fikstür: R2 6 sn'de bir bekliyor ↔ değdi; her «değdi» bir tost (4,5 sn) + vuruş (1,2 s × 2) üretir. Grafik
            // (tost grafiğin üstünde) + odak kartı aynı ekranda olsun diye tek kaydırma, sonra 0,4 sn aralıkla 36 kare.
            kaydir(app)
            sleep(1)
            for i in 0..<36 {
                kaydet("\(on)-seri-\(String(format: "%02d", i))")
                usleep(400_000)
            }
            // `SK_KISA=1` (kısa pencere, 545 d1): yalnız grafik + tost serisi.
            if env["SK_KISA"] == "1" { return }
            kaydir(app)
            sleep(1)
            for i in 0..<20 {
                kaydet("\(on)-liste-\(String(format: "%02d", i))")
                usleep(400_000)
            }
            return
        }
        kaydir(app)
        sleep(2)
        kaydet("\(on)-2-odak")
        kaydir(app)
        sleep(2)
        kaydet("\(on)-3-liste")
        kaydir(app, yukari: false)
        kaydir(app, yukari: false)
        sleep(2)
        XCUIDevice.shared.orientation = .landscapeLeft
        sleep(4)
        kaydet("\(on)-4-yatay")
        XCUIDevice.shared.orientation = .portrait
        sleep(4)
        kaydet("\(on)-5-dikey")
        // K1 köprü ölçümü süresi: grafik ekranda 30 sn (konsol satırı `SK545-KOPRU`).
        sleep(30)
        kaydet("\(on)-6-son")
    }
}
