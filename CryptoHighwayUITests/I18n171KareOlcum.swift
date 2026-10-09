//
//  I18n171KareOlcum.swift
//  CryptoHighwayUITests
//
//  i18n 171 KARESİ — oyuncunun gördüğü yoldan, EN + TR:
//   · Daily Challenge ekranı (`-uiProbe daily`): reset sayacı saat çözülene
//     kadar "SYNCING" / "EŞİTLENİYOR" (`daily.card.syncing`), sonra saat
//   · Fight Arena kapısı (`-uiProbe dojo`) › Stance Chamber: kuşanılı çipi
//     "EQUIPPED" / "KUŞANILI" + stil imzası; bir bout sonucu (FIRST CLEAR ·
//     NEW BEST · PERFECT/HIT/MISS)
//   · uyanış bağlama teklifi (`-skBeat connect`): "Connect account" /
//     "Hesabı bağla"
//  Sahte veri YOK: sayaç yalnız gerçek yükleme anında görünür; bout gerçek
//  sunucuda oynanır. Görünmeyen "ölçülemedi" diye günlüğe yazılır.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`)
//  dizinine `<dil>-<ad>.png`; ölçümler `=== I18N171 …` satırlarında günlükte.
//  Önkoşul: oturumlu sim klonu (SK-m1c emsali), yerel API.
//

import XCTest

final class I18n171KareOlcum: XCTestCase {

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

    private func olc(_ ad: String, _ dil: String, _ e: XCUIElement?) {
        print("=== I18N171 \(dil) \(ad): \(e.map { "«\($0.label)»" } ?? "ölçülemedi (öğe yok)") ===")
    }

    // MARK: - Daily Challenge sayacı

    private func daily(_ dil: String) {
        let app = baslat(dil, ["-uiProbe", "daily"])
        let sync = oge(app, dil == "tr" ? "label == 'EŞİTLENİYOR'" : "label == 'SYNCING'")
        let eski = oge(app, dil == "tr" ? "label == 'SYNCING'" : "label == 'EŞİTLENİYOR'")
        var goruldu = false
        // Yükleme penceresi kısa: 0,25 sn aralıkla 40 kez bakılır, ilk görüşte kare.
        for _ in 0..<40 {
            if sync.exists { goruldu = true; kaydet("daily-sayac-yukleniyor", dil); break }
            Thread.sleep(forTimeInterval: 0.25)
        }
        olc("daily-sayac-yukleniyor", dil, goruldu ? sync : nil)
        print("=== I18N171 \(dil) daily-yanlis-dil: \(eski.exists ? "VAR «\(eski.label)»" : "yok") ===")
        Thread.sleep(forTimeInterval: 8)
        let saat = oge(app, "label MATCHES '^[0-9]{2}:[0-9]{2}:[0-9]{2}$'")
        olc("daily-sayac-saat", dil, saat.exists ? saat : nil)
        kaydet("daily-sayac-saat", dil)
        app.terminate()
    }

    // MARK: - Fight Arena › Stance Chamber + bout

    private func dojo(_ dil: String) {
        let app = baslat(dil, ["-uiProbe", "dojo"])
        Thread.sleep(forTimeInterval: 10)
        kaydet("dojo-kapi", dil)
        let imza = oge(app, dil == "tr" ? "label == 'DENGELİ FORM'" : "label == 'BALANCED FORM'")
        olc("dojo-stil-imzasi", dil, imza.exists ? imza : nil)
        let oda = oge(app, "label CONTAINS 'STANCE CHAMBER'")
        if oda.waitForExistence(timeout: 10) {
            oda.tap()
            Thread.sleep(forTimeInterval: 4)
            let cip = oge(app, dil == "tr" ? "label == 'KUŞANILI'" : "label == 'EQUIPPED'")
            olc("oda-kusanili", dil, cip.exists ? cip : nil)
            let odaImza = oge(app, dil == "tr" ? "label == 'DENGELİ FORM'" : "label == 'BALANCED FORM'")
            olc("oda-stil-imzasi", dil, odaImza.exists ? odaImza : nil)
            kaydet("stance-chamber", dil)
            let geri = app.navigationBars.buttons.firstMatch
            print("=== I18N171 \(dil) oda-geri-dugme: \(geri.exists ? "«\(geri.label)»" : "ölçülemedi") ===")
            if geri.exists { geri.tap(); Thread.sleep(forTimeInterval: 3) }
        } else {
            olc("oda-kusanili", dil, nil)
        }
        bout(app, dil)
        app.terminate()
    }

    /// Kata 01 gerçek sunucuda oynanır; pad'lere düzenli dokunulur (ritim
    /// bilinmez — sonuç ne çıkarsa o: zafer töreni ya da yenilgi).
    private func bout(_ app: XCUIApplication, _ dil: String) {
        let kata = oge(app, "label BEGINSWITH '01'")
        guard kata.waitForExistence(timeout: 10) else {
            olc("bout-kata", dil, nil); return
        }
        kata.tap()
        let strike = app.buttons["STRIKE"].exists ? app.buttons["STRIKE"] : oge(app, "label == 'STRIKE'")
        guard strike.waitForExistence(timeout: 15) else {
            olc("bout-pad", dil, nil); kaydet("bout-acilamadi", dil); return
        }
        kaydet("bout-pad", dil)
        let pads = ["PARRY", "ART", "STRIKE"].map { oge(app, "label == '\($0)'") }
        let bitis = Date().addingTimeInterval(60)
        var i = 0
        while Date() < bitis {
            let p = pads[i % 3]
            if p.exists && p.isHittable { p.tap() } else { break }
            i += 1
        }
        Thread.sleep(forTimeInterval: 6)
        kaydet("bout-sonuc", dil)
        let anahtarlar = dil == "tr"
            ? ["İLK GEÇİŞ", "YENİ REKOR", "KUSURSUZ", "İSABET", "ISKA"]
            : ["FIRST CLEAR", "NEW BEST", "PERFECT", "HIT", "MISS"]
        for a in anahtarlar {
            let e = oge(app, "label == '\(a)'")
            olc("bout-\(a)", dil, e.exists ? e : nil)
        }
        print("=== I18N171 \(dil) bout-dokunus: \(i) ===")
        print("=== I18N171 \(dil) AGAC BASLA ===")
        print(app.debugDescription)
        print("=== I18N171 \(dil) AGAC BITTI ===")
    }

    // MARK: - Uyanış bağlama teklifi

    private func baglanti(_ dil: String) {
        let app = baslat(dil, ["-skBeat", "connect"])
        let e = oge(app, dil == "tr" ? "label CONTAINS[c] 'Hesabı bağla'" : "label CONTAINS[c] 'Connect account'")
        _ = e.waitForExistence(timeout: 30)
        Thread.sleep(forTimeInterval: 2)
        olc("baglanti-dugme", dil, e.exists ? e : nil)
        kaydet("uyanis-baglanti", dil)
        app.terminate()
    }

    func testDailyEN() { daily("en") }
    func testDailyTR() { daily("tr") }
    func testDojoEN() { dojo("en") }
    func testDojoTR() { dojo("tr") }
    func testBaglantiEN() { baglanti("en") }
    func testBaglantiTR() { baglanti("tr") }
}
