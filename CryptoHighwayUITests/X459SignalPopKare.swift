//
//  X459SignalPopKare.swift
//  CryptoHighwayUITests
//
//  sk-orkestra #459 (alfa kararı 3) — Classic › Activity › gömülü Signal: True Position «Execute» → dağıtım sayfası
//  «Confirm & Execute» → sunucu yanıtına göre merkez kutlama pop'u (APPLIED_FIRST_TIME …) ya da bilgi tostu
//  (NOOP_ALREADY_APPLIED …). Gerçek sunucu çağrısı; yanıtın türü hesabın o anki hâline bağlıdır (uydurulmaz).
//  Ortam: `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_ON`. Satır: `=== X459S … ===`.
//

import XCTest

final class X459SignalPopKare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var on: String { env["SK_ON"] ?? "x" }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        print("=== X459S kare \(on)-\(ad) \(Date()) ===")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(on)-\(ad).png"))
    }

    private func dugme(_ app: XCUIApplication, _ etiket: String) -> XCUIElement? {
        app.buttons.matching(NSPredicate(format: "label == %@", etiket)).allElementsBoundByIndex
            .first(where: { $0.exists && $0.isHittable })
    }

    func testX459SignalPop() {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "classic",
                               "-app_language", tr ? "tr" : "en"]
        app.launch()
        sleep(6)
        guard let activity = app.buttons.matching(NSPredicate(format: "label == %@", "Activity")).allElementsBoundByIndex
            .filter({ $0.isHittable }).max(by: { $0.frame.minY < $1.frame.minY }) else {
            kaydet("olculemedi-activity"); print("=== X459S ölçülemedi: Classic Activity sekmesi ==="); return
        }
        activity.tap()
        sleep(5)
        kaydet("activity")
        // Gömülü Signal Activity'nin aşağısında olabilir: en çok 8 kaydırma.
        var bulunan = dugme(app, tr ? "Uygula" : "Execute")
        var kay = 0
        while bulunan == nil && kay < 8 {
            app.windows.firstMatch.swipeUp(velocity: .slow)
            kay += 1
            bulunan = dugme(app, tr ? "Uygula" : "Execute")
        }
        print("=== X459S Execute arama: \(kay) kaydırma, bulundu \(bulunan != nil) ===")
        kaydet("execute-arama")
        guard let execute = bulunan else {
            kaydet("olculemedi-execute"); print("=== X459S ölçülemedi: Execute düğmesi yok ya da kilitli ==="); return
        }
        execute.tap()
        sleep(2)
        kaydet("sayfa")
        guard let onay = dugme(app, tr ? "Onayla ve Uygula" : "Confirm & Execute") else {
            kaydet("olculemedi-onay"); print("=== X459S ölçülemedi: onay düğmesi yok (toplam %100 değil?) ==="); return
        }
        onay.tap()
        let bas = Date()
        print("=== X459S onay dokunuşu \(bas) ===")
        for hedef in [0.5, 1.0, 1.6, 2.4] {
            let kalan = hedef - Date().timeIntervalSince(bas)
            if kalan > 0 { usleep(UInt32(kalan * 1_000_000)) }
            kaydet("sonuc-\(String(format: "%.1f", hedef))s")
        }
    }
}
