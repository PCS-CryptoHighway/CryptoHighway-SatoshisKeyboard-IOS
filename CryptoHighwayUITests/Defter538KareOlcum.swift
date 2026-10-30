//
//  Defter538KareOlcum.swift
//  CryptoHighwayUITests
//
//  DEFTER 538 — Train defter kartı kırpılması (Blok 538), oyuncunun yolundan, EN + TR:
//  Train › ders kartı (`SK_DERS`, ör. P03) › oynatıcı › aşağı kaydır › «LEDGER».
//  Ölçüm (pt, XCUI çerçeveleri): kart çizgisi erişilebilirlik ağacında yok → iki boşluk:
//   · üst: «LEDGER» başlığının üstü − START A NEW CAMPAIGN tuşunun altı (beklenen ≥ 12 + 12 = 24:
//     yığın aralığı + kart iç boşluğu; 10-30 kırpık karede ~11)
//   · alt: alt bilgi «Education · VIRTUAL $ …» üstü − defterin son satırının altı (beklenen ≥ 24)
//  Sahte veri YOK: gerçek DB seferi (sim klonunun test hesabı). Bulunamayan öğe «ölçülemedi».
//  Kare `SK_KARE_DIZIN` (runner ortamı) dizinine `<dil>-<ad>.png`; ölçüm `=== DEFTER538 …` satırı.
//

import XCTest

final class Defter538KareOlcum: XCTestCase {

    private func kaydet(_ ad: String, _ dil: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(ad).png"))
        }
    }

    private func agac(_ app: XCUIApplication, _ ad: String, _ dil: String) {
        guard let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] else { return }
        try? app.debugDescription.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(ad).txt"),
                                        atomically: true, encoding: .utf8)
    }

    private func oge(_ app: XCUIApplication, _ yuklem: String, _ arg: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: yuklem, arg)).firstMatch
    }

    private func olc(_ dil: String) {
        let ders = ProcessInfo.processInfo.environment["SK_DERS"] ?? "P03"
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                               "-sk_kabuk", "sk", "-app_language", dil]
        app.launch()
        sleep(4)
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train", "Eğitim", "Antrenman"])).firstMatch
        guard train.waitForExistence(timeout: 15) else {
            agac(app, "acilis", dil); kaydet("acilis", dil)
            print("=== DEFTER538 \(dil) ölçülemedi: Train sekmesi yok ==="); return
        }
        train.tap()
        sleep(3)
        agac(app, "train", dil)
        kaydet("train", dil)
        // Üst ray › LESSONS/DERSLER (soldaki LESSONS/DŌJŌ anahtarından sonra gelen, ikinci eşleşme).
        let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
        if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
        agac(app, "dersler", dil)
        kaydet("dersler", dil)
        // Ders kartı: etiketi dersin başlığını taşıyan ilk öğe (Server `dersler/<id>.json` › metin.<dil>.baslik).
        let baslikMetni = ProcessInfo.processInfo.environment[dil == "tr" ? "SK_DERS_TR" : "SK_DERS_EN"] ?? ders
        let kart = oge(app, "label CONTAINS %@", baslikMetni)
        var adim = 0
        while !kart.isHittable && adim < 8 { app.swipeUp(); adim += 1 }
        guard kart.exists else {
            print("=== DEFTER538 \(dil) ölçülemedi: \(ders) kartı yok ==="); return
        }
        // Kartın START'ı (SKDersListesi: oynatıcıyı iter, sefer açmaz) — başlıkla aynı kartta, başlığın altındaki ilk tuş.
        let tuslar = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT"])).allElementsBoundByIndex
        guard let basla = tuslar.filter({ $0.frame.minY > kart.frame.minY }).min(by: { $0.frame.minY < $1.frame.minY }),
              basla.frame.minY - kart.frame.minY < 120 else {
            print("=== DEFTER538 \(dil) ölçülemedi: \(ders) kartının START'ı yok ==="); return
        }
        basla.tap()
        sleep(5)
        agac(app, "oynatici", dil)
        kaydet("oynatici-1", dil)
        let baslik = oge(app, "label IN %@", "LEDGER")
        let baslikTr = oge(app, "label IN %@", "DEFTER")
        var b = baslik
        adim = 0
        while adim < 12 {
            b = baslik.exists ? baslik : baslikTr
            if b.exists && b.frame.minY < app.frame.height * 0.35 { break }
            app.swipeUp(velocity: .slow)
            adim += 1
            sleep(1)
        }
        sleep(2)
        kaydet("defter-ust", dil)
        agac(app, "defter", dil)
        guard b.exists else { print("=== DEFTER538 \(dil) ölçülemedi: LEDGER/DEFTER başlığı yok ==="); return }
        let tus = app.buttons.matching(NSPredicate(format: "label IN %@",
                                                   ["START A NEW CAMPAIGN", "YENİ SEFER BAŞLAT"])).firstMatch
        let ust = tus.exists ? String(format: "%.1f", b.frame.minY - tus.frame.maxY) : "ölçülemedi (tuş yok)"
        // Alt: sona kadar kaydır.
        for _ in 0..<6 { app.swipeUp(velocity: .slow); sleep(1) }
        sleep(2)
        kaydet("defter-alt", dil)
        agac(app, "defter-alt", dil)
        let alt = oge(app, "label BEGINSWITH %@", dil == "tr" ? "Eğitim" : "Education")
        // Son satır: alt bilginin üstündeki en alttaki metin (defterin ROUND 1 dolum satırı).
        var sonAlt: CGFloat = -1
        var sonEtiket = ""
        if alt.exists {
            for e in app.staticTexts.allElementsBoundByIndex where e.frame.maxY < alt.frame.minY && e.frame.maxY > sonAlt {
                sonAlt = e.frame.maxY; sonEtiket = e.label
            }
        }
        let altBosluk = (alt.exists && sonAlt > 0) ? String(format: "%.1f", alt.frame.minY - sonAlt) : "ölçülemedi"
        print("=== DEFTER538 \(dil) \(ders): üst boşluk \(ust) pt · alt boşluk \(altBosluk) pt (son satır «\(sonEtiket)») · ekran \(Int(app.frame.width)) pt ===")
    }

    func testDefterEN() { olc("en") }
    func testDefterTR() { olc("tr") }
}
