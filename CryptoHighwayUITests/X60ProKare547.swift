//
//  X60ProKare547.swift
//  CryptoHighwayUITests
//
//  X60 (Reader 2026-11-08) — Classic **Pro** sekmesinin önce/sonra kareleri, oyuncunun yolundan: Classic kabuk
//  (`-sk_kabuk classic`) › `-uiProbe pro` › üst (coin + grafik) › aksiyon paneli (Short · Action · Long) ve altı
//  (şeritler + Positions/Open Orders/History + boş liste) › sayfa sonu › Long sheet (yalnız açılır, emir YOK).
//  `SK_DIL` en|tr · `SK_ON` dosya öneki · kare `SK_KARE_DIZIN`.
//  `SK_375=1` → `-x60_375` (DEBUG): Pro kökü 375 pt genişlik + SE ölçeği, aynı oturum (yeni uid YOK).
//  Hesapsız sim'de kök görünmezse «ölçülemedi» satırı basar; sahte veri yok.
//

import XCTest

final class X60ProKare547: XCTestCase {

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = ad
        ek.lifetime = .keepAlways
        add(ek)
        guard let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
    }

    /// Sayfayı sol 4 pt kenardan kaydırır (grafiğe ve tuşlara değmez).
    private func kaydir(_ app: XCUIApplication, oran: CGFloat = 0.40) {
        let w = app.windows.firstMatch
        // 375 kipinde içerik ortalı 375 pt; kenar payı içeriğin sol kenarından ölçülür.
        let sol = ProcessInfo.processInfo.environment["SK_375"] == "1" ? max(0, (w.frame.width - 375) / 2) : 0
        let x = (sol + 4) / max(1, w.frame.width)
        // oran > 0 aşağı (içerik yukarı), oran < 0 yukarı (sayfa başına dönüş).
        let bas: CGFloat = oran >= 0 ? 0.80 : 0.25
        let a = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas))
        let b = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas - oran))
        a.press(forDuration: 0.05, thenDragTo: b)
        sleep(1)
    }

    /// Anlatım perdelerini kapatır (disclaimer · coachmark). Para/emir tuşlarına basmaz.
    private func perdeleriKapat(_ app: XCUIApplication) {
        let adlar = ["I Understand", "Anladım", "Got it", "Anlaşıldı", "Skip", "Atla", "Not now", "Şimdi değil"]
        for _ in 0..<8 {
            let d = adlar.lazy.map { app.buttons.matching(NSPredicate(format: "label BEGINSWITH[c] %@", $0)).firstMatch }
                .first { $0.exists && $0.isHittable }
            guard let d else { return }
            d.tap(); sleep(2)
        }
    }

    /// X111 — Classic Pro: (1) boş pozisyon yazısı ilk görünüşte ve sayfa sonunda yüzen kapsüle göre nerede,
    /// (2) Short sheet açılırken ilk 3 sn'de ne çiziliyor (15 ardışık kare). Emir gönderilmez: sheet yalnız açılır,
    /// kaydırılarak kapatılır. `SK_375=1` → 375 pt probu.
    func testBosVeShortSeri() {
        let env = ProcessInfo.processInfo.environment
        let dil = env["SK_DIL"] ?? "en"
        let on = "\(env["SK_ON"] ?? "x111")-\(dil)"
        let app = XCUIApplication()
        app.launchArguments = ["-sk_kabuk", "classic", "-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-uiProbe", "pro"]
            + (env["SK_375"] == "1" ? ["-x60_375"] : [])
        app.launch()
        sleep(8)
        perdeleriKapat(app)
        sleep(4)
        kaydet("\(on)-bos-0-ust")
        for _ in 0..<6 { kaydir(app, oran: 0.6) }
        kaydet("\(on)-bos-1-son")
        let bos = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH[c] 'No open' OR label BEGINSWITH[c] 'Açık pozisyon'")).firstMatch
        print("=== X111 \(on) boş yazı: \(bos.exists ? "\(bos.frame)" : "yok") pencere: \(app.windows.firstMatch.frame) ===")
        for _ in 0..<6 { kaydir(app, oran: -0.6) }
        sleep(1)
        let short = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Short' OR label CONTAINS[c] 'Kısa'")).firstMatch
        guard short.waitForExistence(timeout: 5), short.isHittable else { print("=== X111 \(on) ölçülemedi: Short tuşu yok ==="); return }
        short.tap()
        for i in 0..<15 { kaydet(String(format: "\(on)-short-%02d", i)) }
        sleep(2)
        kaydet("\(on)-short-son")
        let yay = app.activityIndicators.allElementsBoundByIndex.map { "\($0.frame)" }
        print("=== X111 \(on) yükleme yayları: \(yay) ===")
        app.swipeDown(velocity: .fast); sleep(2)
        // Karşılaştırma: aynı ekranın coin seçim sheet'i (`presentationBackground` zaten var).
        let coin = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'BTC'")).firstMatch
        if coin.waitForExistence(timeout: 3) && coin.isHittable {
            coin.tap(); sleep(3); kaydet("\(on)-coin-sheet")
            app.swipeDown(velocity: .fast); sleep(2)
        } else { print("=== X111 \(on) coin sheet ölçülemedi ===") }
    }

    func testProKareleri() {
        let env = ProcessInfo.processInfo.environment
        let dil = env["SK_DIL"] ?? "en"
        let on = "\(env["SK_ON"] ?? "pro")-\(dil)"
        let app = XCUIApplication()
        app.launchArguments = ["-sk_kabuk", "classic", "-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-uiProbe", "pro"]
            + (env["SK_375"] == "1" ? ["-x60_375"] : [])
        app.launch()
        sleep(8)
        // `SK_MISAFIR=1` — temiz SE sim'inde onboarding'i geçip TEK misafir açar (Reader 11-08 «Olur», yalnız
        // SK-547-X60-SE, yerel dev API). Misafir tuşuna en fazla BİR kez basılır.
        if env["SK_MISAFIR"] == "1" {
            let adlar = ["Stay in Classic", "I Understand", "Set Out", "Skip", "Atla", "Get Started", "Next", "İleri", "Anladım"]
            let misafir = app.buttons.matching(NSPredicate(format: "label BEGINSWITH[c] 'Enter as guest' OR label BEGINSWITH[c] 'Misafir'")).firstMatch
            var basildi = false
            for m in 0..<25 {
                if app.tabBars.firstMatch.exists || app.buttons["Pro"].exists { break }
                if !basildi && misafir.exists && misafir.isHittable {
                    kaydet("\(on)-0-giris-\(m)"); misafir.tap(); basildi = true; sleep(5); continue
                }
                if let d = adlar.lazy.map({ app.buttons.matching(NSPredicate(format: "label BEGINSWITH[c] %@", $0)).firstMatch })
                    .first(where: { $0.exists && $0.isHittable }) {
                    kaydet("\(on)-0-giris-\(m)"); d.tap()
                }
                sleep(3)
            }
            kaydet("\(on)-0-misafir")
            app.terminate(); app.launch(); sleep(8)
        }
        perdeleriKapat(app)
        sleep(3)
        let panel = app.buttons.matching(NSPredicate(format: "identifier CONTAINS 'pro.' OR label CONTAINS[c] 'Long'")).firstMatch
        guard panel.waitForExistence(timeout: 10) else { kaydet("\(on)-kok"); print("=== X60-547 ölçülemedi: Pro paneli yok ==="); return }
        kaydet("\(on)-1-ust")
        kaydir(app)
        kaydet("\(on)-2-panel")
        kaydir(app)
        kaydet("\(on)-3-liste")
        for _ in 0..<4 { kaydir(app, oran: 0.6) }
        kaydet("\(on)-4-son")
        // Long sheet — yalnız açılır, ekran kaydedilir, kaydırarak kapatılır. Emir gönderilmez.
        for _ in 0..<6 { kaydir(app, oran: -0.6) }
        sleep(1)
        kaydir(app)
        let long = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Long' OR label CONTAINS[c] 'Uzun'")).firstMatch
        if long.exists && long.isHittable {
            long.tap(); sleep(3)
            kaydet("\(on)-5-long-sheet")
            app.swipeUp(velocity: .slow); sleep(2)
            kaydet("\(on)-6-long-sheet-alt")
            app.swipeDown(velocity: .fast); sleep(2)
            perdeleriKapat(app)
        } else {
            print("=== X60-547 ölçülemedi: Long tuşu dokunulamaz ===")
        }
        print("=== X60-547 \(on) kareler tamam ===")
    }

    /// X60-C #9 — durgun Pro ekranında hareket ölçümü: açılış + perde kapatma, 12 sn bekleme, sonra
    /// `SK_SERI` (vars. 30) kayıpsız kare, `SK_ARALIK` sn arayla (vars. 0,3). Hiçbir tuşa basılmaz,
    /// kaydırılmaz. Video sıkıştırması yok: değişen piksel gerçekten değişmiştir.
    func testHareketSerisi() {
        let env = ProcessInfo.processInfo.environment
        let dil = env["SK_DIL"] ?? "en"
        let n = Int(env["SK_SERI"] ?? "30") ?? 30
        let aralik = Double(env["SK_ARALIK"] ?? "0.3") ?? 0.3
        let app = XCUIApplication()
        app.launchArguments = ["-sk_kabuk", "classic", "-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-uiProbe", "pro"]
        app.launch()
        sleep(8)
        perdeleriKapat(app)
        sleep(12)
        for i in 0..<n {
            kaydet(String(format: "\(env["SK_ON"] ?? "seri")-%02d", i))
            Thread.sleep(forTimeInterval: aralik)
        }
        print("=== X60-547 hareket serisi \(n) tamam ===")
    }

    /// X60-547d — üst şerit zincir merdiveni: `SK_GENISLIK` (pt, `-x60_genislik`) × `SK_ROTALAR` (virgüllü `-uiProbe`
    /// rotaları) için yalnız ilk görünüş karesi. Hiçbir tuşa basılmaz (perde kapatma hariç).
    func testBaslikGenislik() {
        let env = ProcessInfo.processInfo.environment
        let dil = env["SK_DIL"] ?? "en"
        let g = env["SK_GENISLIK"] ?? "393"
        for rota in (env["SK_ROTALAR"] ?? "pro").split(separator: ",").map(String.init) {
            let app = XCUIApplication()
            app.launchArguments = ["-sk_kabuk", "classic", "-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                                   "-noAchievementPop", "-app_language", dil, "-uiProbe", rota, "-x60_genislik", g]
            app.launch()
            sleep(7)
            perdeleriKapat(app)
            sleep(2)
            kaydet("\(env["SK_ON"] ?? "baslik")-\(g)-\(dil)-\(rota)")
            app.terminate()
        }
        print("=== X60-547 baslik \(g) \(dil) tamam ===")
    }

    /// B7 — Profil'de `ScoreHeading` kural satırı ↔ kaydırılan liste. `-uiProbe primer` Profil'i iter ve para
    /// primer sheet'ini açar; sheet kaydırılarak kapatılır (hiçbir tuşa basılmaz), sonra en üst + bir kaydırma.
    func testProfilKaresi() {
        let env = ProcessInfo.processInfo.environment
        let dil = env["SK_DIL"] ?? "en"
        let on = "\(env["SK_ON"] ?? "profil")-\(dil)"
        let app = XCUIApplication()
        app.launchArguments = ["-sk_kabuk", "classic", "-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-uiProbe", "primer"]
        app.launch()
        sleep(8)
        perdeleriKapat(app)
        app.swipeDown(velocity: .fast); sleep(2)
        kaydet("\(on)-profil-0")
        kaydir(app, oran: 0.25)
        kaydet("\(on)-profil-1")
        print("=== X60-547 \(on) profil kareleri tamam ===")
    }
}
