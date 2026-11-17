//
//  X404KareOlcum.swift
//  CryptoHighwayUITests
//
//  X404 KARESİ (Onay 296 Ş2) — formun «yazılı ama okunamayan sayı» bandı, EN + TR, SANAL $:
//   1 · teminat 1 · TP belirsiz (EN «95,000» · TR «95.000») → LONG → bant «Enter a plain number…» /
//       «Düz bir sayı gir…», açılış yok
//   2 · TP «95000» yazılınca bant silinir (girdi değişti; LONG'a BASILMAZ, pozisyon açılmaz)
//   3 · TP boş · teminat belirsiz (EN «10,000» · TR «10.000») → LONG → aynı bant («Önce teminat gir» değil)
//  Kare `SK_KARE_DIZIN` dizinine `<etiket>-<dil>-<ad>.png`; ölçümler `=== X404 …` satırlarında.
//  Sahte veri yok: hesap ne taşıyorsa o; görünmeyen «ölçülemedi».
//

import XCTest

final class X404KareOlcum: XCTestCase {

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
            let tam = ["LONG", "SHORT", "FUN"].contains(p)
            let q = app.descendants(matching: tur).matching(NSPredicate(format: tam ? "label == %@" : "label CONTAINS %@", p))
            for i in 0..<min(q.count, 12) where q.element(boundBy: i).exists && q.element(boundBy: i).isHittable {
                return q.element(boundBy: i)
            }
        }
        return nil
    }

    private func kucukKaydir(_ app: XCUIApplication, yukari: Bool) {
        let w = app.windows.firstMatch
        let bas = w.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: yukari ? 0.55 : 0.30))
        let son = w.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: yukari ? 0.30 : 0.55))
        bas.press(forDuration: 0.05, thenDragTo: son, withVelocity: .slow, thenHoldForDuration: 0.1)
    }

    /// Yüzen sekme çubuğu ekranın altını örter: öğe üst %65'e gelene dek kaydırılır, sonra merkezine dokunulur.
    private func guvenliDokun(_ app: XCUIApplication, _ parca: [String], adim: Int = 8) -> Bool {
        let boy = app.windows.firstMatch.frame.height
        for _ in 0...adim {
            if let e = ilk(app, .button, parca) {
                if e.frame.maxY < boy * 0.65 && e.frame.minY > 90 {
                    e.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
                    return true
                }
                kucukKaydir(app, yukari: e.frame.minY > 90)
            } else {
                kucukKaydir(app, yukari: true)
            }
            bekle(0.5)
        }
        return false
    }

    private func klavyeKapat(_ app: XCUIApplication) {
        guard app.keyboards.count > 0 else { return }
        if let d = ilk(app, .button, ["DONE", "Done", "TAMAM", "Bitti", "BİTTİ"]) { d.tap(); bekle(0.5) }
    }

    private func basaDon(_ app: XCUIApplication) {
        klavyeKapat(app)
        for _ in 0..<5 { app.swipeDown(velocity: .fast) }
        bekle(0.6)
    }

    private func alan(_ app: XCUIApplication, _ yerTutucu: String) -> XCUIElement? {
        for _ in 0...6 {
            let q = app.textFields.matching(NSPredicate(format: "placeholderValue == %@", yerTutucu))
            if q.count > 0, q.element(boundBy: 0).isHittable { return q.element(boundBy: 0) }
            kucukKaydir(app, yukari: true); bekle(0.5)
        }
        return nil
    }

    private func yaz(_ app: XCUIApplication, _ dil: String, _ yerTutucu: String, _ metin: String) {
        basaDon(app)
        guard let a = alan(app, yerTutucu) else { print("=== X404 \(dil) «\(yerTutucu)» alanı ölçülemedi ==="); return }
        a.tap(); bekle(0.4)
        a.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 12) + metin)
        bekle(0.4)
        print("=== X404 \(dil) «\(yerTutucu)» alanına «\(metin)» yazıldı · alan değeri «\(a.value as? String ?? "?")» ===")
        klavyeKapat(app)
    }

    private func olc(_ app: XCUIApplication, _ dil: String, _ ad: String, _ parcalar: [String]) {
        for p in parcalar {
            let q = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", p))
            let ornek = (0..<min(q.count, 3)).map { "«\(q.element(boundBy: $0).label)»" }.joined(separator: " ")
            print("=== X404 \(dil) \(ad) '\(p)': \(q.count == 0 ? "yok" : "\(q.count) · \(ornek)") ===")
        }
    }

    private func kos(_ dil: String) {
        let tr = dil == "tr"
        let fiyat = tr ? "fiyat" : "price"
        let bant = tr ? "Düz bir sayı gir" : "Enter a plain number"
        let teminatSozu = tr ? "Önce teminat gir" : "Enter a margin first"
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-uiProbe", "terminal"]
        app.launch()
        bekle(11)
        if let fun = ilk(app, .button, ["FUN"]) { fun.tap(); bekle(1.5) }

        // 1 · teminat 1 · TP belirsiz → LONG → bant, açılış yok
        yaz(app, dil, "0", "1")
        yaz(app, dil, fiyat, tr ? "95.000" : "95,000")
        basaDon(app)
        if !guvenliDokun(app, ["LONG"], adim: 6) { print("=== X404 \(dil) LONG ölçülemedi ===") }
        bekle(1.5)
        olc(app, dil, "1-tp-belirsiz", [bant, teminatSozu, "CLOSE", "KAPAT"])
        kaydet("1-tp-belirsiz-bant", dil)

        // 2 · TP 95000 → bant silinir (LONG'a basılmaz)
        yaz(app, dil, fiyat, "95000")
        bekle(1)
        olc(app, dil, "2-tp-duz", [bant])
        kaydet("2-tp-duz-bant-silindi", dil)

        // 3 · TP boş · teminat belirsiz → LONG → aynı bant
        yaz(app, dil, fiyat, "")
        yaz(app, dil, "0", tr ? "10.000" : "10,000")
        basaDon(app)
        if !guvenliDokun(app, ["LONG"], adim: 6) { print("=== X404 \(dil) LONG (teminat) ölçülemedi ===") }
        bekle(1.5)
        olc(app, dil, "3-teminat-belirsiz", [bant, teminatSozu, "CLOSE", "KAPAT"])
        kaydet("3-teminat-belirsiz-bant", dil)

        // Temizlik: alanlar boş bırakılır (bir sonraki koşu temiz başlar)
        yaz(app, dil, "0", "")
    }

    func testEN() { kos("en") }
    func testTR() { kos("tr") }
}
