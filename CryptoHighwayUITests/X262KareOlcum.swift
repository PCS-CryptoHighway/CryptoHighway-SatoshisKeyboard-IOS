//
//  X262KareOlcum.swift
//  CryptoHighwayUITests
//
//  X262 KARESİ (TF 2017 pozisyon akışı) — oyuncunun yolu, EN + TR, SANAL $:
//   1 · FUN seçili, teminat boş → SHORT'a bas (bant «Enter a margin first» / «Önce teminat gir»)
//   2 · teminat $1 → kotasyon SHORT tarafından (likidasyon SHORT'un) + SHORT vurgulu
//   3 · SHORT $1 aç → açık kart «$0,00 · gerçek yüzde» → tahta satırı → KAPAT → karne
//       (Başa baş SHORT'ta eksi · Maliyetler sıfırda işaretsiz) → kayıt satırı
//  Açılan HER pozisyon kapatılır; başlangıçta açık pozisyon varsa önce o kapatılır.
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` dizinine `<etiket>-<dil>-<ad>.png`; ölçümler `=== X262 …` satırlarında.
//  Sahte veri yok: hesap ne taşıyorsa o; görünmeyen «ölçülemedi».
//

import XCTest

final class X262KareOlcum: XCTestCase {

    private var dizin: String? { ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] }
    private var etiket: String { ProcessInfo.processInfo.environment["SK_ETIKET"] ?? "sonra" }

    private func kaydet(_ ad: String, _ dil: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(etiket)-\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        if let dizin {
            try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(etiket)-\(dil)-\(ad).png"))
        }
    }

    private func bekle(_ sn: Double) { Thread.sleep(forTimeInterval: sn) }

    private func ilk(_ app: XCUIApplication, _ tur: XCUIElement.ElementType, _ parca: [String]) -> XCUIElement? {
        for p in parca {
            let tam = ["CLOSE", "KAPAT", "LONG", "SHORT", "FUN"].contains(p)
            let q = app.descendants(matching: tur).matching(NSPredicate(format: tam ? "label == %@" : "label CONTAINS %@", p))
            for i in 0..<min(q.count, 12) where q.element(boundBy: i).exists && q.element(boundBy: i).isHittable {
                return q.element(boundBy: i)
            }
        }
        return nil
    }

    /// Öğe görünene dek kaydır (en çok `adim` kez).
    private func bul(_ app: XCUIApplication, _ tur: XCUIElement.ElementType, _ parca: [String], yukari: Bool = true, adim: Int = 8) -> XCUIElement? {
        for _ in 0...adim {
            if let e = ilk(app, tur, parca) { return e }
            if yukari { app.swipeUp(velocity: .slow) } else { app.swipeDown(velocity: .slow) }
            bekle(0.6)
        }
        return nil
    }

    /// Yüzen sekme çubuğu ekranın altını örter (06:24 karesi: CLOSE'a dokunuş «Pro» sekmesine gitti).
    /// Öğe ekranın üst %65'ine gelene dek yukarı kaydırılır, sonra MERKEZİNE dokunulur.
    private func guvenliDokun(_ app: XCUIApplication, _ tur: XCUIElement.ElementType, _ parca: [String], adim: Int = 8) -> Bool {
        let boy = app.windows.firstMatch.frame.height
        for _ in 0...adim {
            if let e = ilk(app, tur, parca) {
                if e.frame.maxY < boy * 0.65 && e.frame.minY > 90 {
                    e.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
                    return true
                }
                let once = e.frame.minY
                kucukKaydir(app, yukari: e.frame.minY > 90)
                bekle(0.4)
                if abs(e.frame.minY - once) < 4 {   // kaymadıysa tam kaydırma
                    if once > 90 { app.swipeUp(velocity: .slow) } else { app.swipeDown(velocity: .slow) }
                }
            } else {
                kucukKaydir(app, yukari: true)
            }
            bekle(0.5)
        }
        return false
    }

    /// Ekranın ~%25'i kadar sürükleme (tam swipe düğmeyi aşıyordu).
    private func kucukKaydir(_ app: XCUIApplication, yukari: Bool) {
        let w = app.windows.firstMatch
        // Sol kenar boşluğu (x %2): grafik (WebView) dikey sürüklemeyi yutuyordu (07:48 karesi).
        let bas = w.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: yukari ? 0.55 : 0.30))
        let son = w.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: yukari ? 0.30 : 0.55))
        bas.press(forDuration: 0.05, thenDragTo: son, withVelocity: .slow, thenHoldForDuration: 0.1)
    }

    private func basaDon(_ app: XCUIApplication) {
        klavyeKapat(app)
        for _ in 0..<5 { app.swipeDown(velocity: .fast) }
        bekle(0.6)
    }

    private func klavyeKapat(_ app: XCUIApplication) {
        guard app.keyboards.count > 0 else { return }
        if let d = ilk(app, .button, ["DONE", "Done", "TAMAM", "Bitti", "BİTTİ"]) { d.tap(); bekle(0.5) }
    }

    private func olc(_ app: XCUIApplication, _ dil: String, _ ad: String, _ parcalar: [String]) {
        for p in parcalar {
            let q = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", p))
            let ornek = (0..<min(q.count, 4)).map { "«\(q.element(boundBy: $0).label)»" }.joined(separator: " ")
            print("=== X262 \(dil) \(ad) '\(p)': \(q.count == 0 ? "ölçülemedi (öğe yok)" : "\(q.count) · \(ornek)") ===")
        }
    }

    /// Kaydırarak dizi kare: ekranın tamamı (karne / kayıt / tahta nerede olursa).
    private func seri(_ app: XCUIApplication, _ dil: String, _ ad: String, _ n: Int = 4) {
        basaDon(app)
        for i in 0..<n {
            kaydet("\(ad)-\(i)", dil)
            app.swipeUp(velocity: .slow)
            bekle(0.7)
        }
    }

    private func kapatVarsa(_ app: XCUIApplication, _ dil: String, _ ad: String) -> Bool {
        basaDon(app)
        // Yalnız SK kartının tuşu: tam etiket (Pro listesinin «Close»u, «TÜMÜNÜ KAPAT» değil).
        let q = app.buttons.matching(NSPredicate(format: "label == %@ OR label == %@", "CLOSE", "KAPAT"))
        guard q.count > 0 else {
            print("=== X262 \(dil) \(ad): açık pozisyon yok (CLOSE bulunmadı) ===")
            return false
        }
        guard guvenliDokun(app, .button, ["CLOSE", "KAPAT"], adim: 14) else {
            print("=== X262 \(dil) \(ad): CLOSE güvenli konuma gelmedi ===")
            return false
        }
        bekle(3)
        let kaldi = app.buttons.matching(NSPredicate(format: "label == %@ OR label == %@", "CLOSE", "KAPAT")).count
        print("=== X262 \(dil) \(ad): CLOSE basıldı · sonra CLOSE sayısı \(kaldi) ===")
        return true
    }

    /// Teminat alanı: yer tutucusu «0» olan TEK alan (TP/SL «price» · TRAIL «distance» · SK·AI komut alanı başka).
    private func marjAlani(_ app: XCUIApplication) -> XCUIElement? {
        for _ in 0...4 {
            let q = app.textFields.matching(NSPredicate(format: "placeholderValue == %@", "0"))
            if q.count > 0, q.element(boundBy: 0).isHittable { return q.element(boundBy: 0) }
            app.swipeUp(velocity: .slow); bekle(0.5)
        }
        return nil
    }

    private func marjYaz(_ app: XCUIApplication, _ metin: String) -> Bool {
        basaDon(app)
        guard let alan = marjAlani(app) else { print("=== X262 teminat alanı ölçülemedi ==="); return false }
        alan.tap()
        bekle(0.4)
        alan.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 12) + metin)
        bekle(0.4)
        klavyeKapat(app)
        return true
    }

    private func kos(_ dil: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-uiProbe", "terminal"]
        app.launch()
        bekle(11)
        let dugmeler = app.buttons.allElementsBoundByIndex.prefix(40).map { "«\($0.label)»" }.joined(separator: " ")
        print("=== X262 \(dil) düğmeler: \(dugmeler) ===")
        if let fun = ilk(app, .button, ["FUN"]) { fun.tap(); bekle(1.5) }
        // Önceki koşudan açık pozisyon kaldıysa kapat (her pozisyon kapatılır).
        if kapatVarsa(app, dil, "temizlik") { seri(app, dil, "0-temizlik-karne", 1) }

        // 1 · teminat boş → SHORT
        basaDon(app)
        _ = marjYaz(app, "")
        if !guvenliDokun(app, .button, ["SHORT"], adim: 4) { print("=== X262 \(dil) SHORT ölçülemedi ===") }
        bekle(1.5)
        olc(app, dil, "1-teminat-bos", ["Enter a margin first", "Önce teminat gir"])
        kaydet("1-teminat-bos", dil)

        // 2 · teminat $1 → SHORT kotasyonu
        _ = marjYaz(app, "1")
        bekle(3)
        olc(app, dil, "2-kotasyon", ["Liquidation", "Likidasyon", "Entry (est.)", "Giriş (tahmini)"])
        kaydet("2-kotasyon-a", dil)
        app.swipeUp(velocity: .slow); bekle(0.8)
        kaydet("2-kotasyon-b", dil)

        // 3 · SHORT $1 aç → kart → tahta → kapat → karne → kayıt
        _ = marjYaz(app, "1")   // 1. adımın çalışan yolu: alan görünür → tuş hemen üstünde
        if !guvenliDokun(app, .button, ["SHORT"], adim: 4) { print("=== X262 \(dil) SHORT (aç) ölçülemedi ===") }
        bekle(5)
        seri(app, dil, "3-short-acik", 2)
        basaDon(app)
        if guvenliDokun(app, .button, ["↓ BTC", "↑ BTC"], adim: 30) {
            bekle(1.2)
            olc(app, dil, "3-tahta", ["entry $", "giriş $"])
            kaydet("3-tahta-ayrinti", dil)
        } else { print("=== X262 \(dil) tahta satırı ölçülemedi (BTC satırı yok) ===") }
        if kapatVarsa(app, dil, "short") {
            olc(app, dil, "3-short-karne", ["Break-even move", "Başa baş hareketi", "Costs", "Maliyetler"])   // Onay 287 (1a)
            seri(app, dil, "3-short-karne", 4)
            if guvenliDokun(app, .button, ["Down to the record", "Kayda in"], adim: 6) {
                bekle(2)
                seri(app, dil, "3-kayit", 2)
            }
        }

        // (4 · LONG adımı çıkarıldı: kabul listesi SHORT karnesini ister; süre 9 dk kilit penceresine sığsın.)
        // Son güvence: açık pozisyon kalmasın.
        _ = kapatVarsa(app, dil, "son")
        app.terminate()
    }

    /// 6 · tahta satırı: sunucu tahtası 60 sn'de bir yenilenir (`SKTahtaPaneli` `.task`). Açık pozisyon varsa
    /// yenisi açılmaz (tahta onu zaten taşır); yoksa $1 SHORT açılır ve 65 sn beklenir. Tahta uzun işlem kaydının
    /// altında: TAM kaydırmayla inilir, satır bulununca sekme çubuğunun üstüne küçük adımla getirilir.
    private func tahta(_ dil: String) {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-uiProbe", "terminal"]
        app.launch()
        bekle(11)
        if let fun = ilk(app, .button, ["FUN"]) { fun.tap(); bekle(1.5) }
        let acik = app.buttons.matching(NSPredicate(format: "label == %@ OR label == %@", "CLOSE", "KAPAT")).count > 0
        print("=== X262 \(dil) tahta: başta açık pozisyon \(acik ? "var" : "yok") ===")
        if !acik {
            _ = marjYaz(app, "1")
            if !guvenliDokun(app, .button, ["SHORT"], adim: 4) { print("=== X262 \(dil) tahta SHORT ölçülemedi ===") }
            bekle(65)
        }
        basaDon(app)
        let boy = app.windows.firstMatch.frame.height
        var dokundu = false
        for _ in 0..<30 {
            let q = app.buttons.matching(NSPredicate(format: "label CONTAINS %@ OR label CONTAINS %@", "↓ BTC", "↑ BTC"))
            if q.count > 0, q.element(boundBy: 0).isHittable {
                let e = q.element(boundBy: 0)
                for _ in 0..<4 where e.frame.maxY > boy * 0.65 { kucukKaydir(app, yukari: true); bekle(0.4) }
                e.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.5)).tap()
                dokundu = true
                break
            }
            app.swipeUp(velocity: .fast); bekle(0.3)
        }
        if dokundu {
            bekle(1.2)
            olc(app, dil, "6-tahta", ["entry $", "giriş $"])
            kaydet("6-tahta-ayrinti", dil)
        } else { print("=== X262 \(dil) tahta satırı ölçülemedi (BTC satırı yok) ===") }
        _ = kapatVarsa(app, dil, "tahta-kapat")
        _ = kapatVarsa(app, dil, "tahta-son")
        app.terminate()
    }

    func testTahtaEN() { tahta("en") }
    func testTahtaTR() { tahta("tr") }
    func testEN() { kos("en") }
    func testTR() { kos("tr") }
}
