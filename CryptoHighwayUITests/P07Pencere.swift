//
//  P07Pencere.swift
//  CryptoHighwayUITests
//
//  P07-PLAN §3 «Canlı pencere» (I-P07a + I-P07b, orkestra BAŞLA, yalnız yerel dev DB). Oyuncunun yolundan:
//  Train › LESSONS › P07 kartı («Read the book, price your exit» / «Emir defterini oku, çıkışı fiyatla») › oynatıcı.
//  `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_MOD`:
//    · `tur`      (A EN · B TR) — sefer yoksa START'a BİR KEZ (tek sefer kuralı); `SK_TUR` (vars. 3) tur: PLAY/NEXT ROUND →
//                 önizleme (kare 2, üç sütun) → sütun i'de ▲ i+1 kez (üç ayrı basamak) → LOCK & SELL → sayaç 3 → 0 →
//                 READING THE BOOK… → dolum (0,5 sn aralıklı seri) → tur sonu; son turdan sonra karne bölgesi.
//    · `arkaplan` (C1) — bir tur: LOCK'tan hemen sonra ana ekrana, 10 sn bekler, döner; dolum oyuncu yokken biter.
//    · `cikis`    (C3) — bir tur: iki tahmin girer, LOCK'tan ÖNCE oynatıcıdan geri çıkar, kartı yeniden açar; sıra ve
//                 tahmin yerinde mi (kare). Tur açık kalır (LOCK yok) — sıradaki koşu aynı turu kullanır.
//    · `cift`     (C2) — PLAY ROUND'a art arda iki dokunuş; ekranda tek tur, API logunda tek `POST /tur` beklenir.
//  Hiçbir modda ikinci sefer açılmaz (biten seferden sonra «START A NEW CAMPAIGN» BASILMAZ — ölçülemedi satırı).
//  Bulunamayan öğe «=== P07 ölçülemedi: … ===» satırıyla biter. Perf (K1) bu testte YOK: XCUITest sürüklemesi a11y
//  sorgusuyla şişer; kare 2 perf'i uygulama içi sürücüyle (geçici yama, commit'e girmez) ölçülür.
//

import XCTest

