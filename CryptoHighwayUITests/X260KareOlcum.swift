//
//  X260KareOlcum.swift
//  CryptoHighwayUITests
//
//  X260 + X260-B KARESİ (TF 2017 öncesi, dil artıkları), EN + TR:
//   · Bildirimler listesi — satırın konu etiketi (TR İŞLEM / SİSTEM …, EN aynen).
//   · Çekmece — sol dünya başlığı «FUN» (FUN · FUN değil), bölüm «MAĞAZA» / «STORE».
//   · Keyboard ve Signal kökleri — pil adları (WORKSHOP · LEGEND · SIGNALS, ad).
//   · Fun › Terminal — kapalı-durum cümlesi («…bu sunucuda açık değil.»).
//  Sahne GERÇEK (yerel API, test hesabı). Görünmeyen öğe «ölçülemedi» diye günlüğe yazılır.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`) dizinine
//  `<dil>-<ad>.png`; ölçümler `=== X260 …` satırlarında günlükte.
//

import XCTest

final class X260KareOlcum: XCTestCase {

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
        for ad in ["TRY IT", "DENE"] where app.buttons[ad].exists {
            app.buttons[ad].tap()
            Thread.sleep(forTimeInterval: 2)
        }
        return app
    }

    private func etiketler(_ app: XCUIApplication, _ yuklem: NSPredicate) -> [XCUIElement] {
        app.descendants(matching: .any).matching(yuklem).allElementsBoundByIndex.filter { $0.exists }
    }

    /// Öğe görünene dek yukarı kaydır (en çok `kez`); bulunursa true.
    private func kaydirBul(_ app: XCUIApplication, _ yuklem: NSPredicate, kez: Int = 10) -> XCUIElement? {
        for _ in 0...kez {
            if let e = etiketler(app, yuklem).first(where: { $0.isHittable }) { return e }
            app.swipeUp(velocity: .slow)
            Thread.sleep(forTimeInterval: 1)
        }
        return nil
    }

    private func bildirimler(_ dil: String) {
        let app = ac(dil, ["-sk_yol", "notifications"])
        Thread.sleep(forTimeInterval: 6)
        kaydet("bildirimler", dil)
        let konular = dil == "tr" ? ["İŞLEM", "SİSTEM", "PAZAR", "SOSYAL", "PAZARLAMA", "SİNYAL"]
                                  : ["TRADE", "SYSTEM", "MARKETPLACE", "SOCIAL", "MARKETING", "SIGNAL"]
        let ham = ["TRADE ·", "SYSTEM ·", "MARKETPLACE ·", "SOCIAL ·", "MARKETING ·", "SIGNAL ·"]
        let satirlar = etiketler(app, NSPredicate(format: "label CONTAINS ' · '"))
        var gorulen: [String] = []
        for e in satirlar.prefix(40) {
            let l = e.label
            if konular.contains(where: { l.hasPrefix($0 + " · ") }) || ham.contains(where: { l.hasPrefix($0) }) {
                gorulen.append(l)
            }
        }
        print("=== X260 \(dil) bildirim konu satırları \(gorulen.count): \(gorulen.prefix(8).joined(separator: " | ")) ===")
        if dil == "tr" {
            let hamKalan = gorulen.filter { l in ham.contains(where: { l.hasPrefix($0) }) }
            print("=== X260 tr ham konu kalan: \(gorulen.isEmpty ? "ölçülemedi (satır yok)" : "\(hamKalan.count)") ===")
        }
        let eski = etiketler(app, NSPredicate(format: "label CONTAINS[c] 'Simülasyon' OR label CONTAINS[c] 'Position closed' OR label CONTAINS 'GUNLUK'"))
        print("=== X260 \(dil) eski kayıt sözü: \(eski.prefix(4).map(\.label).joined(separator: " | ")) ===")
        app.swipeUp(velocity: .slow)
        Thread.sleep(forTimeInterval: 1)
        kaydet("bildirimler-2", dil)
        app.terminate()
    }

    private func cekmece(_ dil: String) {
        let app = ac(dil, ["-sk_cekmece"])
        kaydet("cekmece-ust", dil)
        let fun = etiketler(app, NSPredicate(format: "label ==[c] 'FUN' OR label ==[c] 'FUN · FUN' OR label ==[c] 'FUN · RANKED'"))
        print("=== X260 \(dil) çekmece FUN başlıkları: \(fun.map(\.label).joined(separator: " | ")) ===")
        let magaza = dil == "tr" ? "MAĞAZA" : "STORE"
        if let e = kaydirBul(app, NSPredicate(format: "label ==[c] %@", magaza), kez: 14) {
            print("=== X260 \(dil) çekmece bölüm «\(e.label)» y \(Int(e.frame.minY)) ===")
        } else {
            print("=== X260 \(dil) çekmece bölüm \(magaza): ölçülemedi (öğe yok) ===")
        }
        kaydet("cekmece-magaza", dil)
        app.terminate()
    }

    private func dunya(_ dil: String, _ d: String) {
        let app = ac(dil, ["-sk_dunya", d])
        kaydet(d, dil)
        let piller = etiketler(app, NSPredicate(format: "label IN %@", ["WORKSHOP", "LEGEND", "SIGNALS", "SK·AI", "SIGNAL", "SİNYAL PANOSU"]))
        print("=== X260 \(dil) \(d) pil/çip: \(piller.map(\.label).joined(separator: " | ")) ===")
        let kapali = etiketler(app, NSPredicate(format: "label CONTAINS[c] 'AÇIK DEĞİL' OR label CONTAINS[c] 'NOT OPEN'"))
        print("=== X260 \(dil) \(d) kapalı söz: \(kapali.prefix(3).map(\.label).joined(separator: " | ")) ===")
        app.terminate()
    }

    private func terminalKapali(_ dil: String) {
        let app = ac(dil, ["-sk_dunya", "terminal"])
        let soz = dil == "tr" ? "bu sunucuda" : "on this server"
        if let e = kaydirBul(app, NSPredicate(format: "label CONTAINS[c] %@", soz), kez: 8) {
            print("=== X260 \(dil) terminal kapalı cümle «\(e.label)» ===")
        } else {
            print("=== X260 \(dil) terminal kapalı cümle: ölçülemedi (öğe yok) ===")
        }
        kaydet("terminal-kapali", dil)
        app.terminate()
    }

    private func kos(_ dil: String) {
        bildirimler(dil)
        cekmece(dil)
        dunya(dil, "keyboard")
        dunya(dil, "signal")
        terminalKapali(dil)
    }

    func testX260EN() { kos("en") }

    func testX260TR() { kos("tr") }
}
