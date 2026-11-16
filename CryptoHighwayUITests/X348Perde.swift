//
//  X348Perde.swift
//  CryptoHighwayUITests
//
//  X348 (TF 2017 öncesi · Ajan D) — bekleme perdesinin kalanı + çift itme + Clash lobisi + Classic. Yalnız yerel dev
//  API, oyuncunun yolundan. Perde SÜRESİ bu testten okunmaz: koşu sırasında `simctl io recordVideo` kaydı alınır,
//  kareler `TF-2017-kanit/x348-kare/betik/` ile sayılır; test yalnız adımları yürütür ve her adıma duvar saatiyle
//  «=== X348 …» satırı basar (kayıttaki perde kümeleri bu satırlarla eşlenir). Perf YOK.
//    · testA_AyniSatir    — SK: TABLOLAR üstteyken çekmece › TABLOLAR (yığın boşalır + aynı hedef aynı turda itilir).
//    · testB_Cift         — SK: çekmece › GİZLİLİK ve bir ders kartına ÇİFT dokunuş → geri kaydırmalarla kopya sayımı.
//    · testC_Clash        — Clash lobisi: açılıştan sonra kuyruğa giriş tuşunun açık / kapalı zaman çizgisi.
//    · testD_SinyalKapisi — SK: itilen Signal'in «TERMİNALE DÖN» kapısı (`navigateToTerminal(.signal)`: dünya geçişi).
//  Derin bağlantılı adımlar (Classic sekme geçişi, Item Terminal üstteyken `terminal`) bu testte DEĞİL:
//  `XCUIApplication.open(_:)` uygulamayı yeniden başlatıyor (ölçüldü: her bağlantıda açılış ekranı); o adımlar
//  `TF-2017-kanit/x348-kare/betik/dal.sh` ile `simctl openurl` üstünden koşar.
//  `TEST_RUNNER_SK_KARE_DIZIN` kare klasörü.
//

import XCTest

