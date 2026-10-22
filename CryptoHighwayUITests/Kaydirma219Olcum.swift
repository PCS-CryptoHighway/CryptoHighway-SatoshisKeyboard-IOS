//
//  Kaydirma219Olcum.swift
//  CryptoHighwayUITests
//
//  KAYDIRMA PROBU 219 — TF 2010'un "ölçülemedi" kalan iki maddesi:
//  kaydırma ve dokunma. Oyuncunun yolundan, EN + TR:
//   · argümanla yalnız kabuk seçilir (`-sk_kabuk sk` = Ayarlar › Mode'un
//     yazdığı kalıcı değer); ekranlara GERÇEK dokunuşla gidilir — Release'te
//     `-sk_yol` derlenmez.
//   · beş dünya (alt navigatör) · her dünyanın rayı yatay · içerik dikey ·
//     Fun › TERMINAL kökü + EVENTS · Pro › ACTIVITY · ITEM TERMINAL ·
//     LIVE EVENTS.
//  Hang sayımı testin işi değil: uygulamanın PID'ine bağlanan `xctrace`
//  (Time Profiler + Hangs) izinden okunur (`scripts/kaydirma-olc.sh`). Test her adımın duvar
//  saatini `=== KAYDIRMA219 …` satırına basar; okuyucu izi adımlara böler.
//  Dokunma: dokunuş penceresi (dokunuş + 2,5 s) hang/blok olarak; alt
//  navigatörde ek olarak dokunuştan "Selected"a duvar süresi (XCUITest
//  yoklaması — üst sınır, kare süresi değil).
//  Sahte veri YOK. Bulunamayan öğe "ölçülemedi" diye günlüğe yazılır.
//
//  Kare `SK_KARE_DIZIN` (runner ortamı) dizinine `<dil>-<ad>.png`.
//

import XCTest

final class Kaydirma219Olcum: XCTestCase {

    private var dil = "en"

    private func baslat(_ dil: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-sk_kabuk", "sk", "-app_language", dil]
        // Blok 365 · K4: ölçüm anahtarları runner ortamından (`TEST_RUNNER_SK_K4=a,b`)
        // uygulamaya `-sk_k4 a,b` olarak geçer; yoksa argüman eklenmez (ürün yolu).
        if let k4 = ProcessInfo.processInfo.environment["SK_K4"], !k4.isEmpty {
            app.launchArguments += ["-sk_k4", k4]
        }
        app.launch()
        return app
    }

