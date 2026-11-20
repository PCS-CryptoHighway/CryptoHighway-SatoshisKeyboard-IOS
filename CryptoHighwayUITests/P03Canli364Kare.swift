//
//  P03Canli364Kare.swift
//  CryptoHighwayUITests
//
//  sk-orkestra #364 — P03 «Time your entry» CANLI kareleri (fikstür değil). Oyuncunun yolundan:
//  Train › LESSONS › P03 kartının START/CONTINUE'su → oynatıcı; sefer yoksa oynatıcının START'ı GERÇEK sefer açar.
//  Sonra sunucunun kırılım çağrısı (BTC/ETH/SOL, son 20 kapanmış 15m mumun dışına çıkış) beklenir; çağrı kartı
//  (ENTER NOW · WAIT · PASS alt alta) belirdiği an kare + üç tuşun çerçevesi, ardından `SK_SECIM` tuşuna basılır ve
//  seçimi yazılmış BEKLİYOR turu karesi alınır. Kalan sürede PATHS NOT TAKEN (tur sonucu) görünürse o da çekilir.
//  Ortam: `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_BEKLE_SN` (çağrı bekleme, varsayılan 1200) · `SK_SECIM` gir|bekle|gec
//  (varsayılan bekle) · `SK_YALNIZ_DURUM=1` sefer açmaz, tuşa basmaz: o anki ekranı çeker (BEKLİYOR / PATHS karesi).
//  Satır: `=== P03-364 … ===`. Ulaşılamayan adım «ölçülemedi».
//

import XCTest

final class P03Canli364Kare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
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

    private func tus(_ app: XCUIApplication, _ adlar: [String]) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label IN %@", adlar)).firstMatch
    }

    private func metin(_ app: XCUIApplication, _ adlar: [String]) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", adlar)).firstMatch
    }

    func testP03Canli() {
        let dil = env["SK_DIL"] ?? "en"
        let tr = dil == "tr"
        let bekleSn = Int(env["SK_BEKLE_SN"] ?? "") ?? 1200
        let yalnizDurum = env["SK_YALNIZ_DURUM"] == "1"
        let on = "p03-\(dil)"
        let gir = tr ? "HEMEN GİR" : "ENTER NOW", bekle = tr ? "BEKLE" : "WAIT", gec = tr ? "GEÇ" : "PASS"
        let secimAdi: String = {
            switch env["SK_SECIM"] ?? "bekle" { case "gir": return gir; case "gec": return gec; default: return bekle }
        }()
        let paths = tr ? "SEÇMEDİKLERİN" : "PATHS NOT TAKEN"

        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk", "-app_language", dil]
        app.launch()
        sleep(4)
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
        guard train.waitForExistence(timeout: 15) else { kaydet("\(on)-kok"); print("=== P03-364 ölçülemedi: Train sekmesi yok ==="); return }
        train.tap()
        sleep(3)
        let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
        if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
        let baslik = tr ? "Girişini zamanla" : "Time your entry"
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] %@", baslik)).firstMatch
        var n = 0
        while !kart.exists && n < 10 { kaydir(app); sleep(1); n += 1 }
        guard kart.exists else { kaydet("\(on)-liste"); print("=== P03-364 ölçülemedi: P03 kartı yok ==="); return }
        var k = 0
        while kart.frame.minY > app.windows.firstMatch.frame.height * 0.55 && k < 8 { kaydir(app); sleep(1); k += 1 }
        let kartTusu = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT", "CONTINUE", "DEVAM", "DEVAM ET"]))
            .allElementsBoundByIndex
            .filter { $0.frame.minY > kart.frame.minY }.min(by: { $0.frame.minY < $1.frame.minY })
        guard let kartTusu else { kaydet("\(on)-liste"); print("=== P03-364 ölçülemedi: kart tuşu yok ==="); return }
        print("=== P03-364 kart tuşu \(kartTusu.label) ===")
        kartTusu.tap()
        sleep(6)

        if yalnizDurum {
            kaydet("\(on)-durum-1")
            for i in 2...4 { kaydir(app); sleep(2); kaydet("\(on)-durum-\(i)") }
            print("=== P03-364 durum kareleri · paths \(metin(app, [paths]).exists) ===")
            return
        }

        // Sefer yoksa oynatıcının START'ı gerçek sefer açar (fikstür değil).
        let seferTusu = tus(app, ["START", "BAŞLAT"])
        if seferTusu.exists && seferTusu.isHittable {
            seferTusu.tap()
            print("=== P03-364 sefer açıldı (oynatıcı START) ===")
            sleep(6)
        }
        kaydet("\(on)-izleme")
        print("=== P03-364 izleme · \(metin(app, [tr ? "ARALIK KIRILIMI İZLENİYOR" : "WATCHING FOR A RANGE BREAK"]).exists ? "izliyor" : "izleme satırı yok") ===")

        // Çağrı bekleniyor (oynatıcının kendi 15 sn ritmi tazeler; burada yalnız bakılır).
        let girTusu = tus(app, [gir])
        let bas = Date()
        var cagriGeldi = false
        while Date().timeIntervalSince(bas) < Double(bekleSn) {
            if girTusu.exists {
                cagriGeldi = true
                break
            }
            sleep(3)
        }
        guard cagriGeldi else {
            kaydet("\(on)-cagri-yok")
            print("=== P03-364 ölçülemedi: \(bekleSn) sn içinde çağrı gelmedi ===")
            return
        }
        let gecen = Int(Date().timeIntervalSince(bas))
        // Kartı görünür alana getir (tuşlar alt kenarın altındaysa yukarı kaydır), sonra kare.
        let gecTusu = tus(app, [gec]), bekleTusu = tus(app, [bekle])
        var s = 0
        while gecTusu.exists && gecTusu.frame.maxY > app.windows.firstMatch.frame.height * 0.85 && s < 4 { kaydir(app); s += 1 }
        kaydet("\(on)-cagri")
        let w = app.windows.firstMatch.frame.width
        for (ad, t) in [("gir", girTusu), ("bekle", bekleTusu), ("gec", gecTusu)] where t.exists {
            let f = t.frame
            print("=== P03-364 tuş \(ad) «\(t.label)» x=\(Int(f.minX)) y=\(Int(f.minY)) w=\(Int(f.width)) h=\(Int(f.height)) pencere=\(Int(w)) ===")
        }
        print("=== P03-364 çağrı geldi \(gecen) sn ===")
        let sec = tus(app, [secimAdi])
        guard sec.exists, sec.isHittable else { print("=== P03-364 ölçülemedi: \(secimAdi) basılamadı ==="); return }
        sec.tap()
        sleep(5)
        kaydet("\(on)-bekliyor-1")
        kaydir(app); sleep(2)
        kaydet("\(on)-bekliyor-2")
        print("=== P03-364 seçim \(secimAdi) yazıldı ===")

        // Kalan sürede tur sonucu gelirse PATHS NOT TAKEN.
        let pathsMetni = metin(app, [paths])
        while Date().timeIntervalSince(bas) < Double(bekleSn) {
            if pathsMetni.exists {
                kaydet("\(on)-paths")
                print("=== P03-364 PATHS NOT TAKEN çekildi ===")
                return
            }
            sleep(10)
        }
        print("=== P03-364 PATHS NOT TAKEN pencerede gelmedi (5 mum sonra; ayrı kısa kilitle SK_YALNIZ_DURUM=1) ===")
    }
}
