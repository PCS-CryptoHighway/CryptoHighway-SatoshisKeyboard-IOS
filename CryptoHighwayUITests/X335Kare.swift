//
//  X335Kare.swift
//  CryptoHighwayUITests
//
//  X335 (TF 2017 akış doğrulaması N2 · Ajan N) — Piyasa › büyüteç › arama sayfası. Yalnız yerel dev API, SANAL $,
//  pozisyon açılmaz. `-uiProbe market` Piyasa'yı açar → büyüteç → «New» (liste dolu mu) → satırın ortasına dokunuş
//  (satırın seçme eylemi var mı) → «Favorites». `SK_YILDIZ=1`: favori değilse ETH'yi «New»de yıldızlar, sayfayı
//  kapatır, çip satırında ETH'ye dokunur (Piyasa'nın coin seçme yolu), sonra yıldızı geri alır (hesap eski hâline).
//  `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_ETIKET` (sonra|once). Perf YOK.
//

import XCTest

final class X335Kare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] != "en" }
    private var dil: String { tr ? "tr" : "en" }
    private var etiket: String { env["SK_ETIKET"] ?? "sonra" }

    private func iz(_ s: String) { print("=== X335 \(etiket) \(dil) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(etiket)-\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(etiket)-\(dil)-\(ad).png"))
    }

    private func dokun(_ app: XCUIApplication, _ p: CGPoint) {
        app.windows.firstMatch.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: p.x, dy: p.y)).tap()
    }

    private func buyutec(_ app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'magnif'")).firstMatch
    }

    private func satir(_ app: XCUIApplication, _ coin: String) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "\(coin)/USDT")).firstMatch
    }

    private func sekme(_ app: XCUIApplication, _ i: Int) -> XCUIElement {
        // Sözler henüz çevrilmedi (söz kuralı: onay bekliyor) — iki dilde de bu etiketler.
        app.buttons.matching(NSPredicate(format: "label == %@", i == 0 ? "Favorites" : "New")).firstMatch
    }

    private func listeyiYaz(_ app: XCUIApplication, _ ad: String) {
        let coins = ["BTC", "ETH", "SOL"].filter { satir(app, $0).exists }
        let yukleniyor = app.staticTexts["Loading markets..."].exists
        iz("\(ad): satırlar \(coins) · «Loading markets...» \(yukleniyor ? "VAR" : "yok")")
    }

    private func aramayiAc(_ app: XCUIApplication) -> Bool {
        let b = buyutec(app)
        guard b.waitForExistence(timeout: 10) else { iz("büyüteç: ölçülemedi (yok)"); return false }
        b.tap()
        return sekme(app, 1).waitForExistence(timeout: 5)
    }

    /// X338: Piyasa başlığındaki 24 sa yüzdesi ile arama satırındaki yüzde (aynı coin, BTC) ≤ 5 sn arayla.
    private func yuzdeleriYaz(_ app: XCUIApplication, _ ad: String) {
        let q = app.staticTexts.matching(NSPredicate(format: "label CONTAINS '%' OR label == '—'"))
        let hepsi = q.allElementsBoundByIndex.prefix(20).map { "«\($0.label)» y=\(Int($0.frame.midY))" }
        iz("\(ad) \(Date().timeIntervalSince1970): \(hepsi)")
    }

    func testYuzde() {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", dil, "-uiProbe", "market"]
        app.launch()
        sleep(10)
        yuzdeleriYaz(app, "başlık")
        kaydet("7-baslik-yuzde")
        guard aramayiAc(app) else { kaydet("hata-arama-yok"); app.terminate(); return }
        sekme(app, 1).tap()
        sleep(2)
        yuzdeleriYaz(app, "satır")
        kaydet("8-satir-yuzde")
        app.terminate()
    }

    func testArama() {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", dil, "-uiProbe", "market"]
        app.launch()
        sleep(8)
        kaydet("1-piyasa")
        guard aramayiAc(app) else { kaydet("hata-arama-yok"); app.terminate(); return }
        sekme(app, 1).tap()
        sleep(3)
        listeyiYaz(app, "New 3 sn")
        kaydet("2-new")

        // Satırın ortasına (yıldız değil, sembol yazısının sağı) dokunuş — sayfa açık kalıyor mu.
        let eth = satir(app, "ETH")
        if eth.exists {
            let f = eth.frame
            dokun(app, CGPoint(x: f.maxX + 60, y: f.midY))
            sleep(2)
            iz("ETH satırına dokunuş sonrası: sayfa \(sekme(app, 1).exists ? "AÇIK (satırın seçme eylemi yok)" : "kapandı")")
            kaydet("3-satir-dokunus")
        }

        sekme(app, 0).tap()
        sleep(2)
        let favoriler = ["BTC", "ETH", "SOL"].filter { satir(app, $0).exists }
        iz("Favorites: \(favoriler)")
        kaydet("4-favorites")

        guard env["SK_YILDIZ"] == "1", !favoriler.contains("ETH") else { app.terminate(); return }

        // Piyasa'nın coin seçme yolu: «New»de yıldızla → çip satırında ETH → grafik ETH.
        sekme(app, 1).tap()
        sleep(1)
        let e2 = satir(app, "ETH")
        guard e2.exists else { iz("ETH satırı yok"); app.terminate(); return }
        dokun(app, CGPoint(x: e2.frame.minX - 20, y: e2.frame.midY))
        sleep(2)
        sekme(app, 0).tap()
        sleep(1)
        iz("yıldız sonrası Favorites: \(["BTC", "ETH", "SOL"].filter { satir(app, $0).exists })")
        kaydet("5-favorites-eth")
        app.swipeDown(velocity: .fast)
        sleep(2)
        let cip = app.buttons.matching(NSPredicate(format: "label == 'ETH'")).firstMatch
        if cip.waitForExistence(timeout: 4) {
            cip.tap()
            sleep(4)
            iz("çip ETH dokunuldu")
            kaydet("6-piyasa-eth")
        } else {
            iz("çip ETH: ölçülemedi (yok)")
            kaydet("6-cip-yok")
        }
        // Yıldızı geri al.
        if aramayiAc(app) {
            sekme(app, 1).tap()
            sleep(1)
            let e3 = satir(app, "ETH")
            if e3.exists { dokun(app, CGPoint(x: e3.frame.minX - 20, y: e3.frame.midY)) }
            sleep(2)
            sekme(app, 0).tap()
            sleep(1)
            iz("geri alma sonrası Favorites: \(["BTC", "ETH", "SOL"].filter { satir(app, $0).exists })")
        }
        app.terminate()
    }
}
