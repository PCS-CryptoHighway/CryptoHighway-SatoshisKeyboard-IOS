//
//  Esya244KareOlcum.swift
//  CryptoHighwayUITests
//
//  EŞYA 244 KARESİ — DENETIM-TR-ONAY-8 §B · KARAR 94: TR oyun eşyası rolü
//  "eşya" mı çiziliyor? Oturumlu klon sim; satın alma / gönderme düğmesine
//  DOKUNULMAZ (yalnız `-uiProbe` rotası, Wallet'ta eşya bölümünü açan satır
//  ve LFK çipi).
//   · wallet    — `empty.wallet.items.title` («Henüz eşya yok», hesap boşsa)
//   · inventory — `No Items Yet` / eşya listesi
//   · store     — abonelik sözleri (`purchase.subs.wiifm` · `subs.*`)
//   · LFK       — `lfk.items.empty.title` (çip görünürse)
//  Sahte veri YOK. Hesap eşya taşıyorsa boş hâl görünmez → "ölçülemedi".
//
//  Dil `SK_KARE_DIL` (en|tr; boşsa ikisi), kare `SK_KARE_DIZIN`e
//  `<dil>-<ad>.png`; ölçümler `=== ESYA244 …` satırlarında.
//

import XCTest

final class Esya244KareOlcum: XCTestCase {

