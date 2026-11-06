//
//  P10Genislik375Olcum.swift
//  CryptoHighwayUITests
//
//  K4 375 pt SIĞMA ÖLÇÜMÜ — P10 «Correlation» (orkestra KARARI 2026-11-06: XCTest + ImageRenderer, canlı hesap yok).
//  Uygulama `-sk_p10_375` ile açılır; `SKP10GenislikOlcumu` P10'un gerçek bileşenlerini Server fikstürüyle 375 pt'lik
//  iki cihazın (iPhone 13 mini · SE 3) kullanılabilir alanında ImageRenderer'la çizer ve her tek satır yazının gereken
//  ölçeğini sayar. Bu test sonucu `p10.375.sonuc` etiketinden okur, günlüğe `=== P10-375 …` satırlarıyla basar ve
//  `|kesik=0|` iddia eder. Kareler `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`)
//  dizinine. Sahte veri yok; ağ ve hesap yazımı yok. Ölçüm gelmezse "ölçülemedi" diye düşer (yeşil sayılmaz).
//

import XCTest

final class P10Genislik375Olcum: XCTestCase {

    private func olc(_ dil: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", dil, "-sk_p10_375"]
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            app.launchEnvironment["SK_KARE_DIZIN"] = dizin
        }
        app.launch()
        let sonuc = app.descendants(matching: .any).matching(identifier: "p10.375.sonuc").firstMatch
        let olculdu = NSPredicate(format: "label BEGINSWITH %@", "p10-375|" + dil + "|")
        expectation(for: olculdu, evaluatedWith: sonuc)
        waitForExpectations(timeout: 60)
        let metin = sonuc.label
        for satir in metin.split(separator: "\n") { print("=== P10-375 \(dil) · \(satir) ===") }
        // Yalnız ÖZET satırı: parça satırlarında da `kesik=0` geçer, bütün metne bakmak kesiği gizler.
        let ozet = String(metin.split(separator: "\n").first ?? "")
        XCTAssertTrue(ozet.contains("|kesik=0|"), "P10 375 pt \(dil): kesik yazı var — \(ozet)")
        // Ölçer sınaması (544 cümlesi, oynatıcı genişliğinde): kareler mini ve 402'de «…START IS LO…» KESİK, SE'de
        // (351,5 pt) TAM sığıyor. Ölçer üçünü de çizimle aynı bilmeli: harf aralığını ölçek sanan ölçer mini/402'yi
        // «ölçekli» der (S), yalnız hesaba bakan ölçer SE'yi sahte KESİK sayar (K).
        XCTAssertTrue(ozet.contains("|kalibre=KSK|"), "P10 375 pt \(dil): ölçer sınaması tutmadı — \(ozet)")
        // Rolü kapsayıcıda duran aynı satır: hüküm çizimden, çizim ata fontuyla (ortamsız çizim SE'yi de K sayar).
        XCTAssertTrue(ozet.contains("|kalibreDis=KSK|"), "P10 375 pt \(dil): rolü dışarıdaki yazıda ölçer sınaması tutmadı — \(ozet)")
        // Aynı cümle bugünkü ürünün 2 satırlık kilit sebebinde (544 rol düzeltmesi b3136139) hiçbir cihazda kesilmez.
        XCTAssertTrue(ozet.contains("|sebep2=SSS|"), "P10 375 pt \(dil): kilit sebebi 2 satırda kesiliyor — \(ozet)")
        app.terminate()
    }

    func testEN() { olc("en") }
    func testTR() { olc("tr") }
}
