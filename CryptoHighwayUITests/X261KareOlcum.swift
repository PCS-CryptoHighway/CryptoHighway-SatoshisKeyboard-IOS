//
//  X261KareOlcum.swift
//  CryptoHighwayUITests
//
//  X261 KARESİ (TF 2017 elle deneme kusurları) — önce / sonra, EN + TR. Her test bir yüzeyi açar, oraya kaydırır ve
//  kareyi `SK_KARE_DIZIN`e `<dil>-<ad>.png` yazar; ölçümler `=== X261 …` satırlarında. Hiçbir şey göndermez, pozisyon
//  açmaz: kapalı terminalde yalnız %10 çipine dokunulur (önce: teminata sayı yazıyordu; sonra: kapalı, yazmaz).
//  Bulunamayan öğe «ölçülemedi» yazılır, uydurulmaz. Dil `SK_KARE_DIL` (varsayılan en).
//

import XCTest

final class X261KareOlcum: XCTestCase {

    private var dil: String { ProcessInfo.processInfo.environment["SK_KARE_DIL"] ?? "en" }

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

    private func ac(_ ek: [String], basarim: Bool = false, bekle: TimeInterval = 15) -> XCUIApplication {
        let app = XCUIApplication()
        var a = ["-kabukProbe", "-sk_kabuk", "sk", "-noPushPrompt", "-noAutoDailyReturn", "-app_language", dil]
        if !basarim { a.append("-noAchievementPop") }
        app.launchArguments = a + ek
        app.launch()
        Thread.sleep(forTimeInterval: bekle)
        for ad in ["TRY IT", "DENE"] where app.buttons[ad].exists {
            app.buttons[ad].tap()
            Thread.sleep(forTimeInterval: 2)
        }
        return app
    }

    /// `metin`i içeren ilk öğe ekranın orta bandına gelene dek yukarı kaydırır.
    @discardableResult
    private func kaydirBul(_ app: XCUIApplication, _ adaylar: [String], en: Int = 12) -> XCUIElement? {
        let h = app.frame.height
        for _ in 0...en {
            for m in adaylar {
                let o = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", m)).firstMatch
                if o.exists, o.frame.minY > h * 0.18, o.frame.maxY < h * 0.78 { return o }
            }
            app.swipeUp(velocity: .slow)
            Thread.sleep(forTimeInterval: 0.8)
        }
        return nil
    }

    // S11 + S-2 · Terminal formu (kapalı terminal) ve maliyet satırları.
    func testTerminalFormu() {
        let app = ac([])
        guard let c = kaydirBul(app, [dil == "tr" ? "%10" : "10%"]) else { print("=== X261 \(dil) form ölçülemedi ==="); return }
        kaydet("form")
        let cip = app.buttons[c.label]
        print("=== X261 \(dil) çip «\(c.label)» enabled=\(cip.exists ? "\(cip.isEnabled)" : "ölçülemedi") ===")
        if cip.exists, cip.isHittable { cip.tap() } else { c.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap() }
        Thread.sleep(forTimeInterval: 1.5)
        kaydet("form-cip-sonrasi")
        let alan = app.textFields.firstMatch
        print("=== X261 \(dil) teminat alanı «\(alan.exists ? (alan.value as? String ?? "") : "ölçülemedi")» ===")
        kaydirBul(app, [dil == "tr" ? "Likidasyon" : "Liquidation"])
        kaydet("form-maliyet")
    }

    // S15 (+ S16) · Ders listesi: BİTTİ rozeti.
    func testDersListesi() {
        let app = ac(["-sk_dunya", "train", "-sk_yol", "trainDersler"])
        if kaydirBul(app, [dil == "tr" ? "BİTTİ" : "DONE"], en: 16) == nil { print("=== X261 \(dil) BİTTİ ölçülemedi ===") }
        kaydet("dersler-bitti")
    }