final class X348Perde: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }

    private func an() -> String { String(format: "%.3f", Date().timeIntervalSince1970) }
    private func iz(_ s: String) { print("=== X348 \(an()) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "x348-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        iz("kare \(ad)")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("x348-\(ad).png"))
    }

    private func baslat(kabuk: String, _ ek: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", kabuk,
                               "-app_language", "tr"] + ek
        app.launch()
        sleep(6)
        iz("başladı kabuk=\(kabuk) \(ek)")
        return app
    }

    /// Görünen metinlerin ilk 14'ü (hangi ekrandayız).
    private func neredeyim(_ app: XCUIApplication, _ ad: String) {
        let metin = app.staticTexts.allElementsBoundByIndex.prefix(60)
            .filter { !$0.label.isEmpty && $0.frame.minY > 40 && $0.frame.minY < 700 }.prefix(14).map { String($0.label.prefix(26)) }
        iz("\(ad) · metin \(Array(metin))")
    }

    /// SK çekmecesini aç, satırı bul (kaydırarak). Bulunursa satır döner; çekmece AÇIK kalır.
    private func cekmecedeBul(_ app: XCUIApplication, _ ad: String) -> XCUIElement? {
        let menu = app.buttons["Menü"].firstMatch
        guard menu.waitForExistence(timeout: 4) else { iz("menü düğmesi ölçülemedi (yok)"); return nil }
        menu.tap(); sleep(2)
        let genislik = app.windows.firstMatch.frame.width
        func bul() -> XCUIElement? {
            app.buttons.matching(NSPredicate(format: "label == %@ OR label BEGINSWITH %@", ad, ad + ",")).allElementsBoundByIndex
                .first(where: { $0.exists && $0.isHittable && $0.frame.minY > 150 && $0.frame.maxX < genislik * 0.85 })
        }
        var satir = bul()
        var n = 0
        while satir == nil && n < 10 {
            let w = app.windows.firstMatch
            w.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.75))
                .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.40)))
            usleep(700_000); n += 1
            satir = bul()
        }
        if let satir { iz("satır «\(ad)» çerçeve \(satir.frame) · \(n) kaydırma") } else {
            let adlar = app.buttons.allElementsBoundByIndex.prefix(140).map(\.label).filter { !$0.isEmpty }
            iz("satır «\(ad)» ölçülemedi (yok / dokunulamaz) · düğmeler \(adlar)")
        }
        return satir
    }

    /// Soldan sağa tam kaydırma = bir ekran geri (`FullSwipeBack`).
    private func geri(_ app: XCUIApplication) {
        let w = app.windows.firstMatch
        w.coordinate(withNormalizedOffset: CGVector(dx: 0.08, dy: 0.55))
            .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.55)))
        sleep(2)
    }

    private func dunyaTusu(_ app: XCUIApplication, _ ad: String) {
        let h = app.windows.firstMatch.frame.height
        let tus = app.buttons.matching(NSPredicate(format: "label == %@", ad)).allElementsBoundByIndex.first(where: { $0.frame.minY > h - 160 })
            ?? app.staticTexts.matching(NSPredicate(format: "label == %@", ad)).allElementsBoundByIndex.first(where: { $0.frame.minY > h - 160 })
        guard let tus else { iz("dünya tuşu «\(ad)» ölçülemedi (yok)"); return }
        tus.tap(); sleep(2)
        iz("dünya «\(ad)»")
    }

    // MARK: - 1 · aynı ekran üstteyken aynı çekmece satırı (SK)

    func testA_AyniSatir() {
        let app = baslat(kabuk: "sk")
        iz("ADIM c0 çekmece › TABLOLAR: itme (kontrol)")
        if let s = cekmecedeBul(app, "TABLOLAR") { iz("dokunuş c0"); s.tap(); sleep(3) }
        kaydet("dal-c0-tablolar")
        iz("ADIM c1 TABLOLAR üstteyken çekmece › TABLOLAR")
        if let s = cekmecedeBul(app, "TABLOLAR") { iz("dokunuş c1"); s.tap(); sleep(3) }
        kaydet("dal-c1-tablolar")
        iz("ADIM c2 yinele")
        if let s = cekmecedeBul(app, "TABLOLAR") { iz("dokunuş c2"); s.tap(); sleep(3) }
        iz("BİTTİ aynı satır")
    }

    // MARK: - 2 · çift itme (SK)

    func testB_Cift() {
        let app = baslat(kabuk: "sk")
        // GİZLİLİK: sahipsiz çekmece satırı → `yol.yurut` → `pushPrivacyPolicy` (kendi koruması yok).
        if let s = cekmecedeBul(app, "GİZLİLİK") {
            iz("ADIM g çift dokunuş GİZLİLİK")
            s.doubleTap(); sleep(3)
            kaydet("cift-gizlilik-0")
            neredeyim(app, "gizlilik-0")
            geri(app); kaydet("cift-gizlilik-1-geri"); neredeyim(app, "gizlilik-1 (bir geri)")
            geri(app); kaydet("cift-gizlilik-2-geri"); neredeyim(app, "gizlilik-2 (iki geri)")
        }
        // Ders kartı: Train › DERSLER › ilk kartın tuşu (`pushSkTrainDers`, kendi koruması var).
        dunyaTusu(app, "Train")
        let pil = app.buttons.matching(NSPredicate(format: "label == %@", "DERSLER")).allElementsBoundByIndex
        iz("DERSLER adayları \(pil.map { "\($0.label)@\(Int($0.frame.minY))" })")
        for p in pil where p.isHittable { p.tap(); sleep(2) }
        let kart = app.buttons.matching(NSPredicate(format: "label BEGINSWITH[c] %@ OR label BEGINSWITH[c] %@ OR label BEGINSWITH[c] %@",
                                                    "BAŞLA", "DEVAM", "TEKRAR")).allElementsBoundByIndex.first(where: { $0.isHittable })
        if let kart {
            iz("ADIM d çift dokunuş ders kartı «\(kart.label)» \(kart.frame)")
            kart.doubleTap(); sleep(4)
            kaydet("cift-ders-0")
            neredeyim(app, "ders-0")
            geri(app); kaydet("cift-ders-1-geri"); neredeyim(app, "ders-1 (bir geri)")
            geri(app); kaydet("cift-ders-2-geri"); neredeyim(app, "ders-2 (iki geri)")
        } else {
            kaydet("cift-ders-yok")
            let adlar = app.buttons.allElementsBoundByIndex.prefix(80).map(\.label).filter { !$0.isEmpty }
            iz("ders kartı ölçülemedi (tuş yok) · düğmeler \(adlar)")
        }
        iz("BİTTİ çift")
    }

    // MARK: - 3 · Clash lobisi

    func testC_Clash() {
        let app = baslat(kabuk: "sk")
        guard let s = cekmecedeBul(app, "CLASH") else { kaydet("clash-satir-yok"); return }
        iz("ADIM clash dokunuş")
        s.tap()
        let t0 = Date()
        var son = ""
        var n = 0
        while Date().timeIntervalSince(t0) < 6 {
            let tus = app.buttons.matching(NSPredicate(format: "label == %@ OR label == %@ OR label == %@",
                                                       "KUYRUĞA GİR", "GİRİLİYOR…", "KUYRUKTAN ÇIK")).firstMatch
            let hal = tus.exists ? "\(tus.label) açık=\(tus.isEnabled)" : "tuş yok"
            if hal != son {
                iz("clash t+\(Int(Date().timeIntervalSince(t0) * 1000)) ms · \(hal)")
                son = hal
                if n < 4 { kaydet("clash-\(n)"); n += 1 }
            }
            usleep(40_000)
        }
        neredeyim(app, "clash son")
        kaydet("clash-son")
        iz("BİTTİ clash")
    }

    // MARK: - 4 · Signal'in «TERMİNALE DÖN» kapısı: dünya geçişi, itme yok (SK)

    func testD_SinyalKapisi() {
        let app = baslat(kabuk: "sk", ["-sk_yol", "signal"])
        sleep(2)
        kaydet("dal-a0-signal")
        let kapi = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] %@", "TERMİNALE DÖN")).firstMatch
        if kapi.exists && kapi.isHittable {
            iz("ADIM a1 «TERMİNALE DÖN» (dünya geçişi, itme YOK) dokunuş")
            kapi.tap(); sleep(3)
            kaydet("dal-a1-signal-dunya")
            neredeyim(app, "a1 sonrası")
        } else {
            neredeyim(app, "a1 «TERMİNALE DÖN» kapısı ölçülemedi (ekranda yok)")
        }
        iz("BİTTİ sinyal kapısı")
    }
}
