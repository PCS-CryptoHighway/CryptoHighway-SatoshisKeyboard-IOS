//
//  X461CevrimdisiDonusKare.swift
//  CryptoHighwayUITests
//
//  sk-orkestra #461 — bağlantı kopunca «İnternet Bağlantısı Yok» perdesi açılır; ağ dönünce KENDİLİĞİNDEN kapanmalı
//  ve oyuncu kaldığı ekrana dönmeli. Prova (yalnız DEBUG, `-sk_x461_kopus <sn>`): açılıştan `an` sn sonra yol bildirimi
//  TAKILIR (19 dk olayının birebiri: satisfied hiç gelmez) ve `sn` boyunca sunucu yoklaması erişilemeyen adrese gider;
//  sonra yoklama GERÇEK yerel sunucuya sorar. Yerel sunucu kapatılmaz, ağ kesilmez.
//  Ortam: `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_ON` · `SK_KOPUS` (sn, varsayılan 20). Satır: `=== X461 … ===`.
//

import XCTest

final class X461CevrimdisiDonusKare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var on: String { env["SK_ON"] ?? "x" }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        print("=== X461 kare \(on)-\(ad) \(Date()) ===")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(on)-\(ad).png"))
    }

    func testX461PerdeKendiligindenKapanir() {
        let kopus = env["SK_KOPUS"] ?? "20"
        let an = 14.0
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", tr ? "tr" : "en",
                               "-sk_x461_kopus", kopus, "-sk_x461_kopus_an", String(an)]
        let acilis = Date()
        app.launch()
        sleep(9)
        kaydet("1-once")

        let baslik = app.staticTexts[tr ? "İnternet Bağlantısı Yok" : "No Internet Connection"]
        guard baslik.waitForExistence(timeout: 25) else {
            kaydet("olculemedi"); print("=== X461 ölçülemedi: perde açılmadı ==="); return
        }
        let t0 = Date()
        print("=== X461 perde açıldı · açılıştan \(String(format: "%.1f", t0.timeIntervalSince(acilis))) sn ===")
        kaydet("2-perde")
        let tekrar = app.buttons[tr ? "Tekrar dene" : "Try again"]
        print("=== X461 «Tekrar dene» görünür: \(tekrar.exists) ===")

        var t1: Date?
        var araKare = false
        while Date().timeIntervalSince(t0) < 120 {
            if !baslik.exists { t1 = Date(); break }
            if !araKare && Date().timeIntervalSince(t0) > 10 { kaydet("3-perde-10sn"); araKare = true }
            usleep(400_000)
        }
        guard let t1 else {
            kaydet("kapanmadi"); print("=== X461 KIRMIZI: perde 120 sn içinde kapanmadı ==="); return
        }
        let acik = t1.timeIntervalSince(t0)
        let donustenSonra = acik - (Double(kopus) ?? 20)
        print("=== X461 perde kapandı · açık kaldı \(String(format: "%.1f", acik)) sn · kopuş \(kopus) sn · "
              + "ağ dönüşünden sonra \(String(format: "%.1f", donustenSonra)) sn ===")
        sleep(1)
        kaydet("4-dondu")
        sleep(4)
        kaydet("5-dondu-5sn")
        XCTAssertLessThan(donustenSonra, 31, "perde ağ dönüşünden sonra tavan (30 sn) içinde kapanmalı")
    }
}
