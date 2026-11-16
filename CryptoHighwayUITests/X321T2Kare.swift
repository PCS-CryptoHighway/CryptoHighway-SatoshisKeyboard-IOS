//
//  X321T2Kare.swift
//  CryptoHighwayUITests
//
//  X321 Ajan T2 (TF 2017 öncesi) — kareler + dil değişimi izi. Yalnız yerel dev API, oyuncunun yolundan; her adım bir
//  kare + «=== X321T2 …» satırı (metinler erişilebilirlik ağacından okunur, uydurma yok).
//    · testA — KARAR 164 (c): PATHS sayfası + Train kökü PATHS kartı (kilitli + ilerlemeli yolun çubuğu kilit renginde).
//    · testB — X309 I1/I2: zil listesi açılır → Ayarlar › LANGUAGE'dan dil değişir → zil yeniden açılır. Kanıt sunucu
//              günlüğünde ikinci `GET /users/<id>/notifications` (önbellek düştü). `-app_language` KULLANILMAZ (argüman
//              alanı `app_language`'ı ezer, dil değişimi görünmez); başlangıç dili sonunda geri kurulur.
//  `TEST_RUNNER_SK_DIL` en|tr (testA) · `TEST_RUNNER_SK_KARE_DIZIN` · `TEST_RUNNER_SK_ETIKET`. Perf YOK.
//

import XCTest

