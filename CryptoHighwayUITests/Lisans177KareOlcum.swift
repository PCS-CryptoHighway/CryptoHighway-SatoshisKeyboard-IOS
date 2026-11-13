//
//  Lisans177KareOlcum.swift
//  CryptoHighwayUITests
//
//  X177/X178 KARESİ — açık kaynak lisansları akış onarımından sonra, EN + TR:
//  (1) sayfa (`-sk_yol openSourceLicenses`): ilk bileşen açılır, Apache-2.0 bağlantısı ortak metne iner,
//      iki kaydırmayla §4 ve iç içe (a)–(d) maddeleri görünür (asılı girinti, taraklı satır yok);
//  (2) liste SONU: sayfa sonuna kaydırılır; son metin satırının alt kenarı, ekranın altındaki cam sekme
//      çubuğu (varsa) ve pencere altıyla ölçülür — metin çubuğun altında kalıyorsa kırpılmış sayılır;
//  (3) Classic Ayarlar (`-sk_yol settings`): Gizlilik ve Politikalar kartında Terms'ten sonra lisans satırı.
//  Kare `SK_KARE_DIZIN` dizinine `<dil>-<ad>.png`; ölçümler `=== LISANS177 …` satırlarında.
//  Hiçbir şey yazmaz; sahte veri yok, görünmeyen "ölçülemedi".
//

import XCTest

final class Lisans177KareOlcum: XCTestCase {

    private func kaydet(_ ad: String, _ dil: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(ad).png"))
        }
    }

    private func ac(_ dil: String, _ ek: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-kabukProbe", "-sk_kabuk", "sk", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil] + ek
        app.launch()
        Thread.sleep(forTimeInterval: 12)
        // Taze simülatörde «2.0'da yeni» kabuk kartı her dokunuşu örter: SK'de kalan düğmeyle geçilir.
        for ad in ["TRY IT", "DENE"] where app.buttons[ad].exists {
            app.buttons[ad].tap()
            Thread.sleep(forTimeInterval: 2)
        }
        return app
    }

    private func olc(_ dil: String, satir: String, terms: String) {
        // (1) sayfa → açık bileşen → Apache ortak metni → §4 (a)–(d)
        var app = ac(dil, ["-sk_yol", "openSourceLicenses"])
        let web = app.webViews.firstMatch
        print("=== LISANS177 \(dil) webView \(web.exists ? "\(web.frame)" : "ölçülemedi (yok)") · pencere \(app.frame) ===")
        kaydet("sayfa", dil)
        // <summary> tek erişilebilirlik öğesi okunabilir («app-check 11.3.2 Apache-2.0 SPM»): etiket başıyla bulunur.
        let ilk = web.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "app-check")).firstMatch
        // Öğe ağacında görünmezse ilk satıra (sayfa karesinde y ≈ 268 pt) koordinatla dokunulur; ölçüm satırı hangisi olduğunu yazar.
        let ogeyle = ilk.exists && ilk.isHittable
        if web.exists {
            if ogeyle { ilk.tap() } else { app.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 268.0 / app.frame.height)).tap() }
            print("=== LISANS177 \(dil) ilk bileşen \(ogeyle ? "öğeyle" : "koordinatla (öğe ağacında yok)") açıldı ===")
            Thread.sleep(forTimeInterval: 1.5)
            kaydet("acik", dil)
            let bag = web.links.matching(NSPredicate(format: "label CONTAINS %@", "Apache-2.0")).firstMatch
            print("=== LISANS177 \(dil) açık bileşende Apache-2.0 bağlantısı \(bag.exists ? "var" : "ölçülemedi") ===")
            if bag.exists && bag.isHittable {
                bag.tap()
                Thread.sleep(forTimeInterval: 1.5)
                kaydet("apache", dil)
                web.swipeUp(velocity: .slow)
                web.swipeUp(velocity: .slow)
                Thread.sleep(forTimeInterval: 1.0)
                let madde = web.staticTexts["(a)"].firstMatch
                print("=== LISANS177 \(dil) Apache (a) işareti \(madde.exists ? "\(madde.frame)" : "ölçülemedi") ===")
                kaydet("apache-madde", dil)
            }
        } else {
            print("=== LISANS177 \(dil) ilk bileşen ölçülemedi ===")
        }

        // (2) liste sonu: sona dek kaydır, son metin satırını cam sekme çubuğuyla karşılaştır
        for _ in 0..<60 { web.swipeUp(velocity: .fast) }
        Thread.sleep(forTimeInterval: 1.5)
        let son = web.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "limitations under the License.")).allElementsBoundByIndex.last
        // Cam kapsül (SKAltNavigator) sistem sekme çubuğu değil: dünya tuşlarının üst kenarı ölçülür.
        let tuslar = ["Fun", "Train", "Keyboard", "Signal", "Pro"].map { app.buttons[$0].firstMatch }.filter { $0.exists }
        let sonY = son.map { $0.frame.maxY }
        let cubukY: CGFloat? = tuslar.isEmpty ? nil : tuslar.map { $0.frame.minY }.min()
        let kirpik = (sonY != nil && cubukY != nil) ? (sonY! > cubukY!) : nil
        print("=== LISANS177 \(dil) liste sonu son satır maxY \(sonY.map { "\($0)" } ?? "ölçülemedi") · sekme çubuğu minY \(cubukY.map { "\($0)" } ?? "yok") · webView maxY \(web.frame.maxY) · pencere maxY \(app.frame.maxY) · kırpık \(kirpik.map { $0 ? "EVET" : "hayır" } ?? "çubuk yok → webView içinde") ===")
        kaydet("son", dil)
        app.terminate()

        // (3) Classic Ayarlar: lisans satırı Terms'ten sonra
        app = ac(dil, ["-sk_yol", "settings"])
        let s = app.staticTexts[satir].firstMatch
        var kaydirma = 0
        while !(s.exists && s.isHittable && s.frame.maxY < app.frame.maxY * 0.8) && kaydirma < 10 {
            app.swipeUp(velocity: .slow)
            Thread.sleep(forTimeInterval: 0.6)
            kaydirma += 1
        }
        let t = app.staticTexts[terms].firstMatch
        print("=== LISANS177 \(dil) Classic Ayarlar \(satir) \(s.exists ? "\(s.frame)" : "ölçülemedi") · \(terms) \(t.exists ? "\(t.frame)" : "yok") · kaydırma \(kaydirma) ===")
        kaydet("classic-ayarlar", dil)
        app.terminate()
    }

    func testLisans177EN() { olc("en", satir: "Open Source Licenses", terms: "Terms of Use") }

    func testLisans177TR() { olc("tr", satir: "Açık Kaynak Lisansları", terms: "Kullanım Şartları") }
}
