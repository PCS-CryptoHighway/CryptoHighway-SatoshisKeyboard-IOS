//
//  A11yAgaciOlcum.swift
//  CryptoHighwayUITests
//
//  VOICEOVER AĞACI ÖLÇÜMÜ (iOS Blok 132 · KARAR 87) — ekran okuyucunun
//  GÖRDÜĞÜ öğe listesini yazar. XCUITest bir erişilebilirlik istemcisidir:
//  SwiftUI'ın a11y düğümleri ancak bir istemci bağlıyken kurulur
//  (`ProbeGestures` notu, 2026-09-04) — uygulama içinden sayım tutmaz.
//
//  Ne ölçer: `-uiProbe daily` ve `-uiProbe achievements` ekranlarında her
//  kaydırma adımında `app.debugDescription` (ağaç dökümü) `=== A11Y …`
//  işaretleri arasına basılır; sayım ve sıra test dışında okunur
//  (`xcodebuild test` günlüğü). Hiçbir şeye basmaz, yazmaz.
//
//  ⚠ SINIR (2026-10-09 ölçüldü): XCUITest ağacı VoiceOver'ın odak listesi
//  DEĞİLDİR — `.accessibilityElement(children: .ignore)` öğesinin çocukları
//  ve `accessibilityHidden(true)` metin de dökümde görünür (Tally "ÇETELE 20",
//  "BEKLİYOR", "DÜĞÜM 1 / 8" iki sürümde de var). Ayırt eden şey öğenin
//  ÇERÇEVESİ ve etiketidir: KARAR 87'den önce özet öğesi bütün hattı
//  kaplıyordu (yükseklik 57.6), sonra yalnız üst satırı (14.3). VoiceOver'ın
//  gerçek okuma sırası simülatörde ölçülemez (simülatörde VoiceOver yok).
//
//  Önkoşul: simülatörde oturum (SK-m1c klonu, `CHW_OTURUM=sim` emsali) ve
//  yerel sunucu. Oturum yoksa döküm giriş ekranını gösterir → kanıt DEĞİLDİR.
//

import XCTest

final class A11yAgaciOlcum: XCTestCase {

    private func dok(_ rota: String, _ dil: String, kaydirma: Int) {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-uiProbe", rota]
        app.launch()
        Thread.sleep(forTimeInterval: 16)
        for adim in 0...kaydirma {
            print("=== A11Y \(rota) \(dil) adim=\(adim) BASLA ===")
            print(app.debugDescription)
            print("=== A11Y \(rota) \(dil) adim=\(adim) BITTI ===")
            if adim < kaydirma { app.swipeUp(); Thread.sleep(forTimeInterval: 1.5) }
        }
        app.terminate()
    }

    func testDailyEN() { dok("daily", "en", kaydirma: 0) }
    func testDailyTR() { dok("daily", "tr", kaydirma: 0) }
    func testAchievementsEN() { dok("achievements", "en", kaydirma: 3) }
    func testAchievementsTR() { dok("achievements", "tr", kaydirma: 3) }
}
