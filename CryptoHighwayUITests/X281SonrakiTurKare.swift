//
//  X281SonrakiTurKare.swift
//  CryptoHighwayUITests
//
//  X281 KARESİ (TF 2017 öncesi): P07'de «NEXT ROUND / SONRAKİ TUR» (ve sefer başındaki «PLAY ROUND / TURU OYNA»)
//  basışından sonra şerit yeni tura ne zaman geçiyor, bekleme sırasında oyuncu ne görüyor. Oyuncunun yolundan:
//  Train › LESSONS › P07 kartı («Read the book» / «Emir defterini oku») › oynatıcı (P07Pencere ile aynı yol).
//  Her basış: dokunuştan 0,5 sn · 2 sn · 5 sn sonra kare → tahmin düğmesinin gelişi (UI süresi) → üç tahmin →
//  LOCK & SELL → dolum beklenir (tur HER ZAMAN bitirilir; açık tur bırakılmaz). Biten seferden sonra yeni sefer
//  yalnız `SK_YENI_SEFER=1` ile açılır. Sahne GERÇEK (yerel API, test hesabı, canlı defterler, SANAL $).
//
//  Ortam (runner'da `TEST_RUNNER_` önekiyle): `SK_KARE_DIZIN` · `SK_KARE_ETIKET` (once / sonra) · `SK_BASIS` (vars. 3)
//  · `SK_YENI_SEFER`. Kare adı `<dil>-<etiket>-b<n>-<an>.png`; ölçümler `=== X281 …` satırları.
//

import XCTest

