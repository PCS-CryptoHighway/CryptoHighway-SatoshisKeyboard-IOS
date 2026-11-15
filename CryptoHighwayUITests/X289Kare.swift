//
//  X289Kare.swift
//  CryptoHighwayUITests
//
//  X289 · kabuk küçük onarımları — önce / sonra kareleri (TF 2017 öncesi). Yalnız yerel dev API, oyuncunun yolundan;
//  her adım bir kare + «=== X289 …» satırı (çerçeveler erişilebilirlik ağacından okunur, uydurma yok).
//    · testA — Train kökü (zil rozeti · PATİKALAR izi) · PATHS sayfası · ders içi ray (KARAR 161 g) · çekmeceden itilen
//              sayfa (ray çipsiz) · Signal MTPI / LTPI · Barbell kapat / aç bildirimi · Pro › ACHIEVEMENTS Master satırları.
//    · testB — alt kapsül camı (KARAR 161 h): Fun › Terminal'de «LONG … AÇ» çubuğu kapsülün altından geçerken + beş
//              sekmenin her birinde kaydırma ortası ve sayfa sonu.
//  `TEST_RUNNER_SK_DIL` en|tr · `TEST_RUNNER_SK_KARE_DIZIN` · `TEST_RUNNER_SK_ETIKET` (once|sonra). Perf YOK.
//

import XCTest

