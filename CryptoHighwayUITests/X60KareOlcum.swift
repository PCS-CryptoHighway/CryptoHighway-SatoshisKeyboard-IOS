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
        // `profil`: Profil'e para tanıtımı olmadan yan menüden gidilir
        // (`primer` rotası tanıtım sayfasını açar ve kapatılamıyor).
        let probe = rota == "profil" ? "sidemenu" : rota
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                               "-sk_kabuk", "classic", "-app_language", dil, "-uiProbe", probe]
        app.launch()
        sleep(6)
        if rota == "profil" {
            // Yan menüde Profil, kullanıcı satırının sağındaki › düğmesidir
            // (adı yok; konum ölçüldü: 402 pt karede x 0,712 · y 0,116).
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.712, dy: 0.116)).tap()
            sleep(3)
        }
        let ad = "\(aygit)-\(dil)-\(rota)"
        kaydet("\(ad)-0")
        // Ağaç dökümünden okunur: tek tek eleman sorgusu kayan ekranda
        // "No matches found for Element at index" ile düşüyordu.
        let kesik = app.debugDescription.split(separator: "\n")
            .filter { $0.contains("…'") || $0.contains("...'") }.map { String($0.suffix(80)) }
        print("=== X60 \(ad) kesik=\(kesik.count) \(kesik.prefix(8)) ===")
        // X60-E — `X60_KAYDIRMA=0`: yalnız ilk kare + kesik sayımı. LFA'da kaydırma
        // bir OYUN HAMLESİDİR (tap+swipe bölgesi) ve canlı hesaba gider; ölçüm
        // hamle üretmemeli. Varsayılan (değişken yoksa) davranış aynen.
        let kaydir = ProcessInfo.processInfo.environment["X60_KAYDIRMA"] != "0"
        for n in 1...4 where kaydir {
            app.swipeUp(velocity: .slow)
            sleep(1)
            kaydet("\(ad)-\(n)")
        }
        app.terminate()
    }

    func testEN() { for r in rotalar { olc("en", r) } }
    func testTR() { for r in rotalar { olc("tr", r) } }
}
