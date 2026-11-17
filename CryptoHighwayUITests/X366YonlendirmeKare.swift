//
//  X366YonlendirmeKare.swift
//  CryptoHighwayUITests
//
//  X366 · X367 (Ajan R, TF 2017 son doğrulama 5cedb065) — kareler + dokunuş izi, yalnız yerel dev API, oyuncunun yolundan.
//  Her adım bir kare + «=== X366 …» satırı; seçili dönem / modül / sekme erişilebilirlik ağacından okunur (uydurma yok).
//    · testX367Liderlik — Pro › LİDERLİK TABLOLARI (dünya içi çip): Haftalık → çekmece › LİDERLİK TABLOLARI → Günlük?
//                          rayın kendi çipi → Günlük? modül (Crypto Market dışı) → çekmece → Crypto Market?
//    · testX366Magaza   — çekmece › GOLD (Mağaza itilir): Paketler → çekmece › GOLD → Gold? (X348 hâlâ) ·
//                          avatar → profil → KENARDAN geri → Mağaza? (derinlik 2) · avatar → ORTADAN geri → Mağaza?
//    · testX366Siralama — Sıralama çipi (derinlik 1): avatar → profil → kenardan geri → Sıralama?
//    · testX367Ortulu    — denetim tur 18 madde 4: Haftalık → (tahtanın üstüne ekran itilir) → aynı çağrı → Günlük?
//                          V1 avatar → çekmece · V2 avatar → Kazanım Sicili → çekmece · V3 avatar → itilen ekranın ray çipi
//    · testX383Menu      — dönem menüsü: kutuya 20 · oka 20 dokunuş (açıldı / kapandı sayısı) · seçenek 10 seçim
//  `TEST_RUNNER_SK_KARE_DIZIN` · `TEST_RUNNER_SK_ETIKET`. Perf YOK.
//

import XCTest