    private func damga(_ adim: String, _ not: String = "") {
        let t = String(format: "%.3f", Date().timeIntervalSince1970)
        let satir = "=== KAYDIRMA219 \(dil) \(adim) t=\(t)\(not.isEmpty ? "" : " · " + not) ==="
        print(satir)
        // Blok 301: aynı damga anında dosyaya da (`SK_KARE_DIZIN/<dil>-damga.txt`,
        // satır satır, kapat-aç) — ölçüm betiği System Trace kaydını belirli
        // bir damgada BAŞLATIP başka bir damgada DURDURUR; xcodebuild günlüğü
        // tamponlu olduğundan tetik oradan okunamaz. Sahte damga yok: test
        // yazmadıysa dosya yoktur.
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            let yol = URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-damga.txt")
            if let h = try? FileHandle(forWritingTo: yol) {
                h.seekToEndOfFile(); h.write(Data((satir + "\n").utf8)); try? h.close()
            } else {
                try? (satir + "\n").write(to: yol, atomically: true, encoding: .utf8)
            }
        }
    }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(ad).png"))
        }
    }

    /// Parmak sürüklemesi (hızlı fırlatma): kaydırma görünümünün gerçek
    /// momentum yolu. Koordinat ekran oranıdır.
    private func surukle(_ app: XCUIApplication, _ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat) {
        let a = app.coordinate(withNormalizedOffset: CGVector(dx: x0, dy: y0))
        let b = app.coordinate(withNormalizedOffset: CGVector(dx: x1, dy: y1))
        a.press(forDuration: 0.05, thenDragTo: b, withVelocity: .fast, thenHoldForDuration: 0)
    }

    private func dikey(_ app: XCUIApplication, _ ad: String, kez: Int = 4) {
        damga("\(ad)-dikey-bas")
        for _ in 0..<kez { surukle(app, 0.5, 0.78, 0.5, 0.32) }
        for _ in 0..<kez { surukle(app, 0.5, 0.32, 0.5, 0.78) }
        Thread.sleep(forTimeInterval: 1.5)
        damga("\(ad)-dikey-son")
    }

    /// Ray (y ≈ 0,136): sola iki, sağa iki fırlatma.
    private func ray(_ app: XCUIApplication, _ ad: String) {
        damga("\(ad)-ray-bas")
        for _ in 0..<2 { surukle(app, 0.85, 0.136, 0.15, 0.136) }
        for _ in 0..<2 { surukle(app, 0.15, 0.136, 0.85, 0.136) }
        Thread.sleep(forTimeInterval: 1.0)
        damga("\(ad)-ray-son")
    }

    private func dugme(_ app: XCUIApplication, _ etiketler: [String]) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label IN %@", etiketler)).firstMatch
    }

    /// Öğe ekranın içinde mi (rayda ekran dışı çipin `isHittable`ı hata atar).
    private func ekranda(_ app: XCUIElement, _ d: XCUIElement) -> Bool {
        guard d.exists else { return false }
        let f = d.frame, w = app.frame.width
        return f.width > 0 && f.minX >= 0 && f.maxX <= w
    }

    /// Dokun → `Selected` olana dek duvar süresi (yalnız alt navigatör bu izi
    /// taşır; ray çipinde iz okunmuyor → "ölçülemedi", yanıt hang/blok
    /// penceresinden okunur). Rayda görünmüyorsa önce rayı kaydırır
    /// (oyuncunun yaptığı gibi).
    @discardableResult
    private func dokun(_ app: XCUIApplication, _ ad: String, _ etiketler: [String], rayda: Bool = false) -> Bool {
        let d = dugme(app, etiketler)
        if rayda {
            var i = 0
            while !ekranda(app, d) && i < 8 { surukle(app, 0.85, 0.136, 0.45, 0.136); i += 1 }
        }
        guard ekranda(app, d) else {
            damga("\(ad)-dokun", "ölçülemedi (öğe ekranda yok: \(etiketler))")
            return false
        }
        damga("\(ad)-dokun-bas")
        let t0 = Date()
        d.tap()
        var not = ""
        if rayda {
            not = "dokunuş → Selected ölçülemedi (çip izi yok)"
        } else {
            let secildi = d.wait(for: \.isSelected, toEqual: true, timeout: 5)
            let ms = Int(Date().timeIntervalSince(t0) * 1000)
            not = secildi ? "dokunuş → Selected \(ms) ms (XCUITest yoklaması dahil)" : "Selected gelmedi (\(ms) ms)"
        }
        Thread.sleep(forTimeInterval: 2.5)
        damga("\(ad)-dokun-son", not)
        return true
    }

    private func senaryo(_ dil: String) {
        self.dil = dil
        let app = baslat(dil)
        damga("acilis")
        // Açılış takılması bu probun konusu değil (207); kök otursun.
        Thread.sleep(forTimeInterval: 20)
        damga("acilis-son")
        // Blok 371 · Ö7-e kontrol koşusu (R3): runner ortamı
        // `TEST_RUNNER_SK_K4_SENARYO=train-truemind` verirse yalnız Train ›
        // LESSONS › TRUE MIND yolu koşar. Ortam değişkeni yoksa senaryo aynen.
        if ProcessInfo.processInfo.environment["SK_K4_SENARYO"] == "train-truemind" {
            trainTrueMind(app)
            return
        }
        kaydet("fun-terminal")

        // Fun › TERMINAL kökü
        dikey(app, "fun-terminal", kez: 5)
        ray(app, "fun")
        if dokun(app, "fun-events", ["EVENTS", "ETKİNLİKLER"], rayda: true) {
            kaydet("fun-events")
            dikey(app, "fun-events")
        }

        // Beş dünya: navigatör dokunuşu + ray + içerik
        for (ad, etiket) in [("train", "Train"), ("keyboard", "Keyboard"), ("signal", "Signal"), ("fun", "Fun")] {
            if dokun(app, "dunya-\(ad)", [etiket]) {
                ray(app, ad)
                dikey(app, ad)
            }
        }
        guard dokun(app, "dunya-pro", ["Pro"]) else { app.terminate(); return }
        ray(app, "pro")
        for (ad, etiketler) in [("pro-activity", ["ACTIVITY", "AKTİVİTE"]),
                                ("pro-itemterminal", ["ITEM TERMINAL"]),
                                ("pro-liveevents", ["LIVE EVENTS", "CANLI ETKİNLİKLER"])] {
            if dokun(app, ad, etiketler, rayda: true) {
                kaydet(ad)
                // Blok 365 · K4: ablation koşusunda (`TEST_RUNNER_SK_K4_KISA=1`) iz
                // penceresi `pro-activity-dokun-son`da bittiği için senaryo orada
                // kapanır (iz yazımı sırasında Mac'e ek yük binmesin); uygulamanın
                // 6 s'lik Ö7 sayaç penceresi dosyaya yazılsın diye 5 s beklenir.
                // Ortam değişkeni yoksa senaryo aynen.
                if ad == "pro-activity", ProcessInfo.processInfo.environment["SK_K4_KISA"] == "1" {
                    Thread.sleep(forTimeInterval: 5)
                    break
                }
                dikey(app, ad, kez: 5)
            }
        }
        damga("bitti")
        app.terminate()
    }

    /// Blok 371 · Ö7-e R3 kontrolü (mimari not `IOS-O7E-TASK-CIFT-MIMARI-NOTU.md` §8):
    /// Train dünyası → LESSONS pili → TRUE MIND çipi. Aynı `ActivityView` aynı
    /// TabView / NavigationStack / `AnyView` yolundan açılır; `cubukIcerikte`
    /// Train'de hep false (`SKUstCamYuvasi` dalı dönmez). İz penceresi
    /// `train-lessons-dokun-son` → `train-truemind-dokun-son`; uygulamanın 6 s'lik
    /// sayaç penceresi dosyaya yazılsın diye 5 s beklenir.
    private func trainTrueMind(_ app: XCUIApplication) {
        guard dokun(app, "dunya-train", ["Train"]),
              dokun(app, "train-lessons", ["LESSONS", "DERSLER"]) else { app.terminate(); return }
        if dokun(app, "train-truemind", ["TRUE MIND"], rayda: true) {
            kaydet("train-truemind")
            Thread.sleep(forTimeInterval: 5)
        }
        damga("bitti")
        app.terminate()
    }

    // Dil başına ayrı test: ölçüm betiği her açılışın PID'ine ayrı bağlanır.
    func testKaydirmaEN() { senaryo("en") }
    func testKaydirmaTR() { senaryo("tr") }
}