final class X289Kare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var etiket: String { env["SK_ETIKET"] ?? "kare" }
    private var dil: String { tr ? "tr" : "en" }

    private func iz(_ s: String) { print("=== X289 \(etiket) \(dil) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(etiket)-\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        iz("kare \(ad)")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(etiket)-\(dil)-\(ad).png"))
    }

    private func baslat(_ ek: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", dil] + ek
        app.launch()
        sleep(6)
        return app
    }

    private func kaydir(_ app: XCUIApplication, yukari: Bool = true, adim: CGFloat = 0.30) {
        let w = app.windows.firstMatch
        // Orta sütun: sol kenar (x 4) sistemin geri jestine düşüyor, sayfa kaymıyordu (ilk koşu ölçüldü).
        let x: CGFloat = 0.5
        let bas: CGFloat = yukari ? 0.70 : 0.25
        w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas))
            .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas + (yukari ? -adim : adim))))
    }

    private func sona(_ app: XCUIApplication) {
        for _ in 0..<12 { kaydir(app, adim: 0.5); usleep(200_000) }
        sleep(2)
    }

    private func sekme(_ app: XCUIApplication, _ ad: String) -> XCUIElement? {
        let l = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@ OR label BEGINSWITH %@", ad, ad + ","))
            .allElementsBoundByIndex.filter { $0.exists && $0.isHittable }
        return l.max(by: { $0.frame.minY < $1.frame.minY })
    }

    /// Ray çiplerinin seçili hâli erişilebilirlik ağacında yok; çipler ve y'leri yazılır, seçili çip karede okunur.
    private func ray(_ app: XCUIApplication, _ ad: String, _ adlar: [String]) {
        let l = app.buttons.matching(NSPredicate(format: "label IN %@", adlar)).allElementsBoundByIndex.filter { $0.exists }
        iz("\(ad) ray: " + (l.isEmpty ? "ölçülemedi (çip yok)" : l.map { "«\($0.label)» x\(Int($0.frame.minX)) y\(Int($0.frame.minY))" }.joined(separator: " ")))
    }

    /// Zil düğmesi ve okunmamış rozeti (B63): çubuğun alt / üst kenarı ile rozetin üst kenarı.
    private func zil(_ app: XCUIApplication, _ ad: String) {
        let z = app.buttons.matching(NSPredicate(format: "label IN %@", ["Notifications", "Bildirimler"])).firstMatch
        guard z.exists else { iz("\(ad) zil: ölçülemedi (düğme yok)"); return }
        let rozet = app.staticTexts.allElementsBoundByIndex.filter {
            $0.exists && $0.frame.midX > z.frame.minX - 8 && $0.frame.minX < z.frame.maxX + 8
                && $0.frame.maxY < z.frame.maxY && ($0.label.allSatisfy { $0.isNumber || $0 == "+" }) && !$0.label.isEmpty
        }
        iz("\(ad) zil düğmesi y\(Int(z.frame.minY))–\(Int(z.frame.maxY)) · rozet: " +
           (rozet.isEmpty ? "yok (okunmamış 0 — rozet ölçülemedi)" : rozet.map { "«\($0.label)» y\(Int($0.frame.minY))–\(Int($0.frame.maxY))" }.joined(separator: " ")))
    }

    private func metinler(_ app: XCUIApplication, _ ad: String, iceren: [String]) {
        for s in iceren {
            let l = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] %@", s)).allElementsBoundByIndex
                .filter { $0.exists }
            iz("\(ad) «\(s)»: " + (l.isEmpty ? "yok" : l.prefix(6).map { "«\($0.label)» y\(Int($0.frame.minY))" }.joined(separator: " ")))
        }
    }

    private func barbellDokun(_ app: XCUIApplication, _ anahtar: XCUIElement, _ ad: String) {
        iz("\(ad) önce değer \(String(describing: anahtar.value))")
        anahtar.tap()
        usleep(900_000)
        // Kapatmanın onayı («açık pozisyonları kapatır»): pozisyon yok, onaylanır.
        let onay = app.buttons.matching(NSPredicate(format: "label IN %@", ["Devam et", "Continue"])).firstMatch
        if onay.exists && onay.isHittable { iz("\(ad) onay «\(onay.label)»"); onay.tap(); usleep(600_000) }
    }

    private static let trainRay = ["TRAIN", "LESSONS", "DERSLER", "PATHS", "PATİKALAR", "MASTERCLASS", "USTALIK"]

    func testA() {
        // 1 · Train kökü: zil rozeti + PATİKALAR izi.
        var app = baslat(["-sk_dunya", "train", "-sk_pil", "train:lessons"])
        zil(app, "train-kok")
        kaydet("train-kok")
        // Ders içi: kökteki «Bugünün dersi» tuşu LESSONS listesini açar; listedeki ilk kartın tuşu oynatıcıyı iter
        // (`pushSkTrainDers`, ders kartı LESSONS çipinin parçası).
        var acildi = false
        for adim in 1...2 {
            let devam = app.buttons.matching(NSPredicate(format: "label IN %@", ["CONTINUE", "DEVAM", "START", "BAŞLAT", "DEVAM ET"]))
                .allElementsBoundByIndex.filter { $0.exists && $0.isHittable }.min(by: { $0.frame.minY < $1.frame.minY })
            guard let devam else { break }
            iz("ders tuşu \(adim) «\(devam.label)» y\(Int(devam.frame.minY))")
            devam.tap()
            sleep(8)
            acildi = adim == 2
        }
        if acildi {
            ray(app, "ders", Self.trainRay)
            kaydet("ders-ici")
        } else {
            iz("ölçülemedi: ders oynatıcısı açılmadı"); kaydet("ders-olculemedi")
        }
        app.terminate()

        // 2 · PATHS sayfası (dünya içinde).
        app = baslat(["-sk_dunya", "train", "-sk_pil", "train:lessons", "-sk_yol", "trainYollar"])
        kaydet("paths")
        app.terminate()

        // 3 · Çekmeceden itilen sayfa (rayı çipsiz kalmalı): Day Ledger.
        app = baslat(["-sk_dunya", "train", "-sk_pil", "train:lessons", "-sk_yol", "dayLedger"])
        sleep(2)
        ray(app, "cekmece", Self.trainRay)
        kaydet("cekmece-itilen")
        app.terminate()

        // 4 · Signal: MTPI / LTPI + Barbell bildirimi.
        app = baslat(["-sk_dunya", "signal"])
        let mtpi = app.staticTexts["MTPI"]
        var n = 0
        while !(mtpi.exists && mtpi.frame.minY > 150 && mtpi.frame.maxY < app.windows.firstMatch.frame.height * 0.55) && n < 10 {
            kaydir(app, adim: 0.15); usleep(600_000); n += 1
        }
        metinler(app, "sinyal", iceren: ["MTPI", "LTPI"])
        kaydet("sinyal-mtpi")
        // Barbell: kapat (pozisyon yokken) → bildirim; aç → bildirim. Hâl başta neyse sonda o.
        let anahtar = app.switches.firstMatch
        n = 0
        while !(anahtar.exists && anahtar.isHittable) && n < 8 { kaydir(app, yukari: false, adim: 0.2); usleep(600_000); n += 1 }
        let acik = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] %@", tr ? "Açık pozisyon yok" : "No open positions")).firstMatch.exists
        iz("barbell anahtarı: " + (anahtar.exists ? "değer \(String(describing: anahtar.value)) · pozisyon yok sözü \(acik)" : "ölçülemedi (yok)"))
        if anahtar.exists && anahtar.isHittable && acik {
            // Bildirim kısa ömürlü: karede okunur (ağaç sorgusu kaybolan öğede testi düşürüyordu).
            for adim in ["1", "2"] {
                barbellDokun(app, anahtar, "barbell-\(adim)")
                kaydet("barbell-\(adim)")
                sleep(5)
            }
            // Test hesabının hâli başta AÇIK'tı (ilk ölçüm): sonda yine AÇIK.
            if (anahtar.value as? String) != "1" { barbellDokun(app, anahtar, "barbell-geri"); sleep(5) }
            iz("barbell anahtarı sonda: \(String(describing: anahtar.value))")
        } else {
            iz("ölçülemedi: Barbell anahtarı yok ya da açık pozisyon var (kapatmak pozisyonları kapatır)")
        }
        app.terminate()

        // 5 · Pro › ACHIEVEMENTS: Master satırları.
        app = baslat(["-sk_dunya", "pro", "-sk_yol", "achievements"])
        let m = app.staticTexts.matching(NSPredicate(format: "label == %@", "Master Collector")).firstMatch
        n = 0
        while !(m.exists && m.frame.minY > 150 && m.frame.maxY < app.windows.firstMatch.frame.height * 0.5) && n < 18 {
            kaydir(app, adim: 0.25); usleep(600_000); n += 1
        }
        metinler(app, "basarim", iceren: ["Master"])
        kaydet("basarim-master")
        // Kartın açıklaması ayrıntı sayfasında: Apprentice (collector-master-1) · Master Collector (collector-master-3).
        for (ad, baslik) in [("basarim-master1", "Apprentice"), ("basarim-master3", "Master Collector")] {
            let kart = app.staticTexts.matching(NSPredicate(format: "label == %@", baslik)).firstMatch
            var k = 0
            while !(kart.exists && kart.isHittable && kart.frame.maxY < app.windows.firstMatch.frame.height * 0.8) && k < 10 {
                kaydir(app, adim: 0.15); usleep(500_000); k += 1
            }
            guard kart.exists && kart.isHittable else { iz("ölçülemedi: «\(baslik)» kartı yok"); continue }
            kart.tap()
            sleep(2)
            metinler(app, ad, iceren: ["Master"])
            kaydet(ad)
            // Sayfayı kapat (aşağı çek) — kapanmazsa sonraki kart yine ölçülür.
            let w = app.windows.firstMatch
            w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
                .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95)))
            sleep(2)
        }
        app.terminate()
    }

    /// EN turu: yalnız Fun › Terminal kapsül karesi (beş sekme TR'de).
    func testC() { terminalKapsulu() }

    func testB() {
        terminalKapsulu()
        // Beş sekme: kaydırma ortası + sayfa sonu.
        let app = baslat(["-sk_dunya", "terminal"])
        for (ad, sekmeAdi) in [("fun", "Fun"), ("train", "Train"), ("keyboard", "Keyboard"), ("signal", "Signal"), ("pro", "Pro")] {
            if let s = sekme(app, sekmeAdi) { s.tap(); sleep(3) } else { iz("ölçülemedi: \(sekmeAdi) sekmesi yok") }
            kaydir(app, adim: 0.35); usleep(800_000)
            kaydet("kapsul-\(ad)-orta")
            sona(app)
            kaydet("kapsul-\(ad)-son")
        }
        app.terminate()
    }

    /// Kapsülün altından renkli tuş geçerken (KARAR 161 h kanıtı): öğe kapsül bandına (alttan 30–110 pt) gelene dek
    /// küçük adımlarla kaydırır.
    private func kapsulBandina(_ app: XCUIApplication, _ tus: XCUIElement, _ ad: String) {
        let h = app.windows.firstMatch.frame.height
        var n = 0
        while !(tus.exists && tus.frame.midY > h - 110 && tus.frame.midY < h - 30) && n < 30 {
            let yukari = !(tus.exists && tus.frame.midY < h - 110)
            kaydir(app, yukari: yukari, adim: tus.exists ? 0.04 : 0.12); usleep(500_000); n += 1
        }
        iz("\(ad) tuş: " + (tus.exists ? "«\(tus.label)» y\(Int(tus.frame.minY))–\(Int(tus.frame.maxY)) (pencere \(Int(h)))" : "ölçülemedi (yok)"))
        kaydet(ad)
    }

    /// (1) Fun › Terminal: ↑ LONG tuşu (rdlVeri) kapsülün altında. (2) Bulgunun kendi ekranı (elle-deneme/27): likidasyon
    /// dersinde yeşil «LONG … AÇ» çubuğu kapsülün altında.
    private func terminalKapsulu() {
        var app = baslat(["-sk_dunya", "terminal"])
        let long = app.buttons.matching(NSPredicate(format: "label == %@ OR label ENDSWITH %@", "LONG", " LONG")).firstMatch
        kapsulBandina(app, long, "kapsul-terminal-long")
        app.terminate()

        app = baslat(["-sk_dunya", "train", "-sk_pil", "train:lessons", "-sk_yol", "trainDersler"])
        let baslik = tr ? "Likidasyon çizgini vaktinde oku" : "Read your liquidation line in time"
        let kart = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", baslik)).firstMatch
        var n = 0
        while !(kart.exists && kart.frame.minY > 150 && kart.frame.maxY < app.windows.firstMatch.frame.height * 0.6) && n < 10 {
            kaydir(app, adim: 0.15); usleep(500_000); n += 1
        }
        let tuslar = app.buttons.matching(NSPredicate(format: "label IN %@", ["CONTINUE", "DEVAM", "START", "BAŞLAT", "DEVAM ET"]))
            .allElementsBoundByIndex.filter { kart.exists && $0.exists && $0.isHittable && $0.frame.minY > kart.frame.minY }
        guard let t = tuslar.min(by: { $0.frame.minY < $1.frame.minY }) else {
            iz("ölçülemedi: likidasyon dersi açılmadı"); kaydet("kapsul-ders-olculemedi"); app.terminate(); return
        }
        t.tap()
        sleep(8)
        let ac = app.buttons.matching(NSPredicate(format: "label ENDSWITH %@ OR label BEGINSWITH %@", " AÇ", "OPEN ")).firstMatch
        kapsulBandina(app, ac, "kapsul-ders-ac")
        app.terminate()
    }
}
