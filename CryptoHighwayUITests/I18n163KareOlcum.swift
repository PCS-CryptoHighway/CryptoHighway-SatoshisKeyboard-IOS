//
//  I18n163KareOlcum.swift
//  CryptoHighwayUITests
//
//  i18n 163 KARESİ — oyuncunun gördüğü yoldan, EN + TR:
//   · uyanış bağlama teklifi (`-skBeat connect`): düğme "Connect account" /
//     "Hesabı bağla" (web Blok 160 ile aynı söz)
//   · Activity › ExtrasNav: Order Presence alt satırı + halk adı, GAME MODULES
//     "DŌJŌ LIVE/CANLI" çipi, Daily Challenge sayacı
//   · Games hub "LIVE/CANLI" çipleri
//   · Day Ledger › WHAT IT PAYS basamak başlığının VoiceOver etiketi
//     (`whatRemains.a11y.rung`)
//  Sahte veri YOK: kart kendi kapısıyla (sunucu `available`) görünür ya da
//  görünmez; görünmeyen "ölçülemedi" diye günlüğe yazılır.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`)
//  dizinine `<dil>-<ad>.png`; ölçümler `=== I18N163 …` satırlarında günlükte.
//  Önkoşul: oturumlu sim klonu (SK-m1c emsali), yerel API.
//

import XCTest

final class I18n163KareOlcum: XCTestCase {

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

    private func baslat(_ dil: String, _ ek: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil] + ek
        app.launch()
        return app
    }

    private func oge(_ app: XCUIApplication, _ yuklem: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: yuklem)).firstMatch
    }

    /// Aşağı kaydırarak öğeyi görünür alana getirir (en çok `kez` kaydırma).
    private func bul(_ app: XCUIApplication, _ yuklem: String, kez: Int = 8) -> XCUIElement? {
        let e = oge(app, yuklem)
        for _ in 0...kez {
            if e.exists && e.isHittable { return e }
            if e.exists, e.frame.minY > 0, e.frame.maxY < app.frame.maxY - 90 { return e }
            app.swipeUp(velocity: .slow)
            Thread.sleep(forTimeInterval: 1.2)
        }
        return e.exists ? e : nil
    }

    private func olc(_ ad: String, _ dil: String, _ e: XCUIElement?) {
        print("=== I18N163 \(dil) \(ad): \(e.map { "«\($0.label)»" } ?? "ölçülemedi (öğe yok)") ===")
    }

    // MARK: - Uyanış bağlama teklifi

    private func baglanti(_ dil: String) {
        let app = baslat(dil, ["-skBeat", "connect"])
        let yuklem = dil == "tr" ? "label CONTAINS[c] 'Hesabı bağla'" : "label CONTAINS[c] 'Connect account'"
        let e = oge(app, yuklem)
        _ = e.waitForExistence(timeout: 30)
        Thread.sleep(forTimeInterval: 2)
        olc("baglanti-dugme", dil, e.exists ? e : nil)
        let baslik = oge(app, dil == "tr" ? "label CONTAINS[c] 'koru'" : "label CONTAINS[c] 'Keep your gold'")
        olc("baglanti-baslik", dil, baslik.exists ? baslik : nil)
        kaydet("uyanis-baglanti", dil)
        app.terminate()
    }

    // MARK: - Activity › ExtrasNav

    private func activity(_ dil: String) {
        let app = baslat(dil, ["-uiProbe", "activity"])
        Thread.sleep(forTimeInterval: 14)
        kaydet("activity-ust", dil)
        let order = bul(app, dil == "tr"
            ? "label CONTAINS[c] \"Order'ın #\""
            : "label CONTAINS[c] 'your order #'")
        olc("order-alt-satir", dil, order)
        let halk = oge(app, dil == "tr" ? "label BEGINSWITH 'SEN · '" : "label BEGINSWITH 'YOU · '")
        olc("order-halk", dil, halk.exists ? halk : nil)
        if order != nil { kaydet("activity-order", dil) }
        let gunluk = oge(app, dil == "tr" ? "label == 'EŞİTLENİYOR'" : "label == 'SYNCING'")
        olc("daily-sayac-yukleniyor", dil, gunluk.exists ? gunluk : nil)
        let dojo = bul(app, "label BEGINSWITH 'DŌJŌ '", kez: 10)
        olc("dojo-cip", dil, dojo)
        if dojo != nil { kaydet("activity-dojo", dil) }
        print("=== I18N163 \(dil) AGAC BASLA ===")
        print(app.debugDescription)
        print("=== I18N163 \(dil) AGAC BITTI ===")
        app.terminate()
    }

    // MARK: - Games hub

    private func hub(_ dil: String) {
        let app = baslat(dil, ["-uiProbe", "gameshub"])
        Thread.sleep(forTimeInterval: 12)
        let cip = oge(app, dil == "tr" ? "label == 'CANLI'" : "label == 'LIVE'")
        olc("hub-cip", dil, cip.exists ? cip : nil)
        kaydet("gameshub", dil)
        app.terminate()
    }

    // MARK: - Day Ledger › basamak a11y

    private func basamak(_ dil: String) {
        let app = baslat(dil, ["-uiProbe", "dayledger"])
        Thread.sleep(forTimeInterval: 12)
        let e = bul(app, dil == "tr" ? "label CONTAINS 'basamağı. '" : "label BEGINSWITH 'Rung '", kez: 12)
        olc("basamak-a11y", dil, e)
        if e != nil { kaydet("dayledger-basamak", dil) }
        app.terminate()
    }

    func testBaglantiEN() { baglanti("en") }
    func testBaglantiTR() { baglanti("tr") }
    func testActivityEN() { activity("en") }
    func testActivityTR() { activity("tr") }
    func testHubEN() { hub("en") }
    func testHubTR() { hub("tr") }
    func testBasamakEN() { basamak("en") }
    func testBasamakTR() { basamak("tr") }
}