    private func kaydet(_ ad: String, _ dil: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(ad).png"))
        }
    }

    private func baslat(_ dil: String, _ ek: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                               "-app_language", dil] + ek
        app.launch()
        return app
    }

    private func oge(_ app: XCUIApplication, _ yuklem: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: yuklem)).firstMatch
    }

    /// Ekrandaki metinlerden eşya rolüne değenler: TR'de eşya/item/ürün/nesne, EN'de item.
    private func rol(_ app: XCUIApplication) -> [String] {
        app.staticTexts.allElementsBoundByIndex.prefix(60).map { $0.label }.filter { m in
            let k = m.lowercased()
            return k.contains("eşya") || k.contains("item") || k.contains("ürün") || k.contains("nesne")
        }
    }

    private func yasak(_ satirlar: [String], _ dil: String) -> [String] {
        guard dil == "tr" else { return [] }
        return satirlar.filter { m in
            let k = m.replacingOccurrences(of: "İ", with: "i").replacingOccurrences(of: "I", with: "ı").lowercased()
                .replacingOccurrences(of: "ıtem", with: "item")
            return (k.contains("item") && !k.contains("item terminal")) || k.contains("nesne")
        }
    }

    private func olc(_ app: XCUIApplication, _ ad: String, _ dil: String) {
        kaydet(ad, dil)
        let r = rol(app)
        print("=== ESYA244 \(dil) \(ad): \(r) · TR-yasak \(yasak(r, dil)) ===")
    }

    private func probe(_ p: String, _ dil: String, _ sonra: ((XCUIApplication) -> Void)? = nil) {
        let app = baslat(dil, ["-uiProbe", p])
        Thread.sleep(forTimeInterval: 7)
        olc(app, p, dil)
        sonra?(app)
        app.terminate()
    }

    func testEsya244Kare() {
        let ortam = ProcessInfo.processInfo.environment["SK_KARE_DIL"] ?? ""
        for dil in (ortam.isEmpty ? ["en", "tr"] : [ortam]) {
            probe("wallet", dil) { app in
                // Eşya bölümünü açan satır (Wallet showItems); yoksa ölçülemedi.
                let satir = self.oge(app, dil == "tr" ? "label CONTAINS[c] 'Eşya'" : "label CONTAINS[c] 'Items'")
                if satir.exists && satir.isHittable {
                    satir.tap()
                    Thread.sleep(forTimeInterval: 2)
                    self.olc(app, "wallet-esya", dil)
                    let bos = self.oge(app, dil == "tr" ? "label == 'Henüz eşya yok'" : "label == 'No items yet'")
                    print("=== ESYA244 \(dil) wallet-bos: \(bos.exists ? "«\(bos.label)»" : "ölçülemedi (hesap eşya taşıyor ya da bölüm kapalı)") ===")
                } else {
                    print("=== ESYA244 \(dil) wallet-esya: ölçülemedi (eşya satırı yok) ===")
                }
            }
            probe("inventory", dil)
            probe("store", dil) { app in
                app.swipeUp(); Thread.sleep(forTimeInterval: 1.5)
                self.olc(app, "store-2", dil)
            }
            let app = baslat(dil, [])
            Thread.sleep(forTimeInterval: 7)
            let lfk = oge(app, "label CONTAINS[c] 'LFK' OR label CONTAINS[c] 'Laser Focus Keyboard'")
            if lfk.exists && lfk.isHittable {
                lfk.tap()
                Thread.sleep(forTimeInterval: 4)
                olc(app, "lfk", dil)
                let bos = oge(app, dil == "tr" ? "label == 'Henüz eşya yok'" : "label == 'No items yet'")
                print("=== ESYA244 \(dil) lfk-bos: \(bos.exists ? "«\(bos.label)»" : "ölçülemedi (hesap eşya taşıyor)") ===")
            } else {
                kaydet("kok", dil)
                print("=== ESYA244 \(dil) lfk: ölçülemedi (LFK çipi kökte görünmüyor) ===")
            }
            app.terminate()
            blok248(dil)
        }
    }

    /// Blok 248 (TR onay 9 · KARAR 95): Profil › Trade başlığı İŞLEM + pil İşlemler ·
    /// Hediye / Takas sayfaları «eşya» · abonelik kartı küçük «eşya». Gönder/teklif
    /// düğmesine DOKUNULMAZ; sayfalar yalnız açılır ve aşağı çekilerek kapanır.
    private func blok248(_ dil: String) {
        // Profil › Trade — `sales.empty.cta` (satış yoksa) ya da satış satırının «Tümünü Gör»ü.
        let app = baslat(dil, ["-uiProbe", "primer"])
        Thread.sleep(forTimeInterval: 7)
        app.swipeDown(); Thread.sleep(forTimeInterval: 1.5)  // primer sayfası açıldıysa kapanır
        let pazar = oge(app, dil == "tr" ? "label == 'Pazarı aç'" : "label == 'Open the market'")
        var i = 0
        while !pazar.exists && i < 4 { app.swipeUp(); Thread.sleep(forTimeInterval: 1); i += 1 }
        if pazar.exists && pazar.isHittable {
            pazar.tap(); Thread.sleep(forTimeInterval: 4)
            olc(app, "trade", dil)
            let baslik = oge(app, dil == "tr" ? "label == 'İŞLEM'" : "label == 'TRADE'")
            let pil = oge(app, dil == "tr" ? "label == 'İşlemler'" : "label == 'Trades'")
            let eski = oge(app, "label == 'TAKAS'")
            print("=== ESYA244 \(dil) trade-baslik: \(baslik.exists ? "«\(baslik.label)»" : "ölçülemedi") · pil \(pil.exists ? "«\(pil.label)»" : "ölçülemedi") · eski TAKAS \(eski.exists ? "VAR" : "yok") ===")
        } else {
            kaydet("profil", dil)
            print("=== ESYA244 \(dil) trade: ölçülemedi (Profil'de «\(dil == "tr" ? "Pazarı aç" : "Open the market")» yok — hesabın satışı var ya da bölüm görünmüyor) ===")
        }
        app.terminate()

        // Arkadaşlar › HEDİYE / TAKAS sayfaları (yalnız açılır).
        let fr = baslat(dil, ["-uiProbe", "friends"])
        Thread.sleep(forTimeInterval: 7)
        for (cta, ad) in [(dil == "tr" ? "HEDİYE" : "GIFT", "gift"), (dil == "tr" ? "TAKAS" : "TRADE", "barter")] {
            let dugme = oge(fr, "label == '\(cta)'")
            if dugme.exists && dugme.isHittable {
                dugme.tap(); Thread.sleep(forTimeInterval: 3)
                olc(fr, ad, dil)
                fr.swipeDown(); Thread.sleep(forTimeInterval: 1.5)
            } else {
                print("=== ESYA244 \(dil) \(ad): ölçülemedi (arkadaş satırında «\(cta)» yok) ===")
            }
        }
        fr.terminate()

        // Abonelik kartı — premium/pro/ultimate satırları (aşağı kaydırarak üç kare).
        let st = baslat(dil, ["-uiProbe", "store"])
        Thread.sleep(forTimeInterval: 7)
        for n in 1...3 {
            st.swipeUp(); Thread.sleep(forTimeInterval: 1.5)
            olc(st, "abonelik-\(n)", dil)
        }
        let buyuk = st.staticTexts.allElementsBoundByIndex.prefix(80).map { $0.label }.filter { $0.contains("Eşya") && !$0.hasPrefix("Eşya") }
        print("=== ESYA244 \(dil) abonelik cümle-içi büyük «Eşya»: \(dil == "tr" ? (buyuk.isEmpty ? "0" : "\(buyuk)") : "—") ===")
        st.terminate()
    }
}