    // S-6 · Train ana PATHS ipucu satırları.
    func testPatikalar() {
        let app = ac(["-sk_dunya", "train"])
        if kaydirBul(app, [dil == "tr" ? "PATİKALAR" : "PATHS"], en: 10) == nil { print("=== X261 \(dil) PATHS ölçülemedi ===") }
        app.swipeUp(velocity: .slow)
        Thread.sleep(forTimeInterval: 1)
        kaydet("patikalar")
    }

    // Zil ↔ çekmece BİLDİRİMLER sayısı.
    func testCekmeceRozeti() {
        let app = ac(["-sk_cekmece"])
        kaydet("cekmece-ust")
        if kaydirBul(app, [dil == "tr" ? "BİLDİRİMLER" : "NOTIFICATIONS"], en: 8) == nil { print("=== X261 \(dil) BİLDİRİMLER ölçülemedi ===") }
        kaydet("cekmece-bildirimler")
    }

    // S20 · S21 · Lisanslar.
    func testLisanslar() {
        let app = ac(["-sk_yol", "openSourceLicenses"])
        kaydet("lisans-ust")
        let web = app.webViews.firstMatch
        var bulundu = false
        for _ in 0..<40 {
            let t = web.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "Version 2.0, January 2004")).firstMatch
            if t.exists, t.frame.minY > app.frame.height * 0.2, t.frame.maxY < app.frame.height * 0.7 { bulundu = true; break }
            web.swipeUp(velocity: .fast)
            Thread.sleep(forTimeInterval: 0.4)
        }
        if !bulundu { print("=== X261 \(dil) Apache başlığı ölçülemedi ===") }
        kaydet("lisans-apache")
    }

    // S23 · Activity'de başarım töreni (kayıt silinmişse gerçek tören çıkar).
    func testBasarimToreni() {
        // Tören Activity GÖRÜNÜNCE değerlendirilir; `-sk_yol activity` onu alıntı ekranının altında tetikliyordu
        // (ilk koşu: kayıt yazıldı, kare boş). Alıntı geçince Pro › ACTIVITY'ye elle girilir.
        let app = ac(["-sk_dunya", "terminal"], basarim: true, bekle: 16)
        let pro = app.buttons.matching(NSPredicate(format: "label == %@", "Pro")).firstMatch
        if pro.exists { pro.tap(); Thread.sleep(forTimeInterval: 2.5) } else { print("=== X261 \(dil) Pro sekmesi ölçülemedi ===") }
        let akt = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "ACTIVITY")).firstMatch
        if akt.exists { akt.tap() } else { print("=== X261 \(dil) ACTIVITY çipi ölçülemedi ===") }
        var alindi = false
        for _ in 0..<40 {
            let t = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", "Master Collector")).firstMatch
            if t.exists {
                Thread.sleep(forTimeInterval: 1.2)
                kaydet("basarim-toreni")
                alindi = true
                break
            }
            Thread.sleep(forTimeInterval: 0.5)
        }
        print("=== X261 \(dil) tören \(alindi ? "karede" : "ölçülemedi (tören çıkmadı)") ===")
    }

    // S18 · Likidasyon dersinin karnesi (ÜCRET satırı).
    func testKarne() {
        let app = ac(["-sk_dunya", "train", "-sk_yol", "trainDersler"])
        guard let baslik = kaydirBul(app, [dil == "tr" ? "Likidasyon çizgini" : "liquidation line"], en: 16) else {
            print("=== X261 \(dil) likidasyon dersi ölçülemedi ==="); return
        }
        let tuslar = app.buttons.allElementsBoundByIndex.filter { $0.frame.minY > baslik.frame.minY && $0.isHittable }
        guard let tus = tuslar.min(by: { $0.frame.minY < $1.frame.minY }) else { print("=== X261 \(dil) ders tuşu ölçülemedi ==="); return }
        tus.tap()
        Thread.sleep(forTimeInterval: 6)
        if kaydirBul(app, [dil == "tr" ? "ÜCRET" : "FEE"], en: 14) == nil { print("=== X261 \(dil) ÜCRET satırı ölçülemedi ===") }
        app.swipeUp(velocity: .slow)
        Thread.sleep(forTimeInterval: 1)
        kaydet("karne-ucret")
    }
}