final class X321T2Kare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var etiket: String { env["SK_ETIKET"] ?? "sonra" }
    private var dil: String { tr ? "tr" : "en" }

    private func iz(_ s: String) { print("=== X321T2 \(etiket) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(etiket)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        iz("kare \(ad) \(Self.saat())")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(etiket)-\(ad).png"))
    }

    private static func saat() -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f.string(from: Date())
    }

    private func baslat(_ ek: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk"] + ek
        app.launch()
        sleep(7)
        return app
    }

    private func kaydir(_ app: XCUIApplication, adim: CGFloat = 0.30) {
        let w = app.windows.firstMatch
        w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.70))
            .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.70 - adim)))
    }

    private func dokun(_ app: XCUIApplication, _ adlar: [String], _ ad: String) -> Bool {
        let l = app.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", adlar)).allElementsBoundByIndex
            .filter { $0.exists && $0.isHittable }
        guard let e = l.first else { iz("\(ad): ölçülemedi (öğe yok: \(adlar.joined(separator: " / ")))"); return false }
        iz("\(ad): «\(e.label)» y\(Int(e.frame.minY))")
        e.tap()
        return true
    }

    /// Yol satırları: sayı (`biten/yayindaki`) ve kilit koşulu ağaçtan okunur.
    private func yolSatirlari(_ app: XCUIApplication, _ ad: String) {
        let l = app.descendants(matching: .any).matching(NSPredicate(format: "label MATCHES %@", ".*[0-9]+/[0-9]+.*"))
            .allElementsBoundByIndex.filter { $0.exists }
        iz("\(ad) yol satırları: " + (l.isEmpty ? "yok" : l.prefix(8).map { "«\($0.label)» y\(Int($0.frame.minY))" }.joined(separator: " | ")))
    }

    /// Dil satırında dokunmayı yalnız sağdaki daire / onay düğmesi alıyordu (`ChooseLanguageItem`; 4. koşu ölçüldü:
    /// metne dokunuş hiçbir şey yapmıyordu). X328'den beri bütün satır tek düğme (`Kucukler2017Kare.testX328`; ağaçta etiketi
    /// «Türkçe, …»); bu yardımcı daireye dokunmayı sürdürür (o da satırın parçası). Daire, satır adının hizasında pencerenin sağ kenarında.
    private func dilSec(_ app: XCUIApplication, _ hedef: String, _ ad: String) -> Bool {
        let adi = hedef == "tr" ? "Türkçe" : "English"
        let m = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label == %@ OR label BEGINSWITH %@", adi, adi + ",")).allElementsBoundByIndex
            .filter { $0.exists }
        guard let e = m.min(by: { $0.frame.minY < $1.frame.minY }) else { iz("\(ad): ölçülemedi (satır yok: \(adi))"); return false }
        let w = app.windows.firstMatch
        let nokta = CGVector(dx: w.frame.maxX - 30, dy: e.elementType == .button ? e.frame.minY + 20 : e.frame.midY + 8)
        iz("\(ad): «\(adi)» y\(Int(e.frame.minY)) → daire x\(Int(nokta.dx)) y\(Int(nokta.dy)) \(Self.saat())")
        w.coordinate(withNormalizedOffset: .zero).withOffset(nokta).tap()
        return true
    }

    func testA() {
        let app = baslat(["-app_language", dil, "-sk_dunya", "train", "-sk_pil", "train:lessons", "-sk_yol", "trainYollar"])
        yolSatirlari(app, "paths")
        kaydet("\(dil)-k164-paths")
        app.terminate()
        let kok = baslat(["-app_language", dil, "-sk_dunya", "train", "-sk_pil", "train:lessons"])
        for i in 0..<8 {
            let p = kok.staticTexts.matching(NSPredicate(format: "label IN %@", ["PATHS", "PATİKALAR"])).allElementsBoundByIndex
                .filter { $0.exists && $0.isHittable && $0.frame.minY < 520 }
            if !p.isEmpty { iz("kök PATHS kartı adım \(i) y\(Int(p[0].frame.minY))"); break }
            kaydir(kok, adim: 0.25)
            usleep(500_000)
        }
        sleep(1)
        yolSatirlari(kok, "kok")
        kaydet("\(dil)-k164-train-kok-paths")
        kok.terminate()
    }

    func testB() {
        // Train kökünden: zil (GET 1, önbellek dolar) → geri → Menü → çekmece DİL / LANGUAGE → öteki dil (`reloadApp`)
        // → yeni kökte zil (GET 2 = önbellek düştü). Kontrol (1. koşu): aynı süreçte dil değişmeden zil ikinci kez
        // açılınca günlükte yeni GET yok. Çekmece kaydırması tutmasız hızlı sürükleme (2. koşuda `swipeUp` STREAK
        // satırına dokunuş oldu); satır ekran içindeyse koordinatla dokunulur.
        var app = baslat(["-sk_dunya", "train", "-sk_pil", "train:lessons"])
        let ilk = app.buttons["Menü"].exists ? "tr" : "en"
        let ikinci = ilk == "tr" ? "en" : "tr"
        iz("başlangıç dili \(ilk) (Menü düğmesinin adından)")
        func zilAc(_ ad: String) {
            guard dokun(app, ["Notifications", "Bildirimler"], "\(ad) zil düğmesi") else { kaydet("\(ad)-olculemedi"); return }
            sleep(5)
            iz("\(ad) zil açıldı \(Self.saat())")
            kaydet(ad)
        }
        func geri() {
            let g = app.navigationBars.buttons.firstMatch
            if g.exists && g.isHittable { g.tap() } else {
                let w = app.windows.firstMatch
                w.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.5))
                    .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.85, dy: 0.5)))
            }
            sleep(2)
        }
        func cekmecedenDil(_ hedef: String, _ ad: String) -> Bool {
            guard dokun(app, ["Menu", "Menü"], "\(ad) menü") else { return false }
            sleep(2)
            let w = app.windows.firstMatch
            let boy = w.frame.height
            for adim in 0..<8 {
                let l = app.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", ["LANGUAGE", "DİL"]))
                    .allElementsBoundByIndex.filter { $0.exists }
                iz("\(ad) adım \(adim) · DİL/LANGUAGE: " + (l.isEmpty ? "yok" : l.map {
                    "«\($0.label)» y\(Int($0.frame.minY))–\(Int($0.frame.maxY)) hittable \($0.isHittable)" }.joined(separator: " ")))
                if let e = l.first(where: { $0.frame.minY > 120 && $0.frame.maxY < boy - 120 }) {
                    e.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.5)).tap()
                    sleep(3)
                    kaydet("\(ad)-dil-sayfasi")
                    guard dilSec(app, hedef, "\(ad) dil → \(hedef)") else { return false }
                    sleep(6)
                    iz("\(ad) dil değişti → \(hedef) \(Self.saat())")
                    return true
                }
                w.coordinate(withNormalizedOffset: CGVector(dx: 0.2, dy: 0.80))
                    .press(forDuration: 0, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.2, dy: 0.45)),
                           withVelocity: .fast, thenHoldForDuration: 0)
                sleep(1)
            }
            kaydet("\(ad)-cekmece-olculemedi")
            return false
        }
        zilAc("b1-zil-\(ilk)")
        geri()
        if cekmecedenDil(ikinci, "b2") {
            iz("b3 dil sonrası Menü düğmesi «\(app.buttons["Menü"].exists ? "Menü" : (app.buttons["Menu"].exists ? "Menu" : "yok"))»")
            zilAc("b3-zil-\(ikinci)")
        }
        app.terminate()
        // Başlangıç dili geri kurulur (ayrı süreç, dil sayfası doğrudan).
        app = baslat(["-sk_yol", "chooseLanguage"])
        _ = dilSec(app, ilk, "b4 dil geri → \(ilk)")
        sleep(4)
        iz("bitti · Menü düğmesi «\(app.buttons["Menü"].exists ? "Menü" : "Menu")» \(Self.saat())")
        app.terminate()
    }
}
