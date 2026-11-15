//
//  X287KareOlcum.swift
//  CryptoHighwayUITests
//
//  X287 KARESİ (TF 2017 öncesi), oyuncunun yolundan, `SK_DIL` (en | tr), `SK_ETIKET` (once | sonra):
//   · testB102 — SK Fun › Terminal: grafik ekran dışına kaydırılır, dakika sınırı gizliyken geçer (≈ 30 sn), geri
//     gelinir; geri gelişten +1 … +45 sn kareler. Aynı anda Binance'in herkese açık 1 dk mumu (gerçek açılış) günlüğe.
//   · testRozet — PİYASALAR rozeti: dört coin; JUP seçilince (sessiz coin) rozet ve çipler.
//   · testP01 — Train › P01 «Çıkışlarını seç»: tur yokken başlık fiyatı ↔ grafik etiketi, farklı anlarda dört kare.
//  Sahne GERÇEK: yerel API + canlı WS neyse o. Sahte veri YOK. Görünmeyen öğe «ölçülemedi» diye günlüğe.
//  Kare `SK_KARE_DIZIN` (runner ortamında `TEST_RUNNER_SK_KARE_DIZIN`) dizinine `<etiket>-<dil>-<ad>.png`.
//

import XCTest

final class X287KareOlcum: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var dil: String { env["SK_DIL"] ?? "en" }
    private var etiket: String { env["SK_ETIKET"] ?? "kare" }

    private func iz(_ s: String) { print("=== X287 \(etiket) \(dil) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        iz("kare \(ad) \(Self.saat())")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(etiket)-\(dil)-\(ad).png"))
    }

    private static func saat() -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss.S"
        return f.string(from: Date())
    }

    private func baslat() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk", "-app_language", dil]
        app.launch()
        sleep(4)
        return app
    }

    private func oge(_ app: XCUIApplication, _ yuklem: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: yuklem)).firstMatch
    }

    private func kaydir(_ app: XCUIApplication, yukari: Bool = true, adim: CGFloat = 0.40) {
        let w = app.windows.firstMatch
        let x = 4 / max(1, w.frame.width)
        let bas: CGFloat = yukari ? 0.80 : 0.20
        w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas))
            .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas + (yukari ? -adim : adim))))
    }

    /// Binance'in herkese açık son üç 1 dk mumu (açılış anı · açılış · kapanış) — karenin gerçek referansı.
    private func binance(_ ad: String) {
        guard let url = URL(string: "https://data-api.binance.vision/api/v3/klines?symbol=BTCUSDT&interval=1m&limit=3") else { return }
        let s = DispatchSemaphore(value: 0)
        var satir = "ölçülemedi"
        URLSession.shared.dataTask(with: url) { d, _, _ in
            if let d, let a = try? JSONSerialization.jsonObject(with: d) as? [[Any]] {
                let f = DateFormatter()
                f.dateFormat = "HH:mm"
                satir = a.map { m in
                    let t = Date(timeIntervalSince1970: ((m[0] as? Double) ?? Double((m[0] as? Int) ?? 0)) / 1000)
                    return "\(f.string(from: t)) O \(m[1]) H \(m[2]) L \(m[3]) C \(m[4])"
                }.joined(separator: " | ")
            }
            s.signal()
        }.resume()
        _ = s.wait(timeout: .now() + 8)
        iz("binance \(ad): \(satir)")
    }

    private func rozetler(_ ad: String, _ app: XCUIApplication) {
        let sozler = ["LIVE", "CANLI", "CONNECTING", "BAĞLANIYOR", "OFFLINE", "ÇEVRİMDIŞI", "LAST TRADE", "SON İŞLEM"]
        let l = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label IN %@ OR label ENDSWITH ' OFFLINE' OR label ENDSWITH ' ÇEVRİMDIŞI'", sozler))
            .allElementsBoundByIndex.filter { $0.exists }
        iz("rozet \(ad): " + (l.isEmpty ? "ölçülemedi (rozet yok)" : l.map { "y\(Int($0.frame.minY)) «\($0.label)»" }.joined(separator: " · ")))
    }

    private func sec(_ app: XCUIApplication, _ sembol: String, _ adi: String) -> Bool {
        let e = oge(app, "label == '\(adi) \(sembol)'")
        guard e.waitForExistence(timeout: 5) else { return false }
        e.tap()
        return true
    }

    func testB102() {
        let app = baslat()
        sleep(16)
        kaydet("b102-0-acilis")
        // Dakika sınırı GİZLİYKEN geçsin: saniye 35–48 arasında gizle, sonraki dakikanın 12. saniyesinde geri gel.
        var n = 0
        while n < 60 {
            let s = Calendar.current.component(.second, from: Date())
            if (35...48).contains(s) { break }
            sleep(1); n += 1
        }
        kaydir(app); usleep(400_000); kaydir(app)
        sleep(1)
        kaydet("b102-1-gizli")
        iz("gizlendi \(Self.saat())")
        var g = 0
        while g < 90 {
            let s = Calendar.current.component(.second, from: Date())
            if g > 15, (12...14).contains(s) { break }
            sleep(1); g += 1
        }
        kaydir(app, yukari: false); usleep(400_000); kaydir(app, yukari: false)
        iz("geri geldi \(Self.saat()) · gizli \(g + 1) sn")
        // Son mumlar okunsun: grafiği iki parmakla büyüt (LWC `handleScale.pinch`); otomatik ölçek görünen mumlara oturur.
        let web = app.webViews.firstMatch
        if web.waitForExistence(timeout: 2) {
            web.pinch(withScale: 4, velocity: 2)
            // Büyütme ortadan olur: en yeni mumlara (sağ kenar) sürükle; LWC son mumdan öteye kaymaz.
            let f = web.frame
            let kok = app.coordinate(withNormalizedOffset: .zero)
            for _ in 0..<5 {
                kok.withOffset(CGVector(dx: f.maxX - 60, dy: f.midY)).press(forDuration: 0.05,
                    thenDragTo: kok.withOffset(CGVector(dx: f.minX + 30, dy: f.midY)), withVelocity: .fast, thenHoldForDuration: 0)
                usleep(300_000)
            }
        } else { iz("ölçülemedi: grafik web görünümü yok") }
        for (i, sn) in [1, 4, 10, 20, 30, 45].enumerated() {
            let once = i == 0 ? 0 : [1, 4, 10, 20, 30, 45][i - 1]
            sleep(UInt32(sn - once))
            kaydet("b102-2-geri-\(sn)sn")
            if sn == 4 || sn == 30 || sn == 45 { binance("+\(sn)sn") }
        }
        app.terminate()
    }

    func testRozet() {
        let app = baslat()
        sleep(16)
        rozetler("dort-coin", app)
        kaydet("rozet-0-dort-coin")
        iz("jup seçildi: \(sec(app, "JUP", "JUPITER"))")
        sleep(12)
        rozetler("jup-12sn", app)
        kaydet("rozet-1-jup-12sn")
        sleep(18)
        rozetler("jup-30sn", app)
        kaydet("rozet-2-jup-30sn")
        iz("btc seçildi: \(sec(app, "BTC", "BITCOIN"))")
        app.terminate()
    }

    /// B108 karesi (X287 kalem 4): LONG formunda kâr al «1» (yanlış taraf) — grafik ölçeği. Form alanı belge sırasıyla
    /// (teminat 0 · kâr al 1); klavye «Done» ile kapanır; grafik + form üst yarıda.
    func testOnizlemeOlcek() {
        let app = baslat()
        sleep(14)
        kaydet("b108-0-bos")
        let boy = app.windows.firstMatch.frame.height
        guard app.textFields.count > 1 else { kaydet("b108-alan-yok"); iz("ölçülemedi: form alanı yok"); app.terminate(); return }
        let tp = app.textFields.element(boundBy: 1)
        var n = 0
        while !(tp.isHittable && tp.frame.maxY < boy * 0.65) && n < 12 { kaydir(app, adim: 0.15); usleep(400_000); n += 1 }
        tp.tap()
        usleep(400_000)
        tp.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 12) + "1")
        let bitti = app.buttons.matching(NSPredicate(format: "label IN %@", ["Done", "DONE", "TAMAM", "Bitti", "BİTTİ"])).firstMatch
        if bitti.exists { bitti.tap() }
        sleep(2)
        // Grafik başlığı görünene dek yukarı (grafik + yanlış taraf yazısı + form aynı karede).
        let web = app.webViews.firstMatch
        var k = 0
        while web.exists && web.frame.minY < 120 && k < 8 { kaydir(app, yukari: false, adim: 0.10); usleep(400_000); k += 1 }
        sleep(6)
        iz("b108 kâr al: «\(tp.value as? String ?? "?")» · grafik y \(Int(web.frame.minY))")
        kaydet("b108-1-tp1-8sn")
        tp.tap()
        usleep(400_000)
        tp.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 12))
        if bitti.exists { bitti.tap() }
        app.terminate()
    }

    func testP01() {
        let app = baslat()
        // Alt sekme: etiket rozet taşıyabilir («Train, 4») → en alttaki eşleşen öğe (X267 emsali).
        var w = 0
        func sekme() -> XCUIElement? {
            app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Train' OR label BEGINSWITH 'Train,'"))
                .allElementsBoundByIndex.filter { $0.exists && $0.isHittable }.max(by: { $0.frame.minY < $1.frame.minY })
        }
        while sekme() == nil && w < 20 { sleep(1); w += 1 }
        guard let train = sekme() else { kaydet("p01-kok"); iz("ölçülemedi: Train sekmesi yok"); return }
        train.tap()
        sleep(3)
        let baslik = dil == "tr" ? "Çıkışlarını seç" : "Pick your exits"
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] %@", baslik)).firstMatch
        for _ in 0..<3 {
            for _ in 0..<8 { kaydir(app, yukari: false, adim: 0.30); usleep(250_000) }
            let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
                .filter { $0.isHittable }
            if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
            var n = 0
            while !kart.exists && n < 16 { kaydir(app, adim: 0.30); sleep(1); n += 1 }
            if kart.exists { break }
        }
        guard kart.exists else { kaydet("p01-liste"); iz("ölçülemedi: P01 kartı yok"); return }
        let yari = app.windows.firstMatch.frame.height * 0.6
        var k = 0
        while kart.frame.minY > yari && k < 6 { kaydir(app, adim: 0.30); sleep(1); k += 1 }
        while kart.frame.minY < 120 && k < 10 { kaydir(app, yukari: false, adim: 0.30); sleep(1); k += 1 }
        let tus = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT", "CONTINUE", "DEVAM", "DEVAM ET"]))
            .allElementsBoundByIndex
            .filter { $0.frame.minY > kart.frame.minY }.min(by: { $0.frame.minY < $1.frame.minY })
        if let tus { tus.tap() } else { kart.tap() }
        sleep(10)
        for i in 1...4 {
            let f = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH '$'")).allElementsBoundByIndex
                .filter { $0.exists && $0.frame.minY > 0 }.min(by: { $0.frame.minY < $1.frame.minY })
            iz("p01 başlık \(i): \(f.map { "y\(Int($0.frame.minY)) «\($0.label)»" } ?? "ölçülemedi")")
            kaydet("p01-\(i)")
            sleep(i == 2 ? 7 : 3)
        }
        app.terminate()
    }
}