final class P07Pencere: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment }
    private var tr: Bool { env["SK_DIL"] == "tr" }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        print("=== P07 kare \(ad) \(Date()) ===")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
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

    private func olculemedi(_ app: XCUIApplication, _ ne: String, _ kare: String) {
        kaydet(kare)
        print("=== P07 ölçülemedi: \(ne) ===")
    }

    /// Train › LESSONS › P07 kartı › oynatıcı.
    private func p07Ac(_ app: XCUIApplication) -> Bool {
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", tr ? "tr" : "en"]
        app.launch()
        sleep(4)
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
        guard train.waitForExistence(timeout: 20) else { return false }
        train.tap()
        sleep(3)
        return karttanAc(app)
    }

    private func karttanAc(_ app: XCUIApplication) -> Bool {
        let baslik = tr ? "Emir defterini oku" : "Read the book"
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] %@", baslik)).firstMatch
        for deneme in 0..<3 {
            // Geri dönüşte liste kaymış olabilir: ray ekran dışındayken dokunuş testi düşürür (pencere C3, 23:55).
            for _ in 0..<5 { kaydir(app, yukari: false); usleep(300_000) }
            let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
                .filter { $0.isHittable }
            if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
            var n = 0
            while !kart.exists && n < 12 { kaydir(app); sleep(1); n += 1 }
            if kart.exists { break }
            for _ in 0..<5 { kaydir(app, yukari: false); usleep(300_000) }
            print("=== P07 kart yok, deneme \(deneme + 1) ===")
        }
        guard kart.exists else { return false }
        var k = 0
        while kart.frame.minY > app.windows.firstMatch.frame.height * 0.55 && k < 8 { kaydir(app); sleep(1); k += 1 }
        guard let t = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT", "CONTINUE", "DEVAM", "DEVAM ET"]))
            .allElementsBoundByIndex.filter({ $0.frame.minY > kart.frame.minY }).min(by: { $0.frame.minY < $1.frame.minY })
        else { return false }
        t.tap()
        sleep(6)
        return true
    }

    /// Sefer yoksa oynatıcının START'ına BİR KEZ. Biten seferden sonra yeni sefer AÇILMAZ (orkestra: tek sefer).
    private func seferHazir(_ app: XCUIApplication, _ on: String) -> Bool {
        if turTusu(app).waitForExistence(timeout: 3) || kilitTusu(app).exists { return true }
        let yeni = tus(app, ["START A NEW CAMPAIGN", "YENİ SEFER BAŞLAT"])
        if yeni.exists || goster(app, yeni) {
            // Yalnız orkestra onayıyla (`SK_YENI_SEFER=1`) ve BİR KEZ: biten seferden sonra yeni sefer.
            guard env["SK_YENI_SEFER"] == "1", yeni.isEnabled else {
                olculemedi(app, "sefer bitmiş — yeni sefer açılmaz (orkestraya sor)", "\(on)-sefer-bitti")
                return false
            }
            print("=== P07 YENİ sefer açılıyor (onaylı) \(Date()) ===")
            yeni.tap()
            sleep(8)
            return turTusu(app).waitForExistence(timeout: 10) || kilitTusu(app).exists
        }
        let sefer = tus(app, ["START", "BAŞLAT"])
        guard goster(app, sefer), sefer.isEnabled else { olculemedi(app, "sefer tuşu yok", "\(on)-sefer-yok"); return false }
        print("=== P07 TEK sefer açılıyor \(Date()) ===")
        sefer.tap()
        sleep(8)
        return turTusu(app).waitForExistence(timeout: 10) || kilitTusu(app).exists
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

    /// Kare 2: sütun başlığı (24H VOL) ekranın üstüne yakın.
    private func kare2(_ app: XCUIApplication) {
        let e = app.staticTexts.matching(NSPredicate(format: "label IN %@", ["24H VOL", "24SA HACİM"])).firstMatch
        for _ in 0..<4 { kaydir(app, yukari: false); usleep(300_000) }
        var n = 0
        while !e.exists && n < 8 { kaydir(app); usleep(500_000); n += 1 }
        let h = app.windows.firstMatch.frame.height
        var m = 0
        while e.exists && e.frame.minY > h * 0.30 && m < 6 { kaydir(app); usleep(500_000); m += 1 }
    }

    /// Sütun i'de ▲'e i+1 kez (ilk basış orta basamak; üç sütun üç ayrı tahmin). `sinir` sütun sayısını kısar (C3).
    private func tahminGir(_ app: XCUIApplication, sinir: Int = 3) -> Int {
        let ust = app.buttons.matching(NSPredicate(format: "label IN %@", ["more", "daha çok"])).allElementsBoundByIndex
            .sorted { $0.frame.minX < $1.frame.minX }
        // Pencere 2 (01:13): I-P07b karnesi sayfayı uzatınca ▲ ekranın üstünde kaldı, dokunuş atlandı — önce görünür alana.
        if let ilk = ust.first { goster(app, ilk) }
        for (i, t) in ust.prefix(sinir).enumerated() {
            for _ in 0...i where t.isHittable { t.tap(); usleep(300_000) }
        }
        return min(ust.count, sinir)
    }

    /// Bir tur: aç → önizleme → tahmin → LOCK → sayaç serisi. `arkaplan` → LOCK'tan sonra 10 sn ana ekran.
    private func birTur(_ app: XCUIApplication, _ on: String, _ n: Int, arkaplan: Bool = false) -> Bool {
        let p = "\(on)-t\(n)"
        if !kilitTusu(app).exists {
            let t = turTusu(app)
            guard goster(app, t) else { olculemedi(app, "PLAY/NEXT ROUND yok", "\(p)-0-tur-yok"); return false }
            print("=== P07 tur \(n) açılıyor \(Date()) ===")
            t.tap()
        }
        sleep(5)
        kare2(app)
        kaydet("\(p)-1-kare2-onizleme")
        let sutun = tahminGir(app)
        guard sutun == 3 else { olculemedi(app, "▲ düğmesi \(sutun)/3 (önizleme OFFLINE?)", "\(p)-2-tahmin-eksik"); return false }
        sleep(1)
        kaydet("\(p)-2-kare2-tahmin")
        let kilit = tus(app, tr ? ["KİLİTLE VE SAT"] : ["LOCK & SELL"])
        guard goster(app, kilit), kilit.isEnabled else { olculemedi(app, "LOCK & SELL kapalı", "\(p)-3-kilit-kapali"); return false }
        print("=== P07 tur \(n) LOCK \(Date()) ===")
        kilit.tap()
        if arkaplan {
            usleep(300_000)
            kaydet("\(p)-4-kilit-ani")
            XCUIDevice.shared.press(.home)
            print("=== P07 arka plan 10 sn \(Date()) ===")
            sleep(10)
            app.activate()
            print("=== P07 öne döndü \(Date()) ===")
        }
        // Sayaç 3 → 0 → READING THE BOOK… → dolum: 0,5 sn aralıkla ≈ 12 sn.
        for i in 0..<24 {
            kaydet(String(format: "\(p)-5-sayac-%02d", i))
            usleep(500_000)
        }
        sleep(2)
        for _ in 0..<4 { kaydir(app, yukari: false); usleep(300_000) }
        kaydet("\(p)-6-sonuc-ust")
        kaydir(app); sleep(1)
        kaydet("\(p)-6-sonuc-alt")
        kaydir(app); sleep(1)
        kaydet("\(p)-6-sonuc-alt2")
        return true
    }

    func testP07() {
        let mod = env["SK_MOD"] ?? "tur"
        let on = "p07-\(tr ? "tr" : "en")-\(mod)"
        let app = XCUIApplication()
        guard p07Ac(app) else { olculemedi(app, "P07 oynatıcı açılmadı", "\(on)-kok"); return }
        kaydet("\(on)-0-oynatici")
        guard seferHazir(app, on) else { return }
        switch mod {
        case "arkaplan":
            _ = birTur(app, on, 1, arkaplan: true)
        case "cikis":
            let t = turTusu(app)
            if !kilitTusu(app).exists {
                guard goster(app, t) else { olculemedi(app, "PLAY ROUND yok", "\(on)-tur-yok"); return }
                t.tap()
            }
            sleep(5)
            kare2(app)
            _ = tahminGir(app, sinir: 2)
            sleep(1)
            kaydet("\(on)-1-iki-tahmin")
            // Oynatıcıdan geri: gezinme geri tuşu yoksa sol kenardan sürükleme (sistem geri jesti).
            let geri = app.navigationBars.buttons.firstMatch
            if geri.exists && geri.isHittable { geri.tap() } else {
                let w = app.windows.firstMatch
                w.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.5))
                    .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: 0.5)))
            }
            sleep(3)
            kaydet("\(on)-2-liste")
            guard karttanAc(app) else { olculemedi(app, "kart yeniden açılmadı", "\(on)-3-kart-yok"); return }
            kare2(app)
            kaydet("\(on)-3-geri-geldi")
        case "cift":
            let t = turTusu(app)
            guard goster(app, t) else { olculemedi(app, "PLAY ROUND yok (tur açık mı?)", "\(on)-tur-yok"); return }
            print("=== P07 çift dokunuş \(Date()) ===")
            t.tap()
            usleep(150_000)
            if t.exists && t.isHittable { t.tap() }
            sleep(6)
            kare2(app)
            kaydet("\(on)-1-tek-tur")
        default:
            let turSay = Int(env["SK_TUR"] ?? "") ?? 3
            for n in 1...max(1, turSay) {
                guard birTur(app, on, n) else { return }
            }
            for _ in 0..<4 { kaydir(app, yukari: false); usleep(300_000) }
            for i in 0..<5 {
                kaydet(String(format: "\(on)-9-son-%02d", i))
                kaydir(app); sleep(1)
            }
        }
    }
}
