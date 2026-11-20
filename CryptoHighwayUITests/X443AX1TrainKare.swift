//
//  X443AX1TrainKare.swift
//  CryptoHighwayUITests
//
//  sk-orkestra #443 — AX1'de Train metinleri kesilmiyor mu, aynı listede tek boy mu: kareler (TR + EN, L + AX1).
//  Metin boyunu test DEĞİŞTİRMEZ (`simctl ui content_size` koşudan önce). Sefer AÇMAZ, tuşa basmaz (yalnız gezer).
//  Ortam: `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_ON` (dosya ön eki, ör. «AX1») · `SK_KABUK` sk|classic (classic → yalnız
//  LFA ray karesi; başlatma argümanı kalıcı seçimi yazmaz). Satır: `=== X443 … ===`. Ulaşılamayan adım «ölçülemedi».
//

import XCTest

final class X443AX1TrainKare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var on: String { env["SK_ON"] ?? "x" }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        print("=== X443 kare \(on)-\(ad) \(Date()) ===")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(on)-\(ad).png"))
    }

    private func kaydir(_ app: XCUIApplication, yukari: Bool = true, oran: CGFloat = 0.40) {
        let w = app.windows.firstMatch
        let x = 4 / max(1, w.frame.width)
        let a = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: yukari ? 0.80 : 0.20))
        let b = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: yukari ? 0.80 - oran : 0.20 + oran))
        a.press(forDuration: 0.05, thenDragTo: b)
    }

    private func basaDon(_ app: XCUIApplication) {
        for _ in 0..<6 { kaydir(app, yukari: false, oran: 0.6); usleep(250_000) }
    }

    /// Öğeyi ekranın üst yarısına getirir.
    @discardableResult
    private func ustteGoster(_ app: XCUIApplication, _ e: XCUIElement, ust: CGFloat = 0.18) -> Bool {
        let h = app.windows.firstMatch.frame.height
        var n = 0
        while (!e.exists || e.frame.minY > h * 0.45) && n < 16 { kaydir(app, oran: 0.25); usleep(700_000); n += 1 }
        return e.exists
    }

    private func olculemedi(_ ne: String, _ app: XCUIApplication) {
        kaydet("olculemedi")
        print("=== X443 ölçülemedi: \(ne) ===")
    }

    func testX443Kare() {
        let app = XCUIApplication()
        let kabuk = env["SK_KABUK"] ?? "sk"
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", kabuk,
                               "-app_language", tr ? "tr" : "en"]
        app.launch()
        sleep(6)

        if kabuk == "classic" {
            let lfa = app.buttons.matching(NSPredicate(format: "label == %@", "LFA")).allElementsBoundByIndex
                .filter { $0.isHittable }.max(by: { $0.frame.minY < $1.frame.minY })
            guard let lfa else { olculemedi("Classic LFA sekmesi", app); return }
            lfa.tap()
            sleep(4)
            kaydet("classic-lfa-ray")
            return
        }

        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
        guard train.waitForExistence(timeout: 25) else { olculemedi("Train sekmesi yok", app); return }
        train.tap()
        sleep(4)

        // 1 · Train kökü «Bugünün dersi»: TRAIN rayı
        let raylar = { (adlar: [String]) in
            app.buttons.matching(NSPredicate(format: "label IN %@", adlar)).allElementsBoundByIndex.filter { $0.isHittable }
        }
        if let ray = raylar(["TRAIN"]).max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
        basaDon(app)
        kaydet("train-bugunun-dersi")

        // 2 · Ders listesi: P07 kart başlığı (TR en uzun)
        if let ray = raylar(["LESSONS", "DERSLER"]).max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
        basaDon(app)
        let p07 = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] %@", tr ? "Emir defterini oku" : "Read the book")).firstMatch
        if ustteGoster(app, p07) { sleep(1); kaydet("ders-listesi-p07-baslik") } else { print("=== X443 ölçülemedi: P07 kartı ===") }

        // 3 · P03 oynatıcı
        basaDon(app)
        let p03 = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] %@", tr ? "Girişini zamanla" : "Time your entry")).firstMatch
        guard ustteGoster(app, p03) else { olculemedi("P03 kartı", app); return }
        kaydet("ders-listesi-p03")
        guard let t = app.buttons.matching(NSPredicate(format: "label IN %@", ["CONTINUE", "DEVAM", "DEVAM ET", "START", "BAŞLAT", "KARNE →", "SCORECARD →"]))
            .allElementsBoundByIndex.filter({ $0.frame.minY > p03.frame.minY }).min(by: { $0.frame.minY < $1.frame.minY })
        else { olculemedi("P03 tuşu", app); return }
        print("=== X443 P03 tuşu «\(t.label)» ===")
        t.tap()
        sleep(7)
        basaDon(app)
        kaydet("p03-kurallar-1")
        kaydir(app, oran: 0.45); sleep(1)
        kaydet("p03-kurallar-2")
        kaydir(app, oran: 0.45); sleep(1)
        kaydet("p03-kurallar-3")

        // 4 · Tur satırı (ROUND / TUR) ve PATHS NOT TAKEN
        let tur = app.staticTexts.matching(NSPredicate(format: "label IN %@", ["ROUND", "TUR"])).firstMatch
        if ustteGoster(app, tur) { sleep(1); kaydet("p03-tur-satiri") } else { print("=== X443 ölçülemedi: tur satırı (izleme gövdesi yok) ===") }
        let pnt = app.staticTexts.matching(NSPredicate(format: "label IN %@", ["PATHS NOT TAKEN", "SEÇMEDİKLERİN"])).firstMatch
        if ustteGoster(app, pnt) { sleep(1); kaydet("p03-almadigin") } else { print("=== X443 ölçülemedi: almadığın kartı ===") }
    }
}
