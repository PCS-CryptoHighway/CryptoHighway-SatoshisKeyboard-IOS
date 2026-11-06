//
//  TusVitriniKare.swift
//  CryptoHighwayUITests
//
//  TUŞ VİTRİNİ — K4 bulgu 1 rol kuralının görsel kabulü (orkestra 2026-11-06): ortak tuşu kullanan her çağrı yerinin
//  açık · kapalı (+ sebep) · meşgul hâli tek karede, gerçek sözüyle. Uygulama `-sk_tus_vitrini` ile açılır;
//  `SKTusVitrini` kareleri `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`) dizinine yazar. Test her yerin
//  karesinin yazıldığını iddia eder. Sahte veri yok; ağ ve hesap yazımı yok.
//

import XCTest

final class TusVitriniKare: XCTestCase {

    func testTusVitrini() { ciz(nil) }
    /// K31: açık zeminli iki tema (Simple · Focus) — kapalı yazı (`rdlSoluk` #707070) gözle okunuyor mu.
    func testTusVitriniSimple() { ciz("simple") }
    func testTusVitriniFocus() { ciz("focus") }
    /// I-P14 rol düzeltmesi (kilit sebebi cümle rolü, 2 satır): TR sözler EN'den uzun — sarma TR'de sınanır.
    func testTusVitriniTR() { ciz(nil, dil: "tr") }

    private func ciz(_ tema: String?, dil: String = "en") {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", dil, "-sk_tus_vitrini"] + (tema.map { ["-sk_tema", $0] } ?? [])
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            app.launchEnvironment["SK_KARE_DIZIN"] = dizin
        }
        app.launch()
        let sonuc = app.descendants(matching: .any).matching(identifier: "tus.vitrini.sonuc").firstMatch
        expectation(for: NSPredicate(format: "label BEGINSWITH %@", "tus-vitrini|kare="), evaluatedWith: sonuc)
        waitForExpectations(timeout: 60)
        let metin = sonuc.label
        print("=== TUS-VITRINI · \(metin) ===")
        let alan = metin.split(separator: "|")
        XCTAssertEqual(alan.count >= 3 ? alan[1].dropFirst(5) : "", alan.count >= 3 ? alan[2].dropFirst(4) : "x",
                       "her çağrı yerinin karesi yazılmadı — \(metin)")
        if let tema { XCTAssertTrue(metin.contains("|tema=\(tema)|"), "tema argümanı uygulanmadı — \(metin)") }
        app.terminate()
    }
}
