//
//  P06Dalga2Kare.swift
//  CryptoHighwayUITests
//
//  P06-PLAN §3 I-P06a Dalga 2 canlı pencere (orkestra BAŞLA, yalnız yerel dev DB). Oyuncunun yolundan:
//  Train › LESSONS › P06 kartı › oynatıcı. `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_MOD`:
//    · `acik`  — sefer yoksa oynatıcının START'ına BİR KEZ basar; kurulumda BTC · $1.000 · 4 × 1m · PARÇALI seçer,
//                kare 2'yi (özet dolu) çeker, İKİ PLANI BAŞLAT'a basar; kare 3'ü `SK_KOSU_SN` (vars. 330) boyunca
//                dakikada bir (üst + kaydırılmış) çeker — 4 parçanın worker'la dolduğu görülür.
//    · `birak` — aynı kurulum + başlat, kare 3 bir kez, SEFERİ BIRAK'a İKİ KEZ (çift dokunuş) → VOID → kurulum karesi.
//  Bulunamayan öğe «ölçülemedi» satırıyla biter.
//

import XCTest

final class P06Dalga2Kare: XCTestCase {

    private var dizin: String? { ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        guard let dizin else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
        print("=== P06 kare \(ad) \(Date()) ===")
    }

    /// Sol 4 pt kenar boşluğundan kaydırır (grafiğe değmez).
    private func kaydir(_ app: XCUIApplication, yukari: Bool = true) {
        let w = app.windows.firstMatch
        let x = 4 / max(1, w.frame.width)
        let a = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: yukari ? 0.80 : 0.20))
        let b = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: yukari ? 0.40 : 0.60))
        a.press(forDuration: 0.05, thenDragTo: b)
    }

    /// Öğe ekranın içine (sekme çubuğunun üstüne) gelene dek kaydırır; gelmezse `false`.
    @discardableResult
    private func goster(_ app: XCUIApplication, _ e: XCUIElement) -> Bool {
        let h = app.windows.firstMatch.frame.height
        var n = 0
        while (!e.exists || e.frame.maxY > h * 0.80 || e.frame.minY < h * 0.12) && n < 12 {
            kaydir(app, yukari: !e.exists || e.frame.maxY > h * 0.80)
            sleep(1)
            n += 1
        }
        return e.exists && e.isHittable
    }

    private func tus(_ app: XCUIApplication, _ adlar: [String]) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label IN %@", adlar)).firstMatch
    }

    private func bas(_ app: XCUIApplication, _ adlar: [String], _ ne: String) -> Bool {
        let t = tus(app, adlar)
        guard goster(app, t) else { print("=== P06 ölçülemedi: \(ne) yok (\(adlar)) ==="); return false }
        t.tap()
        sleep(1)
        return true
    }

    func testDalga2() {
        let env = ProcessInfo.processInfo.environment
        let dil = env["SK_DIL"] ?? "en"
        let tr = dil == "tr"
        let mod = env["SK_MOD"] ?? "acik"
        let on = "p06-\(dil)-\(mod)"
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk", "-app_language", dil]
        app.launch()
        sleep(4)
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
        guard train.waitForExistence(timeout: 15) else { kaydet("\(on)-kok"); print("=== P06 ölçülemedi: Train yok ==="); return }
        train.tap()
        sleep(3)
        let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
        if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
        let baslik = tr ? "Planını seç" : "Pick your plan"
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] %@", baslik)).firstMatch
        var n = 0
        while !kart.exists && n < 10 { kaydir(app); sleep(1); n += 1 }
        if !kart.exists {
            // Ray geçişi tutmadıysa (ilk açılış) LESSONS'a bir kez daha.
            for _ in 0..<4 { kaydir(app, yukari: false); usleep(300_000) }
            let ray2 = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
            if let r = ray2.max(by: { $0.frame.minX < $1.frame.minX }) { r.tap(); sleep(3) }
            n = 0
            while !kart.exists && n < 10 { kaydir(app); sleep(1); n += 1 }
        }
        guard kart.exists else { kaydet("\(on)-liste"); print("=== P06 ölçülemedi: kart yok ==="); return }
        var k = 0
        while kart.frame.minY > app.windows.firstMatch.frame.height * 0.55 && k < 8 { kaydir(app); sleep(1); k += 1 }
        let kartTusu = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT", "CONTINUE", "DEVAM", "DEVAM ET"]))
            .allElementsBoundByIndex.filter { $0.frame.minY > kart.frame.minY }.min(by: { $0.frame.minY < $1.frame.minY })
        guard let kartTusu else { kaydet("\(on)-liste"); print("=== P06 ölçülemedi: kart tuşu yok ==="); return }
        kartTusu.tap()
        sleep(6)
        kaydet("\(on)-0-oynatici")
        // `bak`: süren seferin kare 3'ü — fark etiketine kaydırıp `SK_KOSU_SN` boyunca 45 sn'de bir çeker (dokunuş yok).
        // `kapanis`: süren seferin sayaç bölgesi (başlık + sayaç + tablo başı) `SK_ARALIK_SN` (vars. 2) aralıkla `SK_KOSU_SN`
        // boyunca — 00:00 → CLOSING → biten görünüm geçişi. Dokunuş yok; kare 3 kaybolunca son kareler biten görünümü gösterir.
        if mod == "kapanis" {
            let sayac = app.staticTexts.matching(NSPredicate(format: "label IN %@",
                ["NEXT SLICE IN", "CAMPAIGN ENDS IN", "SIRADAKİ PARÇA", "SEFER BİTİŞİ"])).firstMatch
            var n = 0
            while !sayac.exists && n < 10 { kaydir(app); usleep(500_000); n += 1 }
            if sayac.exists {
                let h = app.windows.firstMatch.frame.height
                var m = 0
                while sayac.frame.minY > h * 0.35 && m < 6 { kaydir(app); usleep(500_000); m += 1 }
            }
            let sure = Int(env["SK_KOSU_SN"] ?? "") ?? 120
            let aralik = UInt32(env["SK_ARALIK_SN"] ?? "") ?? 2
            var t = 0
            var i = 0
            while t <= sure {
                kaydet(String(format: "\(on)-6-%03d", i))
                i += 1
                sleep(aralik)
                t += Int(aralik) + 1
            }
            return
        }
        if mod == "bak" {
            let fark = app.staticTexts.matching(NSPredicate(format: "label IN %@", ["SPREAD VS ALL NOW", "PARÇALI - HEPSİ ŞİMDİ"])).firstMatch
            let sure = Int(env["SK_KOSU_SN"] ?? "") ?? 300
            var t = 0
            var i = 0
            while t <= sure {
                for _ in 0..<4 { kaydir(app, yukari: false); usleep(300_000) }
                var n = 0
                while !fark.exists && n < 10 { kaydir(app); usleep(500_000); n += 1 }
                if fark.exists {
                    let h = app.windows.firstMatch.frame.height
                    var m = 0
                    while fark.frame.minY > h * 0.30 && m < 6 { kaydir(app); usleep(500_000); m += 1 }
                    kaydir(app, yukari: false); usleep(500_000)
                }
                kaydet(String(format: "\(on)-3-%02d-tablo", i))
                kaydir(app); usleep(600_000)
                kaydet(String(format: "\(on)-3-%02d-grafik", i))
                i += 1
                sleep(45)
                t += 50
            }
            return
        }
        // Sefer yoksa tanıtımın START'ı BİR KEZ (orkestra onayı: 1 sefer).
        let kur = app.staticTexts.matching(NSPredicate(format: "label IN %@", ["SET UP YOUR CAMPAIGN", "SEFERİNİ KUR"])).firstMatch
        if !kur.waitForExistence(timeout: 3) {
            // İlk sefer «START»; biten seferden sonra «START A NEW CAMPAIGN» (sk.train.eylem.yeniSefer) — ikisi de BİR KEZ.
            var sefer = tus(app, ["START", "BAŞLAT"])
            if !sefer.exists {
                sefer = tus(app, ["START A NEW CAMPAIGN", "YENİ SEFER BAŞLAT"])
                goster(app, sefer)
            }
            if sefer.exists, sefer.isEnabled {
                print("=== P06 sefer açılıyor ===")
                sefer.tap()
                sleep(8)
            }
        }
        guard kur.waitForExistence(timeout: 10) else { kaydet("\(on)-kurulum-yok"); print("=== P06 ölçülemedi: kurulum yok ==="); return }
        kaydet("\(on)-2a-kurulum-ilk")
        // BTC · $1.000 · 4 × 1m · PARÇALI
        _ = bas(app, ["BTC"], "BTC")
        _ = bas(app, tr ? ["$1.000,00"] : ["$1,000.00"], "tutar")
        _ = bas(app, ["4"], "parça")
        _ = bas(app, tr ? ["1DK"] : ["1M"], "aralık")
        _ = bas(app, tr ? ["PARÇALI"] : ["SPREAD"], "seçim")
        sleep(5)
        let baslat = tus(app, tr ? ["İKİ PLANI BAŞLAT"] : ["START BOTH PLANS"])
        goster(app, baslat)
        kaydet("\(on)-2b-kurulum-dolu")
        kaydir(app, yukari: false); sleep(1); kaydir(app, yukari: false); sleep(1)
        kaydet("\(on)-2c-kurulum-ust")
        guard goster(app, baslat), baslat.isEnabled else { kaydet("\(on)-2d-baslat-kapali"); print("=== P06 ölçülemedi: START kapalı ==="); return }
        print("=== P06 iki plan başlıyor ===")
        baslat.tap()
        sleep(12)
        for _ in 0..<4 { kaydir(app, yukari: false); usleep(500_000) }
        kaydet("\(on)-3-00-ust")
        kaydir(app); sleep(1)
        kaydet("\(on)-3-00-alt")
        kaydir(app); sleep(1)
        kaydet("\(on)-3-00-alt2")
        if mod == "perf" {
            // Kare 3'e in (fark etiketi), sonra öğe sorgusuz koordinat kaydırması (a11y şişmesi yok; xctrace dışarıdan bağlanır).
            let fark = app.staticTexts.matching(NSPredicate(format: "label IN %@", ["SPREAD VS ALL NOW", "PARÇALI - HEPSİ ŞİMDİ"])).firstMatch
            var n2 = 0
            while !fark.exists && n2 < 10 { kaydir(app); usleep(500_000); n2 += 1 }
            kaydet("\(on)-5-perf-oncesi")
            let w = app.windows.firstMatch
            let x = 4 / max(1, w.frame.width)
            let ust = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.70))
            let alt = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.35))
            print("=== P06 PERF BASLA \(Date()) ===")
            let tur = Int(env["SK_PERF_TUR"] ?? "") ?? 45
            for j in 0..<tur {
                if j % 2 == 0 { ust.press(forDuration: 0.02, thenDragTo: alt) } else { alt.press(forDuration: 0.02, thenDragTo: ust) }
                usleep(400_000)
            }
            print("=== P06 PERF BITTI \(Date()) ===")
            kaydet("\(on)-5-perf-sonrasi")
            return
        }
        if mod == "birak" {
            let birak = tus(app, tr ? ["SEFERİ BIRAK"] : ["LEAVE CAMPAIGN"])
            guard goster(app, birak) else { print("=== P06 ölçülemedi: BIRAK yok ==="); return }
            birak.tap()
            usleep(600_000)
            kaydet("\(on)-4a-tekrar-bas")
            let tekrar = tus(app, tr ? ["TEKRAR BAS"] : ["TAP AGAIN"])
            guard tekrar.exists else { print("=== P06 ölçülemedi: TEKRAR BAS yok ==="); return }
            tekrar.tap()
            sleep(10)
            for _ in 0..<4 { kaydir(app, yukari: false); usleep(500_000) }
            kaydet("\(on)-4b-void-kurulum")
            kaydir(app); sleep(1)
            kaydet("\(on)-4c-void-kurulum-alt")
            return
        }
        let sure = Int(env["SK_KOSU_SN"] ?? "") ?? 330
        var t = 0
        var i = 1
        while t < sure {
            sleep(60)
            t += 60
            for _ in 0..<4 { kaydir(app, yukari: false); usleep(400_000) }
            kaydet(String(format: "\(on)-3-%02d-ust", i))
            kaydir(app); sleep(1)
            kaydet(String(format: "\(on)-3-%02d-alt", i))
            i += 1
        }
    }

    // MARK: - Kapanış kareleri (P06 kapanış denetimi; orkestra onayı: C'de TEK sefer)

    /// Train › LESSONS › P06 kartı › oynatıcı; `dil` ile yeniden açar (hesaptan çıkış yok, yalnız dil argümanı).
    private func p06Ac(_ dil: String) -> XCUIApplication? {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk", "-app_language", dil]
        app.launch()
        sleep(4)
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
        guard train.waitForExistence(timeout: 20) else { return nil }
        train.tap()
        sleep(3)
        let baslik = dil == "tr" ? "Planını seç" : "Pick your plan"
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] %@", baslik)).firstMatch
        for deneme in 0..<3 {
            let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
            if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
            var n = 0
            while !kart.exists && n < 10 { kaydir(app); sleep(1); n += 1 }
            if kart.exists { break }
            for _ in 0..<4 { kaydir(app, yukari: false); usleep(300_000) }
            print("=== P06 kapanış: kart yok, deneme \(deneme + 1) ===")
        }
        guard kart.exists else { return nil }
        var k = 0
        while kart.frame.minY > app.windows.firstMatch.frame.height * 0.55 && k < 8 { kaydir(app); sleep(1); k += 1 }
        guard let t = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT", "CONTINUE", "DEVAM", "DEVAM ET"]))
            .allElementsBoundByIndex.filter({ $0.frame.minY > kart.frame.minY }).min(by: { $0.frame.minY < $1.frame.minY }) else { return nil }
        t.tap()
        sleep(6)
        return app
    }

    private func etiketeIn(_ app: XCUIApplication, _ adlar: [String], oran: CGFloat = 0.30) {
        let e = app.staticTexts.matching(NSPredicate(format: "label IN %@", adlar)).firstMatch
        for _ in 0..<4 { kaydir(app, yukari: false); usleep(300_000) }
        var n = 0
        while !e.exists && n < 12 { kaydir(app); usleep(500_000); n += 1 }
        let h = app.windows.firstMatch.frame.height
        // Son yerleşim küçük adımla (%10): büyük adım etiketi ekranın üstünden taşırıyordu (CLOSING karesi kaçtı).
        let w = app.windows.firstMatch
        let x = 4 / max(1, w.frame.width)
        var m = 0
        while e.exists && e.frame.minY > h * oran && m < 20 {
            w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.60))
                .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.50)))
            usleep(400_000); m += 1
        }
        while e.exists && e.frame.minY < h * 0.10 && m < 26 {
            w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.50))
                .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.60)))
            usleep(400_000); m += 1
        }
    }

    func testKapanisTam() {
        // 1 · EN: TEK sefer + kurulum + başlat + kare 3
        guard let en = p06Ac("en") else { print("=== P06 kapanış ölçülemedi: EN oynatıcı yok ==="); return }
        let kur = en.staticTexts.matching(NSPredicate(format: "label IN %@", ["SET UP YOUR CAMPAIGN"])).firstMatch
        if !kur.waitForExistence(timeout: 3) {
            var sefer = tus(en, ["START"])
            if !sefer.exists { sefer = tus(en, ["START A NEW CAMPAIGN"]); goster(en, sefer) }
            guard sefer.exists, sefer.isEnabled else { kaydet("kap-en-sefer-yok"); print("=== P06 kapanış ölçülemedi: sefer tuşu yok ==="); return }
            print("=== P06 kapanış: TEK sefer açılıyor ===")
            sefer.tap()
            sleep(8)
        }
        guard kur.waitForExistence(timeout: 15) else { kaydet("kap-en-kurulum-yok"); print("=== P06 kapanış ölçülemedi: kurulum yok ==="); return }
        _ = bas(en, ["$1,000.00"], "tutar")
        _ = bas(en, ["4"], "parça")
        _ = bas(en, ["1M"], "aralık")
        _ = bas(en, ["SPREAD"], "seçim")
        sleep(4)
        let baslat = tus(en, ["START BOTH PLANS"])
        guard goster(en, baslat), baslat.isEnabled else { kaydet("kap-en-baslat-kapali"); print("=== P06 kapanış ölçülemedi: START kapalı ==="); return }
        print("=== P06 kapanış: iki plan başlıyor \(Date()) ===")
        baslat.tap()
        sleep(10)
        etiketeIn(en, ["NEXT SLICE IN", "CAMPAIGN ENDS IN"])
        kaydet("kap-en-1-kare3-ust")
        kaydir(en); sleep(1)
        kaydet("kap-en-1-kare3-alt")
        en.terminate()
        // 2 · TR: aynı tur, kare 3 (`SK_TR_ATLA=1` → atlanır; yalnız kapanış karesi istenince)
        if ProcessInfo.processInfo.environment["SK_TR_ATLA"] == "1" {
            print("=== P06 kapanış: TR atlandı ===")
        } else if let tr = p06Ac("tr") {
            etiketeIn(tr, ["SIRADAKİ PARÇA", "SEFER BİTİŞİ"])
            kaydet("kap-tr-2-kare3-ust")
            kaydir(tr); sleep(1)
            kaydet("kap-tr-2-kare3-alt")
            tr.terminate()
        } else {
            print("=== P06 kapanış: TR oynatıcı yok (ölçülemedi) ===")
        }
        // 3 · EN: sayaç bölgesi 2 sn aralıkla — 00:00 → CLOSING… → biten görünüm
        guard let son = p06Ac("en") else { print("=== P06 kapanış ölçülemedi: EN ikinci açılış yok ==="); return }
        etiketeIn(son, ["NEXT SLICE IN", "CAMPAIGN ENDS IN"], oran: 0.35)
        let sayac = son.staticTexts.matching(NSPredicate(format: "label IN %@", ["NEXT SLICE IN", "CAMPAIGN ENDS IN"])).firstMatch
        var bitti = 0
        for i in 0..<150 {
            kaydet(String(format: "kap-en-3-%03d", i))
            if !sayac.exists { bitti += 1 }
            if bitti >= 4 { break }
            sleep(2)
        }
        for _ in 0..<4 { kaydir(son, yukari: false); usleep(300_000) }
        etiketeIn(son, ["SCORECARD"], oran: 0.20)
        kaydet("kap-en-4-biten")
    }

}
