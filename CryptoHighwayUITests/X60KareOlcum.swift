//
//  X60KareOlcum.swift
//  CryptoHighwayUITests
//
//  X60-550 — Classic görsel denetimi: Activity · Profil · Ayarlar · Purchase.
//  Uygulama Classic kabukta `-uiProbe <rota>` ile açılır; her rota için ekranın
//  üstü ve kaydırılmış sayfaları `SK_KARE_DIZIN`e `<aygıt>-<dil>-<rota>-<n>.png`
//  olarak yazılır. Sahte veri YOK (hesabın gerçek hâli). Hüküm kareye bakan
//  kurar; test yalnız kare çeker ve ekrandaki kesik (…) etiketleri sayar.
//

import XCTest

final class X60KareOlcum: XCTestCase {

    override func setUp() { continueAfterFailure = true }

    private var aygit: String {
        ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? "sim"
    }

    private var rotalar: [String] {
        if let r = ProcessInfo.processInfo.environment["X60_ROTALAR"], !r.isEmpty {
            return r.split(separator: ",").map(String.init)
        }
        return ["activity", "pnl", "primer", "settings", "store", "packs", "gold",
                "wallet", "inventory", "friends", "sicil"]
    }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = ad
        ek.lifetime = .keepAlways
        add(ek)
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
        }
    }

    private func olc(_ dil: String, _ rota: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                               "-sk_kabuk", "classic", "-app_language", dil, "-uiProbe", rota]
        app.launch()
        sleep(6)
        let ad = "\(aygit)-\(dil)-\(rota)"
        kaydet("\(ad)-0")
        // Ağaç dökümünden okunur: tek tek eleman sorgusu kayan ekranda
        // "No matches found for Element at index" ile düşüyordu.
        let kesik = app.debugDescription.split(separator: "\n")
            .filter { $0.contains("…'") || $0.contains("...'") }.map { String($0.suffix(80)) }
        print("=== X60 \(ad) kesik=\(kesik.count) \(kesik.prefix(8)) ===")
        for n in 1...4 {
            app.swipeUp(velocity: .slow)
            sleep(1)
            kaydet("\(ad)-\(n)")
        }
        app.terminate()
    }

    func testEN() { for r in rotalar { olc("en", r) } }
    func testTR() { for r in rotalar { olc("tr", r) } }
}
