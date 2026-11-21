//
//  X459LfaUyariKare.swift
//  CryptoHighwayUITests
//
//  sk-orkestra #459 — Classic › LFA: bakiye yetmezken ONE hapına dokunulunca sunucu `lfa:action_rejected` döner
//  ve üstte tost açılır. Kare: tost açıkken (dokunuştan 0,6 · 1,2 · 2,0 sn sonra) — başlık ile gövde aynı dilde mi.
//  Metin boyunu test DEĞİŞTİRMEZ (`simctl ui content_size` koşudan önce). Gerçek sunucu reddi: yerel API bağlı olmalı.
//  Ortam: `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_ON` (dosya ön eki) · `SK_DOKUN_Y` (ray yüksekliği, varsayılan 0,83).
//  Satır: `=== X459 … ===`.
//

import XCTest

final class X459LfaUyariKare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var on: String { env["SK_ON"] ?? "x" }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        print("=== X459 kare \(on)-\(ad) \(Date()) ===")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(on)-\(ad).png"))
    }

    func testX459OneReddiTostu() {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "classic",
                               "-app_language", tr ? "tr" : "en"]
        app.launch()
        sleep(6)
        guard let lfa = app.buttons.matching(NSPredicate(format: "label == %@", "LFA")).allElementsBoundByIndex
            .filter({ $0.isHittable }).max(by: { $0.frame.minY < $1.frame.minY }) else {
            kaydet("olculemedi"); print("=== X459 ölçülemedi: Classic LFA sekmesi ==="); return
        }
        lfa.tap()
        sleep(5)
        kaydet("ray")
        let y: CGFloat = env["SK_DOKUN_Y"].flatMap { Double($0) }.map { CGFloat($0) } ?? 0.83
        let one = app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.745, dy: y))
        one.tap()
        let bas = Date()
        print("=== X459 ONE dokunuşu \(bas) ===")
        for hedef in [0.6, 1.2, 2.0] {
            let kalan = hedef - Date().timeIntervalSince(bas)
            if kalan > 0 { usleep(UInt32(kalan * 1_000_000)) }
            kaydet("uyari-\(String(format: "%.1f", hedef))s")
        }
        let baslik = tr ? "Hamle reddedildi" : "Action Rejected"
        let gorundu = app.staticTexts[baslik].exists
        print("=== X459 başlık «\(baslik)» görünür: \(gorundu) · «Action Rejected» görünür: \(app.staticTexts["Action Rejected"].exists) ===")
    }
}
