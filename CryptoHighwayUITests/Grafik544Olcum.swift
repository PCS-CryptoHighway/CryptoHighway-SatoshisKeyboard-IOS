//
//  Grafik544Olcum.swift
//  CryptoHighwayUITests
//
//  GRAFİK 544 — R3 I2 (KARAR 142) Train grafiği, oyuncunun yolundan, EN + TR:
//  Train › DERSLER › ders kartı (`SK_DERS_EN` / `SK_DERS_TR`) › START › oynatıcı. Grafik ekranın üstünde:
//  kare `-0`, sonra grafik EKRANDA kalarak `SK_BEKLE` sn (varsayılan 40) canlı tik — Time Profiler bu
//  pencerede bağlanır (`=== GRAFIK544 bekleme …` satırı işarettir) — sonra kare `-1`.
//  Taban (a6812ae1, 1m alan) ile yeni (ders aralığında mum) AYNI test, aynı sim, aynı ekran.
//  Sahte veri YOK: gerçek DB seferi (sim klonunun test hesabı). Bulunamayan öğe «ölçülemedi».
//

import XCTest

final class Grafik544Olcum: XCTestCase {

    private func kaydet(_ app: XCUIApplication, _ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = ad
        ek.lifetime = .keepAlways
        add(ek)
        guard let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
        try? app.debugDescription.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).txt"),
                                        atomically: true, encoding: .utf8)
    }

    private func kos(_ dil: String) {
        let ortam = ProcessInfo.processInfo.environment
        let ders = ortam["SK_DERS"] ?? "P01"
        let etiket = ortam["SK_ETIKET"] ?? "yeni"
        let ad = "\(etiket)-\(dil)-\(ders)"
        let baslikMetni = ortam[dil == "tr" ? "SK_DERS_TR" : "SK_DERS_EN"] ?? ders
        let bekle = UInt32(ortam["SK_BEKLE"] ?? "40") ?? 40
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                               "-sk_kabuk", "sk", "-app_language", dil]
        // 544-d1 (orkestra): P03 DEBUG fikstür önizlemesi — yalnız `SK_FIKSTUR` verilirse.
        if let fk = ortam["SK_FIKSTUR"] { app.launchEnvironment["SK_544_FIKSTUR"] = fk }
        app.launch()
        sleep(4)
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train", "Eğitim", "Antrenman"])).firstMatch
        guard train.waitForExistence(timeout: 15) else {
            kaydet(app, "\(ad)-acilis"); print("=== GRAFIK544 \(ad) ölçülemedi: Train sekmesi yok ==="); return
        }
        train.tap()
        sleep(3)
        let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
        if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", baslikMetni)).firstMatch
        var n = 0
        while !kart.isHittable && n < 10 { app.swipeUp(); n += 1 }
        guard kart.exists else { kaydet(app, "\(ad)-liste"); print("=== GRAFIK544 \(ad) ölçülemedi: kart yok ==="); return }
        let tuslar = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT"])).allElementsBoundByIndex
        guard let basla = tuslar.filter({ $0.frame.minY > kart.frame.minY }).min(by: { $0.frame.minY < $1.frame.minY }),
              basla.frame.minY - kart.frame.minY < 120 else {
            kaydet(app, "\(ad)-liste"); print("=== GRAFIK544 \(ad) ölçülemedi: START yok ==="); return
        }
        basla.tap()
        sleep(8)
        // `SK_YENI_SEFER=1` (orkestra 938ef051 onayı, 10-31): biten seferde oyuncunun kendi tuşu
        // START A NEW CAMPAIGN — yalnız bu klonun test hesabı, yerel dev API. Grafik yalnız açık seferde çizilir.
        if ortam["SK_YENI_SEFER"] == "1" {
            let yeni = app.buttons.matching(NSPredicate(format: "label IN %@", ["START A NEW CAMPAIGN", "YENİ SEFER BAŞLAT"])).firstMatch
            var k = 0
            while !yeni.isHittable && k < 20 { app.swipeUp(); k += 1 }
            if yeni.isHittable {
                yeni.tap()
                print("=== GRAFIK544 \(ad) yeni sefer tuşuna basıldı ===")
                sleep(8)
            } else {
                print("=== GRAFIK544 \(ad) yeni sefer tuşu yok ===")
            }
            for _ in 0..<20 { app.swipeDown() }
            sleep(4)
        }
        // `SK_GRAFIGE=1`: grafik (web görünümü) ekranın içine gelene dek kısa sürükleme — ölçüm
        // penceresinde grafik EKRANDA olsun (P04 ⓘ uzun, grafik ilk karede katın altında kalır).
        if ortam["SK_GRAFIGE"] == "1" {
            let alt = app.frame.maxY - 140
            for _ in 0..<14 {
                let g = app.webViews.allElementsBoundByIndex.filter { $0.frame.height > 150 }
                if let w = g.first, w.frame.minY > 60, w.frame.maxY < alt { break }
                let bas = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.7))
                bas.press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)))
                sleep(1)
            }
            sleep(3)
        }
        kaydet(app, "\(ad)-0")
        // Yığında tek WKWebView kuralı (M3-MIMARI §6): ekrandaki web görünümü sayısı.
        print("=== GRAFIK544 \(ad) WKWebView \(app.webViews.count) ===")
        print("=== GRAFIK544 \(ad) bekleme başladı \(bekle) sn ===")
        sleep(bekle)
        print("=== GRAFIK544 \(ad) bekleme bitti ===")
        kaydet(app, "\(ad)-1")
    }

    func testGrafikEN() { kos("en") }
    func testGrafikTR() { kos("tr") }

    /// 544-d1 (orkestra onayı): Terminal emir formunda TP/SL ÖNİZLEMESİ — yalnız alana yazılır, emir
    /// gönderilmez, pozisyon açılmaz. Değerler `SK_TP` / `SK_SL` (betik canlı fiyattan verir).
    /// Kare `<etiket>-<dil>-terminal-0` (yazmadan önce) ve `-1` (önizleme çizgileriyle).
    private func terminal(_ dil: String) {
        let ortam = ProcessInfo.processInfo.environment
        let ad = "\(ortam["SK_ETIKET"] ?? "yeni")-\(dil)-terminal"
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                               "-sk_kabuk", "sk", "-app_language", dil]
        app.launch()
        sleep(4)
        let fun = app.buttons.matching(NSPredicate(format: "label IN %@", ["Fun", "Eğlence"])).firstMatch
        if fun.waitForExistence(timeout: 15) { fun.tap() }
        sleep(10)
        kaydet(app, "\(ad)-0")
        let yer = dil == "tr" ? "fiyat" : "price"
        // 544-b d1: alan yüzen sekme çubuğunun ALTINDA «hittable» görünür ama dokunuş çubuğa gider
        // (00:21 koşusu: SIGNAL şeridi formu ~80 pt itti, TP dokunuşu sekmeyi açtı). Alan çubuğun üstüne
        // gelene dek kaydırılır; sorgu her turda tazelenir.
        let ilkAlan = app.textFields.matching(NSPredicate(format: "placeholderValue == %@", yer)).firstMatch
        let ust = app.windows.firstMatch.frame.height - 220
        var n = 0
        while (!ilkAlan.exists || !ilkAlan.isHittable || ilkAlan.frame.maxY > ust) && n < 12 {
            app.swipeUp(velocity: .slow); n += 1
        }
        let a2 = app.textFields.matching(NSPredicate(format: "placeholderValue == %@", yer)).allElementsBoundByIndex
        guard a2.count >= 2, let tp = ortam["SK_TP"], let sl = ortam["SK_SL"] else {
            print("=== GRAFIK544 \(ad) ölçülemedi: TP/SL alanı \(a2.count) ==="); return
        }
        a2[0].tap(); a2[0].typeText(tp)
        a2[1].tap(); a2[1].typeText(sl)
        print("=== GRAFIK544 \(ad) TP \(tp) SL \(sl) yazıldı (gönderilmedi) ===")
        // Klavye kareyi örtmesin: kendi «DONE / BİTTİ» tuşu (gönder değil).
        let bitti = app.buttons.matching(NSPredicate(format: "label IN %@", ["DONE", "Done", "BİTTİ", "Bitti", "TAMAM", "Tamam"])).firstMatch
        if bitti.exists { bitti.tap() }
        for _ in 0..<12 {
            let g = app.webViews.allElementsBoundByIndex.filter { $0.frame.height > 150 }
            if let w = g.first, w.frame.minY > 60 { break }
            app.swipeDown(velocity: .slow)
        }
        sleep(5)
        kaydet(app, "\(ad)-1")
        // 544-b d1 (denetim K1): form doluyken pazar değişir (`SK_PAZAR`, ör. ETHEREUM) — form gönderilmez;
        // kare `-2`: yeni pazarın grafiği eski pazarın TP/SL'siyle ezilmemeli.
        if let pazar = ortam["SK_PAZAR"] {
            let kartP = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", pazar)).firstMatch
            var k = 0
            while !kartP.isHittable && k < 10 { app.swipeDown(velocity: .slow); k += 1 }
            guard kartP.isHittable else { print("=== GRAFIK544 \(ad) ölçülemedi: \(pazar) kartı yok ==="); return }
            kartP.tap()
            print("=== GRAFIK544 \(ad) pazar \(pazar) seçildi (form gönderilmedi) ===")
            sleep(8)
            for _ in 0..<12 {
                let g = app.webViews.allElementsBoundByIndex.filter { $0.frame.height > 150 }
                if let w = g.first, w.frame.minY > 60 { break }
                app.swipeDown(velocity: .slow)
            }
            sleep(3)
            kaydet(app, "\(ad)-2")
        }
        // 544-b perf: `SK_BEKLE` verilirse çizgiler ekrandayken bekler — Time Profiler bu pencerede bağlanır.
        guard let b = ortam["SK_BEKLE"].flatMap({ UInt32($0) }) else { return }
        print("=== GRAFIK544 \(ad) bekleme başladı \(b) sn ===")
        sleep(b)
        print("=== GRAFIK544 \(ad) bekleme bitti ===")
    }

    func testTerminalEN() { terminal("en") }
    func testTerminalTR() { terminal("tr") }

    /// 544-b (orkestra onayı, 10-31): P04 bölge karesi. Sayfa grafiğin DIŞINDAN kaydırılır (sol 4 pt kenar —
    /// grafik P04'te çizim yüzeyidir, üstündeki her sürükleme bir bölge yazar). `SK_YENI_SEFER=1` biten seferde
    /// oyuncunun tuşu; `SK_CIZ=1` grafiğin içinde TEK sürükleme = tek bölge. Ötekiler yalnız bakar.
    private func p04(_ dil: String) {
        let ortam = ProcessInfo.processInfo.environment
        let ad = "\(ortam["SK_ETIKET"] ?? "yeni")-\(dil)-P04b"
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                               "-sk_kabuk", "sk", "-app_language", dil]
        app.launch()
        sleep(4)
        func kaydir(yukari: Bool = true) {
            let w = app.windows.firstMatch
            let x = 4 / max(1, w.frame.width)
            w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: yukari ? 0.75 : 0.35))
                .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: yukari ? 0.45 : 0.65)))
            sleep(1)
        }
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
        guard train.waitForExistence(timeout: 15) else { kaydet(app, "\(ad)-kok"); print("=== GRAFIK544 \(ad) ölçülemedi: Train yok ==="); return }
        train.tap()
        sleep(3)
        let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
        if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", dil == "tr" ? "Bölge çiz" : "Draw zones")).firstMatch
        var n = 0
        while (!kart.exists || kart.frame.minY > app.windows.firstMatch.frame.height * 0.6) && n < 10 { kaydir(); n += 1 }
        guard kart.exists else { kaydet(app, "\(ad)-liste"); print("=== GRAFIK544 \(ad) ölçülemedi: P04 kartı yok ==="); return }
        let tus = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT"])).allElementsBoundByIndex
            .filter { $0.frame.minY > kart.frame.minY }.min(by: { $0.frame.minY < $1.frame.minY })
        if let tus { tus.tap() } else { kart.tap() }
        sleep(8)
        if ortam["SK_YENI_SEFER"] == "1" {
            let yeni = app.buttons.matching(NSPredicate(format: "label IN %@", ["START A NEW CAMPAIGN", "YENİ SEFER BAŞLAT"])).firstMatch
            var k = 0
            while !yeni.isHittable && k < 12 { kaydir(); k += 1 }
            if yeni.isHittable { yeni.tap(); print("=== GRAFIK544 \(ad) yeni sefer tuşuna basıldı ==="); sleep(8) }
            else { print("=== GRAFIK544 \(ad) yeni sefer tuşu yok ===") }
        }
        // Grafik ekranın içine gelsin (yalnız kenardan kaydırma).
        let alt = app.windows.firstMatch.frame.height - 140
        for _ in 0..<16 {
            guard let w = app.webViews.allElementsBoundByIndex.first(where: { $0.frame.height > 150 }) else { kaydir(); continue }
            if w.frame.minY < 60 { kaydir(yukari: false) } else if w.frame.maxY > alt { kaydir() } else { break }
        }
        sleep(3)
        guard let grafik = app.webViews.allElementsBoundByIndex.first(where: { $0.frame.height > 150 }) else {
            kaydet(app, "\(ad)-0"); print("=== GRAFIK544 \(ad) ölçülemedi: grafik yok ==="); return
        }
        kaydet(app, "\(ad)-0")
        if ortam["SK_CIZ"] == "1" {
            grafik.coordinate(withNormalizedOffset: CGVector(dx: 0.45, dy: 0.40))
                .press(forDuration: 0.3, thenDragTo: grafik.coordinate(withNormalizedOffset: CGVector(dx: 0.45, dy: 0.52)))
            print("=== GRAFIK544 \(ad) tek sürükleme yapıldı ===")
            sleep(6)
        }
        kaydet(app, "\(ad)-1")
    }

    func testP04EN() { p04("en") }
    func testP04TR() { p04("tr") }
}
