//
//  X456LfaIsikKare.swift
//  CryptoHighwayUITests
//
//  sk-orkestra #456 — Classic › LFA ray: çekirdeğe TEK dokunuştan sonra 0,5 · 1 · 1,5 · 2 · 2,2 · 3 sn karesi + 0,6–2,6 sn art arda seri (c) (ULTI
//  penceresi 1,9 sn: açılış kayması TAP → ULTI, kapanış kayması ULTI → TAP), sonra DOKUN SALDIR basılı tutulur
//  (`SK_KARE_DIZIN/<on>-basili-basladi` işaret dosyası; basılı anın karesini ev sahibi `simctl io screenshot` ile alır).
//  Metin boyunu test DEĞİŞTİRMEZ (`simctl ui content_size` koşudan önce). Bağlantı kopuk hâli: `SK_KOPUK=1` →
//  `-sk_ws_kapali` (Debug soket anahtarı).
//  Ortam: `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_ON` (dosya ön eki) · `SK_KOPUK`. Satır: `=== X456 … ===`.
//

import XCTest

final class X456LfaIsikKare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var on: String { env["SK_ON"] ?? "x" }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        print("=== X456 kare \(on)-\(ad) \(Date()) ===")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(on)-\(ad).png"))
    }

    func testX456LfaIsik() {
        let app = XCUIApplication()
        var arg = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "classic",
                   "-app_language", tr ? "tr" : "en"]
        if env["SK_KOPUK"] == "1" { arg.append("-sk_ws_kapali") }
        app.launchArguments = arg
        app.launch()
        sleep(6)
        guard let lfa = app.buttons.matching(NSPredicate(format: "label == %@", "LFA")).allElementsBoundByIndex
            .filter({ $0.isHittable }).max(by: { $0.frame.minY < $1.frame.minY }) else {
            kaydet("olculemedi"); print("=== X456 ölçülemedi: Classic LFA sekmesi ==="); return
        }
        lfa.tap()
        sleep(4)
        kaydet("ray-oturumsuz")
        let oda = app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.47))
        for tur in ["a"] {
            oda.tap()
            let bas = Date()
            print("=== X456 dokunuş \(tur) \(bas) ===")
            for hedef in [0.5, 1.0, 1.5, 2.0, 2.2, 3.0] {
                let kalan = hedef - Date().timeIntervalSince(bas)
                if kalan > 0 { usleep(UInt32(kalan * 1_000_000)) }
                let gercek = Date().timeIntervalSince(bas)
                kaydet("\(tur)-\(String(format: "%.1f", hedef))s")
                print("=== X456 \(tur) hedef \(hedef) gerçek \(String(format: "%.2f", gercek)) ===")
            }
            sleep(3)
        }
        // Seri (c): pencerenin kapanış kayması (ULTI → TAP) ara karede yakalansın diye 0,6–2,6 sn arası art arda kare.
        // XCUITest `tap()` uygulama boşta kalana dek bekler; `bas` dokunuşun DÖNÜŞÜ, gerçek dokunuştan geç olabilir.
        oda.tap()
        let basC = Date()
        print("=== X456 dokunuş c \(basC) ===")
        usleep(600_000)
        while Date().timeIntervalSince(basC) < 2.6 {
            let ms = Int(Date().timeIntervalSince(basC) * 1000)
            kaydet("c-\(String(format: "%04d", ms))ms")
        }
        sleep(3)
        // Basılı hap: DOKUN SALDIR / TAP ATTACK 3 sn basılı (ray ortası; etiket sorgusu bu hapı bulmuyor). Kareyi ev sahibi alır.
        let dokunY: CGFloat = env["SK_DOKUN_Y"].flatMap { Double($0) }.map { CGFloat($0) } ?? 0.83
        let dokun = app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: dokunY))
        if let dizin = env["SK_KARE_DIZIN"] {
            FileManager.default.createFile(atPath: dizin + "/\(on)-basili-basladi", contents: Data())
        }
        print("=== X456 basılı başladı \(Date()) ===")
        dokun.press(forDuration: 3.0)
        print("=== X456 basılı bitti \(Date()) ===")
        sleep(1)
        kaydet("basili-sonra")
    }

    // MARK: - #456 denetim: kontrast durumları (sakin · ULTI açık · ONE seçili · basılı DOKUN / ONE / ULTI)
    // Basılı anın karesini ev sahibi alır: `SK_KARE_DIZIN/<on>-basili-<ad>-basladi` işareti → `simctl io screenshot`.
    private func basiliIsaret(_ ad: String) {
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        FileManager.default.createFile(atPath: dizin + "/\(on)-basili-\(ad)-basladi", contents: Data())
    }

    func testX456Kontrast() {
        let app = XCUIApplication()
        var arg = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "classic",
                   "-app_language", tr ? "tr" : "en"]
        if env["SK_KOPUK"] == "1" { arg.append("-sk_ws_kapali") }
        app.launchArguments = arg
        app.launch()
        sleep(6)
        guard let lfa = app.buttons.matching(NSPredicate(format: "label == %@", "LFA")).allElementsBoundByIndex
            .filter({ $0.isHittable }).max(by: { $0.frame.minY < $1.frame.minY }) else {
            kaydet("olculemedi"); print("=== X456 ölçülemedi: Classic LFA sekmesi ==="); return
        }
        lfa.tap()
        sleep(4)
        let pencere = app.windows.firstMatch
        let oda = pencere.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.47))
        let y: CGFloat = env["SK_DOKUN_Y"].flatMap { Double($0) }.map { CGFloat($0) } ?? 0.83
        let ulti = pencere.coordinate(withNormalizedOffset: CGVector(dx: 0.255, dy: y))
        let dokun = pencere.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: y))
        let one = pencere.coordinate(withNormalizedOffset: CGVector(dx: 0.745, dy: y))
        kaydet("k-sakin")
        // ULTI açık (1,9 sn pencere): kayma 0,42 sn yay → 0,6 sn sonra kare.
        oda.tap(); usleep(600_000); kaydet("k-ulti-acik")
        sleep(3)
        // ONE seçili (Omegatsu penceresi): çekirdek → ULTI'ye hemen dokun.
        oda.tap(); usleep(300_000); ulti.tap(); usleep(700_000); kaydet("k-one-secili")
        sleep(6)
        kaydet("k-sakin-2")
        // Basılı DOKUN.
        basiliIsaret("dokun"); print("=== X456 basılı dokun \(Date()) ===")
        dokun.press(forDuration: 3.0)
        sleep(2)
        // Basılı ONE.
        basiliIsaret("one"); print("=== X456 basılı one \(Date()) ===")
        one.press(forDuration: 3.0)
        sleep(6)
        // Basılı ULTI (pencere açıkken): çekirdek → ULTI'yi basılı tut.
        oda.tap(); usleep(200_000)
        basiliIsaret("ulti"); print("=== X456 basılı ulti \(Date()) ===")
        ulti.press(forDuration: 2.5)
        sleep(2)
        kaydet("k-son")
    }
}
