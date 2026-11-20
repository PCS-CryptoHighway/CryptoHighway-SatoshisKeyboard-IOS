//
//  X447LfaRayKare.swift
//  CryptoHighwayUITests
//
//  sk-orkestra #447 — Classic › LFA ray hapları: oturumsuz kare, sonra GERÇEK LFA oturumu (ortadaki odaya dokunuşlar)
//  sırasında kareler. Metin boyunu test DEĞİŞTİRMEZ (`simctl ui content_size` koşudan önce).
//  Ortam: `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_ON` (dosya ön eki) · `SK_SURE` (sn, dokunuş döngüsü; vars. 12) ·
//  `SK_HIZ` (dokunuş aralığı ms; vars. 220). Dokunuş döngüsünde a11y sorgusu YOK (koordinat dokunuşu; perf izi şişmez).
//  Satır: `=== X447 … ===`. Ulaşılamayan adım «ölçülemedi».
//

import XCTest

final class X447LfaRayKare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var on: String { env["SK_ON"] ?? "x" }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        print("=== X447 kare \(on)-\(ad) \(Date()) ===")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(on)-\(ad).png"))
    }

    func testX447LfaOturumu() {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "classic",
                               "-app_language", tr ? "tr" : "en"]
        app.launch()
        sleep(6)
        guard let lfa = app.buttons.matching(NSPredicate(format: "label == %@", "LFA")).allElementsBoundByIndex
            .filter({ $0.isHittable }).max(by: { $0.frame.minY < $1.frame.minY }) else {
            kaydet("olculemedi"); print("=== X447 ölçülemedi: Classic LFA sekmesi ==="); return
        }
        lfa.tap()
        sleep(4)
        kaydet("ray-oturumsuz")
        let oda = app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.47))
        let sure = Double(env["SK_SURE"] ?? "") ?? 12
        let aralik = UInt32((Double(env["SK_HIZ"] ?? "") ?? 220) * 1000)
        print("=== X447 dokunuş döngüsü başladı \(Date()) sure=\(sure) ===")
        let bas = Date()
        var n = 0
        var kareler: Set<Int> = [2, 6, 10]
        while Date().timeIntervalSince(bas) < sure {
            oda.tap()
            n += 1
            usleep(aralik)
            let gecen = Int(Date().timeIntervalSince(bas))
            if kareler.contains(gecen) { kareler.remove(gecen); kaydet("oturum-\(gecen)s") }
        }
        print("=== X447 dokunuş döngüsü bitti \(Date()) dokunus=\(n) ===")
        kaydet("oturum-son")
    }
}
