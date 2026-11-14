//
//  X248KareOlcum.swift
//  CryptoHighwayUITests
//
//  X248 + X249 KARESİ (TF 2017 öncesi onarım), oyuncunun yolundan, EN + TR:
//   · SK Fun › Terminal: BTC → ETH → JUP geçişi; geçişin hemen ardından (eski coinin
//     eksen sayıları kalıyor mu, «Grafik yükleniyor…» çıkıyor mu) ve oturduktan sonra
//     (zaman ekseninin uç etiketleri, fiyat ekseninin üst sayısı).
//   · JUP sessizken: başlık ↔ grafik «son görülen» sözleri, çipin adı ve genişliği.
//  Sahne GERÇEK: yerel API'nin `/market/klines` verisi ve WS hâli neyse o. Sahte veri YOK.
//  Görünmeyen öğe «ölçülemedi» diye günlüğe yazılır.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`) dizinine
//  `<dil>-<ad>.png`; ölçümler `=== X248 …` satırlarında günlükte.
//

import XCTest

final class X248KareOlcum: XCTestCase {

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

    private func baslat(_ dil: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil]
        app.launch()
        return app
    }

    private func oge(_ app: XCUIApplication, _ yuklem: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: yuklem)).firstMatch
    }

    /// Sözün tamamı (ilk eşleşen öğe) ya da «ölçülemedi».
    private func olc(_ ad: String, _ dil: String, _ e: XCUIElement) {
        print("=== X248 \(dil) \(ad): \(e.exists ? "«\(e.label)»" : "ölçülemedi (öğe yok)") ===")
    }

    /// Çipin genişliği (pt) — S10: tazelik yazısına geçince değişmemeli.
    private func cip(_ ad: String, _ dil: String, _ app: XCUIApplication, _ sembol: String, _ adi: String) {
        let e = oge(app, "label == '\(adi) \(sembol)'")
        print("=== X248 \(dil) \(ad): \(e.exists ? "genişlik \(Int(e.frame.width.rounded())) pt · x \(Int(e.frame.minX.rounded()))" : "ölçülemedi (öğe yok)") ===")
    }

    private func sozler(_ ad: String, _ dil: String, _ app: XCUIApplication) {
        let onek = dil == "tr" ? "son görülen" : "last seen"
        let hepsi = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] %@", onek)).allElementsBoundByIndex
        if hepsi.isEmpty { print("=== X248 \(dil) \(ad): son görülen sözü yok ===") }
        for (i, e) in hepsi.enumerated() where e.exists {
            print("=== X248 \(dil) \(ad) [\(i)] y \(Int(e.frame.minY.rounded())): «\(e.label)» ===")
        }
    }

    private func sec(_ app: XCUIApplication, _ sembol: String, _ adi: String) -> Bool {
        let e = oge(app, "label == '\(adi) \(sembol)'")
        guard e.waitForExistence(timeout: 5) else { return false }
        e.tap()
        return true
    }

    private func kos(_ dil: String) {
        let app = baslat(dil)
        // Bağlanma penceresi en çok 8 sn; grafik isteği geri çekilmeyle yeniden dener (Grafik258 ölçümü).
        Thread.sleep(forTimeInterval: 30)
        kaydet("btc", dil)
        print("=== X248 \(dil) eth-secildi: \(sec(app, "ETH", "ETHEREUM")) ===")
        kaydet("eth-gecis", dil)
        Thread.sleep(forTimeInterval: 12)
        kaydet("eth", dil)
        // S1 · S6: uç etiket saate bağlı (etiket kenara denk gelince) — grafikte yatay kaydırmalarla zaman dilimi kenardan
        // geçer; her adımın karesi. 40 pt ≈ 11 mum; 30 dk'lık etiket aralığı ≈ 108 pt → 8 adımın kalanları ≤ 16 pt
        // aralıklı, kenar bölgesine en az bir kez düşer. Yavaş sürükleme + sonda bekleme: atalet kaydırması yok.
        // Dikey konum 240 pt grafik alanının ortası (başlık kartının altı; 11 pt'lik ilk deneme grafiği oynatmadı).
        let kok = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0))
        for i in 1...8 {
            kok.withOffset(CGVector(dx: 120, dy: 420)).press(forDuration: 0.1,
                                                              thenDragTo: kok.withOffset(CGVector(dx: 160, dy: 420)),
                                                              withVelocity: .slow, thenHoldForDuration: 0.3)
            Thread.sleep(forTimeInterval: 1.2)
            kaydet("eth-kaydir-\(i)", dil)
        }
        // X255 S4: iki parmakla büyütme (grafiğin web görünümü; LWC `handleScale.pinch` varsayılanı).
        let web = app.webViews.firstMatch
        print("=== X248 \(dil) web-gorunumu: \(web.exists) ===")
        if web.exists {
            web.pinch(withScale: 2.5, velocity: 1.5)
            Thread.sleep(forTimeInterval: 1.5)
            kaydet("eth-buyutme", dil)
        }
        cip("jup-cip-once", dil, app, "JUP", "JUPITER")
        print("=== X248 \(dil) jup-secildi: \(sec(app, "JUP", "JUPITER")) ===")
        kaydet("jup-gecis", dil)
        cip("jup-cip-gecis", dil, app, "JUP", "JUPITER")
        Thread.sleep(forTimeInterval: 12)
        kaydet("jup", dil)
        sozler("jup-sozler-12sn", dil, app)
        cip("jup-cip-12sn", dil, app, "JUP", "JUPITER")
        olc("rozet-son-islem", dil, oge(app, dil == "tr" ? "label == 'SON İŞLEM'" : "label == 'LAST TRADE'"))
        Thread.sleep(forTimeInterval: 25)
        kaydet("jup-sessiz", dil)
        sozler("jup-sozler-37sn", dil, app)
        cip("jup-cip-37sn", dil, app, "JUP", "JUPITER")
        // X255 (1 · 2 · 3): Pro sekmesinin grafiği (Classic `CryptoView`): eksen adımı, filigran, kaydırırken canlı etiket.
        let pro = oge(app, "label == 'Pro'")
        print("=== X248 \(dil) pro-sekmesi: \(pro.exists) ===")
        if pro.exists {
            pro.tap()
            Thread.sleep(forTimeInterval: 15)
            kaydet("pro", dil)
            for i in 1...4 {
                kok.withOffset(CGVector(dx: 120, dy: 520)).press(forDuration: 0.1,
                                                                  thenDragTo: kok.withOffset(CGVector(dx: 160, dy: 520)),
                                                                  withVelocity: .slow, thenHoldForDuration: 0.3)
                Thread.sleep(forTimeInterval: 1.2)
                kaydet("pro-kaydir-\(i)", dil)
            }
        }
        app.terminate()
    }

    func testX248EN() { kos("en") }
    func testX248TR() { kos("tr") }
}