final class X366YonlendirmeKare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var etiket: String { env["SK_ETIKET"] ?? "sonra" }

    private func iz(_ s: String) { print("=== X366 \(etiket) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(etiket)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        iz("kare \(ad)")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(etiket)-\(ad).png"))
    }

    private func baslat(_ ek: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk", "-app_language", "tr"] + ek
        app.launch()
        sleep(7)
        return app
    }

    private func ogeler(_ app: XCUIApplication, _ ad: String) -> [XCUIElement] {
        app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", ad)).allElementsBoundByIndex.filter { $0.exists }
    }

    /// Ekranda, çerçevesi geçerli ve dokunulabilir (çerçevesiz / ekran dışı öğede `isHittable` testi düşürür).
    private func vurulur(_ e: XCUIElement) -> Bool {
        let f = e.frame
        guard e.exists, f.width > 1, f.height > 1, f.midX > 0, f.midX < 430, f.midY > 0, f.midY < 940 else { return false }
        return e.isHittable
    }

    private func gorunur(_ app: XCUIApplication, _ ad: String) -> Bool { ogeler(app, ad).contains { vurulur($0) } }

    private func dokun(_ app: XCUIApplication, _ ad: String, enAz y: CGFloat = 0, enCok yMax: CGFloat = 10_000) -> Bool {
        guard let e = ogeler(app, ad).first(where: { vurulur($0) && $0.frame.midY >= y && $0.frame.midY <= yMax }) else {
            iz("dokunulamadı «\(ad)»")
            return false
        }
        e.tap()
        return true
    }

    /// Çekmeceyi aç, satırı bul (çekmece kaydırılır), dokun.
    private func cekmece(_ app: XCUIApplication, _ satir: String) -> Bool {
        guard dokun(app, "Menü") || dokun(app, "Menu") else { return false }
        sleep(1)
        for _ in 0..<12 {
            if let e = ogeler(app, satir).first(where: { vurulur($0) && $0.frame.minX < 120 && $0.frame.midY > 200 && $0.frame.midY < 760 }) {
                e.tap()
                sleep(2)
                return true
            }
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.8))
                .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.45)))
            usleep(700_000)
        }
        iz("çekmecede bulunamadı «\(satir)»")
        return false
    }

    private func donemSec(_ app: XCUIApplication, _ yeni: String) {
        _ = dokun(app, "Günlük", enCok: 400) || dokun(app, "Haftalık", enCok: 400)
        sleep(1)
        _ = dokun(app, yeni, enAz: 300)
        sleep(2)
    }

    /// Filtre çubuğundaki seçili değer: y < 400 bandında görünen dönem adı.
    private func donem(_ app: XCUIApplication) -> String {
        ["Günlük", "Haftalık", "Aylık", "Daily", "Weekly", "Monthly"]
            .filter { ad in ogeler(app, ad).contains { vurulur($0) && $0.frame.midY < 400 } }.joined(separator: "+")
    }

    private func modul(_ app: XCUIApplication) -> String {
        ["Crypto Market", "Laser Focus Again", "Streak", "Mind League"]
            .filter { ad in ogeler(app, ad).contains { vurulur($0) && $0.frame.midY < 400 } }.joined(separator: "+")
    }

    private func kenardanGeri(_ app: XCUIApplication) {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.0, dy: 0.5))
            .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.5)))
        sleep(2)
    }

    private func ortadanGeri(_ app: XCUIApplication) {
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.35, dy: 0.55))
            .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.97, dy: 0.56)))
        sleep(2)
    }

    // MARK: - X367

    func testX367Liderlik() {
        let app = baslat(["-sk_dunya", "pro", "-sk_yol", "leaderboards"])
        iz("giriş dönem=\(donem(app)) modül=\(modul(app))")
        kaydet("x367-1-giris")
        donemSec(app, "Haftalık")
        let d2 = donem(app)
        iz("Haftalık seçildi: dönem=\(d2)")
        kaydet("x367-2-haftalik")
        XCTAssertEqual(d2, "Haftalık")
        XCTAssertTrue(cekmece(app, "LİDERLİK TABLOLARI"))
        let d3 = donem(app)
        iz("çekmece › LİDERLİK TABLOLARI (aynı çağrı): dönem=\(d3)")
        kaydet("x367-3-ayni-cagri-cekmece")
        XCTAssertEqual(d3, "Günlük")
        // Rayın kendi çipi (açık çipe yeniden basış).
        donemSec(app, "Haftalık")
        iz("yeniden Haftalık: dönem=\(donem(app))")
        _ = dokun(app, "LİDERLİK TABLOLARI", enCok: 200)
        sleep(2)
        let d4 = donem(app)
        iz("ray çipi (aynı çağrı): dönem=\(d4)")
        kaydet("x367-4-ayni-cagri-ray")
        XCTAssertEqual(d4, "Günlük")
        // Modül.
        _ = dokun(app, "Crypto Market", enCok: 400)
        sleep(1)
        let secenek = ["Laser Focus Again", "Streak", "Mind League"].first { ad in ogeler(app, ad).contains { vurulur($0) } }
        if let secenek { _ = dokun(app, secenek, enAz: 300) }
        sleep(2)
        let m5 = modul(app)
        iz("modül değişti: \(m5) (seçenek \(secenek ?? "yok"))")
        kaydet("x367-5-modul")
        XCTAssertTrue(cekmece(app, "LİDERLİK TABLOLARI"))
        let m6 = modul(app)
        iz("çekmece › LİDERLİK TABLOLARI (aynı çağrı): modül=\(m6) dönem=\(donem(app))")
        kaydet("x367-6-modul-ayni-cagri")
        XCTAssertEqual(m6, "Crypto Market")
        app.terminate()
    }

    // MARK: - X366 · Mağaza (itilen sayfa, derinlik 2)

    func testX366Magaza() {
        let app = baslat([])
        XCTAssertTrue(cekmece(app, "GOLD"))
        iz("Mağaza açıldı: Gold=\(gorunur(app, "Gold")) Paketler=\(gorunur(app, "Paketler"))")
        kaydet("x366-magaza-1-gold")
        _ = dokun(app, "Paketler", enCok: 500)
        sleep(1)
        kaydet("x366-magaza-2-paketler")
        XCTAssertTrue(cekmece(app, "GOLD"))
        kaydet("x366-magaza-3-ayni-cagri-gold")
        _ = dokun(app, "Profil", enCok: 120)
        sleep(2)
        iz("profil: Kazanım Sicili=\(gorunur(app, "Kazanım Sicili"))")
        kaydet("x366-magaza-4-profil")
        kenardanGeri(app)
        let m1 = gorunur(app, "Paketler") && !gorunur(app, "Kazanım Sicili")
        iz("kenardan geri → Mağaza=\(m1) TERMINAL kökü=\(gorunur(app, "LONG"))")
        kaydet("x366-magaza-5-kenardan-geri")
        XCTAssertTrue(m1)
        _ = dokun(app, "Profil", enCok: 120)
        sleep(2)
        ortadanGeri(app)
        let m2 = gorunur(app, "Paketler") && !gorunur(app, "Kazanım Sicili")
        iz("ortadan geri → Mağaza=\(m2)")
        kaydet("x366-magaza-6-ortadan-geri")
        XCTAssertTrue(m2)
        app.terminate()
    }

    // MARK: - X366 · Sıralama (dünya içi çip, derinlik 1)

    func testX366Siralama() {
        let app = baslat(["-sk_dunya", "pro", "-sk_yol", "leaderboards"])
        _ = dokun(app, "Profil", enCok: 120)
        sleep(2)
        kaydet("x366-siralama-1-profil")
        kenardanGeri(app)
        let s = !ogeler(app, "Günlük").filter { vurulur($0) }.isEmpty && !gorunur(app, "Kazanım Sicili")
        iz("kenardan geri → Sıralama=\(s)")
        kaydet("x366-siralama-2-kenardan-geri")
        XCTAssertTrue(s)
        app.terminate()
    }

    // MARK: - X367 · örtülü tahta (denetim tur 18 madde 4)

    private func ortuluDene(_ app: XCUIApplication, _ ad: String, alt: String?, ray: Bool) {
        donemSec(app, "Haftalık")
        let d1 = donem(app)
        _ = dokun(app, "Profil", enCok: 120)
        sleep(2)
        if let alt { _ = dokun(app, alt, enAz: 200); sleep(2) }
        kaydet("x367-\(ad)-1-ortulu")
        if ray {
            let bas = app.coordinate(withNormalizedOffset: .zero)
            for _ in 0..<5 where !ogeler(app, "LİDERLİK TABLOLARI").contains(where: { vurulur($0) && $0.frame.midY < 200 }) {
                bas.withOffset(CGVector(dx: 340, dy: 124)).press(forDuration: 0.05, thenDragTo: bas.withOffset(CGVector(dx: 120, dy: 124)))
                usleep(800_000)
            }
            _ = dokun(app, "LİDERLİK TABLOLARI", enCok: 200)
            sleep(2)
        } else {
            XCTAssertTrue(cekmece(app, "LİDERLİK TABLOLARI"))
        }
        let d2 = donem(app)
        iz("\(ad): önce \(d1) → aynı çağrı → dönem=\(d2)")
        kaydet("x367-\(ad)-2-ayni-cagri")
        XCTAssertEqual(d1, "Haftalık")
        XCTAssertEqual(d2, "Günlük")
    }

    func testX367Ortulu() {
        let app = baslat(["-sk_dunya", "pro", "-sk_yol", "leaderboards"])
        iz("giriş dönem=\(donem(app))")
        ortuluDene(app, "v1-avatar-cekmece", alt: nil, ray: false)
        ortuluDene(app, "v2-alt-sayfa-cekmece", alt: "Kazanım Sicili", ray: false)
        ortuluDene(app, "v3-avatar-ray-cipi", alt: nil, ray: true)
        app.terminate()
    }

    // MARK: - X383 · dönem menüsü ölçümü

    private func menuAcik(_ app: XCUIApplication) -> Bool { gorunur(app, "Aylık") }

    func testX383Menu() {
        let app = baslat(["-sk_dunya", "pro", "-sk_yol", "leaderboards"])
        guard let yazi = ogeler(app, "Günlük").first(where: { vurulur($0) && $0.frame.midY < 400 }) else {
            iz("X383 dönem kutusu bulunamadı: ölçülemedi")
            XCTFail("kutu yok")
            return
        }
        let f = yazi.frame
        let ok = app.buttons.allElementsBoundByIndex.first {
            $0.exists && abs($0.frame.midY - f.midY) < 16 && $0.frame.minX > f.maxX && $0.frame.maxX < app.frame.width / 2
        }
        iz("X383 kutu yazısı \(Int(f.minX)),\(Int(f.midY)) · ok düğmesi \(ok.map { "\(Int($0.frame.midX)),\(Int($0.frame.midY)) «\($0.label)»" } ?? "ağaçta yok → koordinat")")
        let okNokta = ok.map { $0.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)) }
            ?? app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: f.minX + 131, dy: f.midY))
        let kutuNokta = app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: f.midX, dy: f.midY))
        for (ad, nokta) in [("kutu", kutuNokta), ("ok", okNokta)] {
            var dogru = 0, acilma = 0, kapanma = 0
            var once = menuAcik(app)
            for _ in 0..<20 {
                nokta.tap()
                usleep(700_000)
                let simdi = menuAcik(app)
                if simdi != once { dogru += 1; if simdi { acilma += 1 } else { kapanma += 1 } }
                once = simdi
            }
            iz("X383 \(ad): 20 dokunuşta durum \(dogru) kez çevrildi (açıldı \(acilma) · kapandı \(kapanma))")
            if menuAcik(app) { kutuNokta.tap(); usleep(700_000) }
        }
        kaydet("x383-1-dokunus-sonu")
        var secim = 0, sayfa = 0
        for i in 0..<10 {
            let hedef = i % 2 == 0 ? "Haftalık" : "Günlük"
            for _ in 0..<2 where !menuAcik(app) { kutuNokta.tap(); usleep(700_000) }
            _ = dokun(app, hedef, enAz: f.maxY + 10)
            sleep(1)
            if gorunur(app, "VİTRİNİNİ DİZ") { sayfa += 1; app.swipeDown(); sleep(1) }
            if donem(app) == hedef { secim += 1 }
        }
        iz("X383 seçenek: 10 seçimin \(secim)'i doğru · yanlışlıkla açılan alt sayfa \(sayfa)")
        kaydet("x383-2-secim-sonu")
        app.terminate()
    }
}