final class X281SonrakiTurKare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment }
    private var etiket: String { env["SK_KARE_ETIKET"] ?? "kare" }
    private var dil = "en"
    private var tr: Bool { dil == "tr" }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(etiket)-\(ad).png"))
    }

    /// Sol 4 pt kenar boşluğundan kaydırır (merdivene değmez — merdiven dokunuşu tahmin değiştirir).
    private func kaydir(_ app: XCUIApplication, yukari: Bool = true) {
        let w = app.windows.firstMatch
        let x = 4 / max(1, w.frame.width)
        let a = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: yukari ? 0.80 : 0.20))
        let b = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: yukari ? 0.40 : 0.60))
        a.press(forDuration: 0.05, thenDragTo: b)
    }

    @discardableResult
    private func goster(_ app: XCUIApplication, _ e: XCUIElement) -> Bool {
        let h = app.windows.firstMatch.frame.height
        var n = 0
        while (!e.exists || e.frame.maxY > h * 0.78 || e.frame.minY < h * 0.30) && n < 14 {
            kaydir(app, yukari: !e.exists || e.frame.maxY > h * 0.78)
            sleep(1)
            n += 1
        }
        return e.exists && e.isHittable
    }

    private func tus(_ app: XCUIApplication, _ adlar: [String]) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label IN %@", adlar)).firstMatch
    }

    private func turTusu(_ app: XCUIApplication) -> XCUIElement {
        tus(app, tr ? ["TURU OYNA", "SONRAKİ TUR"] : ["PLAY ROUND", "NEXT ROUND"])
    }

    /// LOCK & SELL ya da «SET 3 GUESSES» (aynı düğme, metni tahmin sayısına göre).
    private func kilitTusu(_ app: XCUIApplication) -> XCUIElement {
        tr ? app.buttons.matching(NSPredicate(format: "label == %@ OR label ENDSWITH %@", "KİLİTLE VE SAT", "TAHMİN GİR")).firstMatch
           : app.buttons.matching(NSPredicate(format: "label == %@ OR (label BEGINSWITH %@ AND label CONTAINS %@)",
                                              "LOCK & SELL", "SET ", "GUESS")).firstMatch
    }

    private func karttanAc(_ app: XCUIApplication) -> Bool {
        let baslik = tr ? "Emir defterini oku" : "Read the book"
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] %@", baslik)).firstMatch
        for deneme in 0..<3 {
            for _ in 0..<5 { kaydir(app, yukari: false); usleep(300_000) }
            let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
                .filter { $0.isHittable }
            if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
            var n = 0
            while !kart.exists && n < 12 { kaydir(app); sleep(1); n += 1 }
            if kart.exists { break }
            print("=== X281 kart yok, deneme \(deneme + 1) ===")
        }
        guard kart.exists else { return false }
        var k = 0
        while kart.frame.minY > app.windows.firstMatch.frame.height * 0.55 && k < 8 { kaydir(app); sleep(1); k += 1 }
        guard let t = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT", "CONTINUE", "DEVAM", "DEVAM ET", "SCORECARD →", "KARNE →"]))
            .allElementsBoundByIndex.filter({ $0.frame.minY > kart.frame.minY }).min(by: { $0.frame.minY < $1.frame.minY })
        else { return false }
        t.tap()
        sleep(6)
        return true
    }

    /// Sefer yoksa / bittiyse: START ya da (`SK_YENI_SEFER=1`) YENİ SEFER. Açık tur varsa doğrudan döner.
    private func seferHazir(_ app: XCUIApplication) -> Bool {
        if turTusu(app).waitForExistence(timeout: 3) || kilitTusu(app).exists { return true }
        let yeni = tus(app, ["START A NEW CAMPAIGN", "YENİ SEFER BAŞLAT"])
        if yeni.exists || goster(app, yeni) {
            guard env["SK_YENI_SEFER"] == "1", yeni.isEnabled else {
                print("=== X281 ölçülemedi: sefer bitti, yeni sefer kapalı/izinsiz ===")
                kaydet("sefer-bitti")
                return false
            }
            print("=== X281 yeni sefer \(Date()) ===")
            yeni.tap()
            sleep(6)
            return turTusu(app).waitForExistence(timeout: 10) || kilitTusu(app).exists
        }
        let sefer = tus(app, ["START", "BAŞLAT"])
        guard goster(app, sefer), sefer.isEnabled else { print("=== X281 ölçülemedi: sefer tuşu yok ==="); return false }
        sefer.tap()
        sleep(6)
        return turTusu(app).waitForExistence(timeout: 10) || kilitTusu(app).exists
    }

    /// Sütun i'de ▲'e i+1 kez (üç sütun üç ayrı tahmin).
    private func tahminGir(_ app: XCUIApplication) -> Int {
        let e = app.staticTexts.matching(NSPredicate(format: "label IN %@", ["24H VOL", "24SA HACİM"])).firstMatch
        var n = 0
        while !e.exists && n < 8 { kaydir(app); usleep(500_000); n += 1 }
        let ust = app.buttons.matching(NSPredicate(format: "label IN %@", ["more", "daha çok"])).allElementsBoundByIndex
            .sorted { $0.frame.minX < $1.frame.minX }
        if let ilk = ust.first { goster(app, ilk) }
        for (i, t) in ust.prefix(3).enumerated() {
            for _ in 0...i where t.isHittable { t.tap(); usleep(300_000) }
        }
        return min(ust.count, 3)
    }

    /// Açık turu bitirir: tahmin → LOCK & SELL → dolum. `false` = bitirilemedi (satır yazılır).
    private func turuBitir(_ app: XCUIApplication, _ p: String) -> Bool {
        guard tahminGir(app) == 3 else { print("=== X281 \(dil) \(etiket) \(p) tahmin girilemedi (önizleme OFFLINE?) ==="); return false }
        let kilit = tus(app, tr ? ["KİLİTLE VE SAT"] : ["LOCK & SELL"])
        guard goster(app, kilit), kilit.isEnabled else { print("=== X281 \(dil) \(etiket) \(p) LOCK kapalı ==="); return false }
        kilit.tap()
        // Sayaç 3 → 0 → defter okunur → dolum (≈ 12 sn) → tur kapanır.
        let t = turTusu(app), yeni = tus(app, ["START A NEW CAMPAIGN", "YENİ SEFER BAŞLAT"])
        let bitis = Date().addingTimeInterval(40)
        while Date() < bitis && !t.exists && !yeni.exists { sleep(1) }
        print("=== X281 \(dil) \(etiket) \(p) tur bitti: \(t.exists || yeni.exists) ===")
        return t.exists || yeni.exists
    }

    private func bekle(_ an: Date, _ sn: TimeInterval) {
        let kalan = an.addingTimeInterval(sn).timeIntervalSinceNow
        if kalan > 0 { usleep(UInt32(kalan * 1_000_000)) }
    }

    /// X280: Train kökü › TODAY'S LESSON kartının düğmesi (DEVAM / BAŞLAT · CONTINUE / START) → açılan ekran (kare).
    private func bugununDersi(_ app: XCUIApplication) {
        for _ in 0..<4 { kaydir(app, yukari: false); usleep(300_000) }
        let tus = app.buttons.matching(NSPredicate(format: "label IN %@", ["DEVAM", "BAŞLAT", "CONTINUE", "START"]))
            .allElementsBoundByIndex.filter { $0.isHittable }.min { $0.frame.minY < $1.frame.minY }
        kaydet("x280-1-kok")
        guard let tus else { print("=== X280 \(dil) bugünün dersi düğmesi yok ==="); return }
        print("=== X280 \(dil) bugünün dersi düğmesi «\(tus.label)» ===")
        tus.tap()
        sleep(3)
        kaydet("x280-2-acilan")
        let liste = app.staticTexts.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).count
        let oynatici = app.buttons.matching(NSPredicate(format: "label IN %@", ["NEXT ROUND", "PLAY ROUND", "SONRAKİ TUR", "TURU OYNA"])).count
        print("=== X280 \(dil) açılan ekran: LESSONS başlığı \(liste) · tur tuşu \(oynatici) ===")
        // Onay 285 (a): biten ders kartının düğmesi «SCORECARD → / KARNE →» (glif çizimi karede).
        let karne = app.buttons.matching(NSPredicate(format: "label IN %@", ["SCORECARD →", "KARNE →"])).firstMatch
        if goster(app, karne) {
            kaydet("a-karne-dugmesi")
            print("=== X278 \(dil) biten kart düğmesi «\(karne.label)» ===")
        } else {
            print("=== X278 \(dil) biten kart düğmesi bulunamadı (listede BİTTİ ders yok mu?) ===")
        }
    }

    private func kos(_ d: String) {
        dil = d
        let app = XCUIApplication()
        app.launchArguments = ["-kabukProbe", "-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", d, "-sk_dunya", "train"]
        // X283 + Onay 285 (b): ders listesi yüklenince sığma ölçümü (DEBUG ölçer, sonuç dosyası kare dizinine).
        if env["SK_X283"] == "1" {
            app.launchArguments.append("-sk_ders_olcum")
            app.launchEnvironment["SK_KARE_DIZIN"] = env["SK_KARE_DIZIN"]
        }
        app.launch()
        sleep(8)
        // X252 rozeti sekmenin adına sayı ekleyebilir («Train, 5») → BEGINSWITH; dünya zaten Train ise dokunuş zararsız.
        let train = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Train")).allElementsBoundByIndex
            .filter { $0.isHittable }.max { $0.frame.minY < $1.frame.minY }
        print("=== X281 Train sekmesi: \(train?.label ?? "yok") ===")
        train?.tap()
        sleep(3)
        if env["SK_X280"] == "1" { bugununDersi(app) }
        guard karttanAc(app) else { print("=== X281 ölçülemedi: P07 kartı yok ==="); kaydet("kart-yok"); app.terminate(); return }

        let basis = Int(env["SK_BASIS"] ?? "") ?? 3
        var tamam = true
        for n in 1...basis {
            guard seferHazir(app) else { tamam = false; break }
            if kilitTusu(app).exists {
                print("=== X281 \(dil) \(etiket) önceden açık tur → bitiriliyor ===")
                guard turuBitir(app, "b\(n)-onceki") else { tamam = false; break }
                guard seferHazir(app) else { tamam = false; break }
            }
            let t = turTusu(app)
            guard goster(app, t) else { print("=== X281 ölçülemedi: tur tuşu yok ==="); tamam = false; break }
            let soz = t.label
            kaydet("b\(n)-0-once")
            let an = Date()
            t.tap()
            print("=== X281 \(dil) \(etiket) b\(n) basış «\(soz)» \(an.timeIntervalSince1970) ===")
            bekle(an, 0.5); kaydet("b\(n)-1-0.5sn")
            bekle(an, 2.0); kaydet("b\(n)-2-2sn")
            bekle(an, 5.0); kaydet("b\(n)-3-5sn")
            let k = kilitTusu(app)
            let son = an.addingTimeInterval(30)
            while Date() < son && !k.exists { usleep(250_000) }
            // Süre ölçüsü değil: yoklama 5 sn karesinden SONRA başlar (kesin süre uygulamanın ölçüm yamasından, commit dışı).
            print("=== X281 \(dil) \(etiket) b\(n) tahmin düğmesi (5 sn karesinden sonra yoklandı): \(k.exists ? "var" : "30 sn'de yok") ===")
            guard k.exists, turuBitir(app, "b\(n)") else { tamam = false; break }
        }
        let acik = kilitTusu(app).exists
        print("=== X281 \(dil) \(etiket) açık tur kalan: \(acik ? "VAR" : "yok") ===")
        kaydet("son")
        app.terminate()
        XCTAssertTrue(tamam && !acik, "basış serisi tamamlanmadı ya da tur açık kaldı")
    }

    func testX281EN() { kos("en") }

    func testX281TR() { kos("tr") }
}
