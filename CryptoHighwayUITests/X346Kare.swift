//
//  X346Kare.swift
//  CryptoHighwayUITests
//
//  X346 (denetim tur 6 § B-2 · Ajan Z) — Fun › Piyasa soğuk açılış: başlığın (CoinAction) 24 sa yüzdesi ilk karelerde
//  «—» ya da gerçek yüzde mi (yeşil «%0,00» yok), sonra başlık = arama satırı (aynı coin, aynı an). Yalnız yerel dev
//  API, SANAL $, pozisyon açılmaz. `-uiProbe market` Piyasa'yı açar. `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_ETIKET`.
//  Perf YOK (a11y sorgusu ölçüm değil, yalnız okuma).
//

import XCTest

final class X346Kare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] != "en" }
    private var dil: String { tr ? "tr" : "en" }
    private var etiket: String { env["SK_ETIKET"] ?? "sonra" }

    private func iz(_ s: String) { print("=== X346 \(etiket) \(dil) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(etiket)-\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(etiket)-\(dil)-\(ad).png"))
    }

    /// Ekrandaki yazılar TEK anlık görüntüden (sorgu sırasında kaybolan öğe testi düşürmesin).
    private func yazilar(_ app: XCUIApplication) -> [(String, CGRect)] {
        guard let kok = try? app.snapshot() else { return [] }
        var sonuc: [(String, CGRect)] = []
        func gez(_ s: XCUIElementSnapshot) {
            if s.elementType == .staticText, !s.label.isEmpty { sonuc.append((s.label, s.frame)) }
            s.children.forEach(gez)
        }
        gez(kok)
        return sonuc
    }

    /// Başlık: coin simgesiyle (BTC / ETH / SOL) aynı satırdaki «—» ya da «%»li yazı.
    private func baslik(_ app: XCUIApplication) -> String {
        let y = yazilar(app)
        // Piyasa başlığı alt denetimlerin üstünde (y > 450 pt); üstteki Terminal çipleri (probe Piyasa'yı açmadan önce) sayılmaz.
        guard let coin = y.filter({ ["BTC", "ETH", "SOL"].contains($0.0) && $0.1.midY > 450 }).max(by: { $0.1.midY < $1.1.midY }) else {
            return "coin yok (\(y.count) yazı)"
        }
        let yuzde = y.filter { ($0.0.contains("%") || $0.0 == "—") && abs($0.1.midY - coin.1.midY) < 14 && $0.1.minX > coin.1.minX }
            .min(by: { $0.1.minX < $1.1.minX })
        return "\(coin.0) «\(yuzde?.0 ?? "YOK")» y=\(Int(coin.1.midY))"
    }

    func testBaslikSoguk() {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", dil, "-uiProbe", "market"]
        let t0 = Date()
        app.launch()
        // Başlık belirene dek ve sonrasında: her okuma an + metin; başlığın İLK görünüşü ve her DEĞİŞİMİ kare olur.
        var onceki = ""
        var kare = 0
        let bitis = Date().addingTimeInterval(25)
        while Date() < bitis {
            let b = baslik(app)
            iz(String(format: "t+%.1f sn başlık %@", Date().timeIntervalSince(t0), b))
            let anahtar = b.components(separatedBy: " y=").first ?? b
            if !anahtar.hasPrefix("coin yok"), anahtar != onceki, kare < 8 {
                kaydet(String(format: "1-ilk-%02d", kare)); kare += 1; onceki = anahtar
            }
            usleep(250_000)
        }
        let b = baslik(app)
        iz(String(format: "t+%.1f sn başlık (oturdu) %@", Date().timeIntervalSince(t0), b))
        kaydet("2-baslik")
        let buyutec = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'magnif'")).firstMatch
        guard buyutec.waitForExistence(timeout: 10) else { iz("büyüteç: ölçülemedi (yok)"); app.terminate(); return }
        buyutec.tap()
        let tumu = app.buttons.matching(NSPredicate(format: "label == %@", tr ? "Tümü" : "All")).firstMatch
        guard tumu.waitForExistence(timeout: 5) else { iz("Tümü sekmesi: ölçülemedi"); app.terminate(); return }
        tumu.tap()
        sleep(3)
        for coin in ["BTC", "ETH", "SOL"] {
            let hepsi = yazilar(app)
            guard let s = hepsi.first(where: { $0.0.hasPrefix("\(coin)/USDT") }) else { iz("satır \(coin): yok"); continue }
            let y = s.1.midY
            let p = hepsi.filter { ($0.0.contains("%") || $0.0 == "—") && abs($0.1.midY - y) < 30 }.map { "«\($0.0)»" }
            iz(String(format: "t+%.1f sn satır %@ %@", Date().timeIntervalSince(t0), coin, p.joined(separator: " ")))
        }
        kaydet("3-satir")
        // Aynı an: sayfa kapanır kapanmaz başlık yeniden okunur (satırla ≤ 2 sn).
        app.swipeDown(velocity: .fast)
        usleep(800_000)
        iz(String(format: "t+%.1f sn başlık (sayfa kapandı) %@", Date().timeIntervalSince(t0), baslik(app)))
        kaydet("4-baslik-ayni-an")
        app.terminate()
    }
}
