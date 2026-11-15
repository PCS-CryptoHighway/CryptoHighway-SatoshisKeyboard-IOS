//
//  X286KareOlcum.swift
//  CryptoHighwayUITests
//
//  X286 KARESİ (TF 2017 pozisyon akışı 2 · KARAR 161) — oyuncunun yolu, EN + TR, SANAL $:
//   1 · B108  teminat $10 + yanlış taraftaki TP (1) → LONG: ret bandı 1,5 sn'de ve 5 sn'lik tazelemeden SONRA (8 sn)
//   2 · (5)(6) kotasyon listesinin dibi: «Kayma (tahmini)» + toplam maliyet dipnotu
//   3 · LONG $10 aç (tetiksiz) → uygulamayı yeniden aç (teminat boş): B99-a başlık = yuva · B89 tahta ayrıntısı
//   4 · (7)  açık kartta TRAIL %0,01 → gözcü kapatana dek bekle (en çok 100 sn) → karnenin tek satır haberi
//   5 · B18  SK·AI çip satırı
//  Açılan HER pozisyon kapatılır; başlangıçta açık pozisyon varsa önce o kapatılır. Hesap kilidi 6 dk: bir dil tek koşu.
//  Kare `SK_KARE_DIZIN` dizinine `<etiket>-<dil>-<ad>.png`; ölçümler `=== X286 …` satırlarında. Görünmeyen «ölçülemedi».
//

import XCTest

final class X286KareOlcum: XCTestCase {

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
            let tam = ["CLOSE", "KAPAT", "FUN"].contains(p)
            let q = app.descendants(matching: tur).matching(NSPredicate(format: tam ? "label == %@" : "label CONTAINS %@", p))
            for i in 0..<min(q.count, 12) where q.element(boundBy: i).exists && q.element(boundBy: i).isHittable {
                return q.element(boundBy: i)
            }
        }
        return nil
    }

    /// Yüzen sekme çubuğu ekranın altını örter: öğe üst %65'e gelene dek küçük adımla kaydırılır, merkezine dokunulur.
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
                if abs(e.frame.minY - once) < 4 {
                    if once > 90 { app.swipeUp(velocity: .slow) } else { app.swipeDown(velocity: .slow) }
                }
            } else {
                kucukKaydir(app, yukari: true)
            }
            bekle(0.5)
        }
        return false
    }

    private func kucukKaydir(_ app: XCUIApplication, yukari: Bool) {
        let w = app.windows.firstMatch
        let bas = w.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: yukari ? 0.55 : 0.30))
        let son = w.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: yukari ? 0.30 : 0.55))
        bas.press(forDuration: 0.05, thenDragTo: son, withVelocity: .slow, thenHoldForDuration: 0.1)
    }

    /// Öğeyi ekranın üst yarısına getir (dokunmadan).
    private func goster(_ app: XCUIApplication, _ tur: XCUIElement.ElementType, _ parca: [String], adim: Int = 14) -> Bool {
        let boy = app.windows.firstMatch.frame.height
        for _ in 0...adim {
            if let e = ilk(app, tur, parca) {
                if e.frame.maxY < boy * 0.70 && e.frame.minY > 90 { return true }
                kucukKaydir(app, yukari: e.frame.minY > 90)
            } else {
                app.swipeUp(velocity: .slow)
            }
            bekle(0.5)
        }
        return false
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
            print("=== X286 \(dil) \(ad) '\(p)': \(q.count == 0 ? "ölçülemedi (öğe yok)" : "\(q.count) · \(ornek)") ===")
        }
    }

    private func kapatVarsa(_ app: XCUIApplication, _ dil: String, _ ad: String) -> Bool {
        basaDon(app)
        let q = app.buttons.matching(NSPredicate(format: "label == %@ OR label == %@", "CLOSE", "KAPAT"))
        guard q.count > 0 else { print("=== X286 \(dil) \(ad): açık pozisyon yok ==="); return false }
        guard guvenliDokun(app, .button, ["CLOSE", "KAPAT"], adim: 14) else {
            print("=== X286 \(dil) \(ad): CLOSE güvenli konuma gelmedi ==="); return false
        }
        bekle(3)
        print("=== X286 \(dil) \(ad): CLOSE basıldı ===")
        return true
    }

    /// Formun alanı: yer tutucusuyla (teminat «0», TP «price»/«fiyat» ilk alan).
    private func alan(_ app: XCUIApplication, _ yerTutucu: [String]) -> XCUIElement? {
        for _ in 0...4 {
            for y in yerTutucu {
                let q = app.textFields.matching(NSPredicate(format: "placeholderValue == %@", y))
                if q.count > 0, q.element(boundBy: 0).isHittable { return q.element(boundBy: 0) }
            }
            app.swipeUp(velocity: .slow); bekle(0.5)
        }
        return nil
    }

    /// Formun `sira`ncı metin alanı (belge sırası: teminat 0 · TP 1 · SL 2 · TRAIL 3): baştan küçük adımla üst %65'e getirilir.
    private func formAlani(_ app: XCUIApplication, _ sira: Int) -> XCUIElement? {
        basaDon(app)
        let boy = app.windows.firstMatch.frame.height
        let alanlar = (0..<min(app.textFields.count, 8)).map { i -> String in
            let e = app.textFields.element(boundBy: i)
            return "[\(i) ph=\(e.placeholderValue ?? "-") lbl=\(e.label) y=\(Int(e.frame.minY))]"
        }.joined(separator: " ")
        print("=== X286 metin alanları: \(alanlar) ===")
        guard app.textFields.count > sira else { return nil }
        let e = app.textFields.element(boundBy: sira)
        for _ in 0..<12 {
            if e.isHittable && e.frame.maxY < boy * 0.65 && e.frame.minY > 90 { return e }
            kucukKaydir(app, yukari: e.frame.minY > 90)
            bekle(0.4)
        }
        return nil
    }

    private func formYaz(_ app: XCUIApplication, _ sira: Int, _ metin: String) -> Bool {
        guard let a = formAlani(app, sira) else { print("=== X286 form alanı \(sira) ölçülemedi ==="); return false }
        a.tap()
        bekle(0.4)
        a.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 12) + metin)
        bekle(0.4)
        klavyeKapat(app)
        return true
    }

    /// Formun LONG tuşu: baştan aranır (kayık sayfada alt kartlara inmesin).
    private func longBas(_ app: XCUIApplication) -> Bool {
        basaDon(app)
        let boy = app.windows.firstMatch.frame.height
        let q = app.buttons.matching(NSPredicate(format: "label == %@", "LONG"))
        guard q.count > 0 else { return false }
        let e = q.element(boundBy: 0)
        for _ in 0..<10 {
            if e.isHittable && e.frame.maxY < boy * 0.65 && e.frame.minY > 90 {
                e.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
                return true
            }
            kucukKaydir(app, yukari: e.frame.minY > 90)
            bekle(0.4)
        }
        return false
    }

    private func yaz(_ app: XCUIApplication, _ yerTutucu: [String], _ metin: String) -> Bool {
        guard let a = alan(app, yerTutucu) else { print("=== X286 alan \(yerTutucu) ölçülemedi ==="); return false }
        a.tap()
        bekle(0.4)
        a.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 12) + metin)
        bekle(0.4)
        klavyeKapat(app)
        return true
    }

    private func baslat(_ dil: String) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil, "-uiProbe", "terminal"]
        app.launch()
        bekle(11)
        if let fun = ilk(app, .button, ["FUN"]) { fun.tap(); bekle(1.5) }
        return app
    }

    private func kos(_ dil: String) {
        var app = baslat(dil)
        if kapatVarsa(app, dil, "temizlik") { bekle(1) }

        // 1 · B108 — ret bandı tazelemeden sonra
        _ = formYaz(app, 0, "10")
        _ = formYaz(app, 1, "1")
        if !longBas(app) { print("=== X286 \(dil) LONG (ret) ölçülemedi ===") }
        bekle(1.5)
        olc(app, dil, "1-ret-1.5sn", ["wrong side", "yanlış tarafında"])
        kaydet("b108-ret-1sn", dil)
        bekle(6.5)   // kotasyon tazelemesi 5 sn: en az bir tur geçti
        olc(app, dil, "1-ret-8sn", ["wrong side", "yanlış tarafında"])
        kaydet("b108-ret-8sn", dil)
        _ = formYaz(app, 1, "")
        bekle(0.8)
        olc(app, dil, "1-ret-girdi-sonrasi", ["wrong side", "yanlış tarafında"])

        // 2 · kotasyon listesinin dibi (kayma + dipnot) — teminat $5000: giriş kayması ≈ $0,50, çıkış da sayılıyorsa ≈ $1,00
        //     (yalnız kotasyon; bu teminatla basılmaz)
        _ = formYaz(app, 0, "5000")
        bekle(3)
        _ = goster(app, .any, ["to open and close", "açıp kapatmak"], adim: 6)
        olc(app, dil, "2-kotasyon", ["Slippage (est.)", "Kayma (tahmini)", "to open and close", "açıp kapatmak"])
        kaydet("dipnot", dil)

        // 5 · B18 SK·AI çip satırı (pozisyon açmadan önce: kilit penceresine sığsın)
        basaDon(app)
        _ = goster(app, .button, ["HELP"], adim: 12)
        kaydet("b18-ajan", dil)
        _ = formYaz(app, 0, "10")

        // 3 · LONG $10 aç → yeniden aç: başlık = yuva · tahta ayrıntısı
        if !longBas(app) { print("=== X286 \(dil) LONG (aç) ölçülemedi ===") }
        bekle(4)
        app.terminate()
        app = baslat(dil)
        basaDon(app)
        _ = goster(app, .any, ["NEW POSITION", "YENİ POZİSYON"], adim: 4)
        olc(app, dil, "3-baslik", ["NEW POSITION", "YENİ POZİSYON", "1.0x", "1,0x"])
        kaydet("b99a-baslik", dil)
        _ = goster(app, .any, ["EQUIPPED KEYBOARD", "KUŞANILAN KLAVYE"], adim: 10)
        kaydet("b99a-yuva", dil)
        basaDon(app)
        var satirBulundu = false
        let boy = app.windows.firstMatch.frame.height
        for _ in 0..<24 {   // tahta uzun işlem kaydının altında: tam kaydırmayla inilir (X262 emsali)
            let q = app.buttons.matching(NSPredicate(format: "label CONTAINS %@ OR label CONTAINS %@", "↓ BTC", "↑ BTC"))
            if q.count > 0, q.element(boundBy: 0).isHittable {
                let e = q.element(boundBy: 0)
                for _ in 0..<4 where e.frame.maxY > boy * 0.6 { kucukKaydir(app, yukari: true); bekle(0.4) }
                e.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.5)).tap()
                satirBulundu = true
                break
            }
            app.swipeUp(velocity: .fast); bekle(0.3)
        }
        if satirBulundu {
            bekle(1.2)
            olc(app, dil, "3-tahta", ["Keyboard", "1.0x", "1,0x", "entry $", "giriş $"])
            kaydet("b89-tahta", dil)
        } else { print("=== X286 \(dil) tahta satırı ölçülemedi (BTC satırı yok) ===") }

        // 4 · (7) TRAIL %0,01 → gözcü kapanışı
        basaDon(app)
        var kuruldu = false
        if let t = formAlani(app, 6) {   // açık kartın TRAIL % alanı (form 0–3 · kart TP 4 · SL 5 · TRAIL 6)
            t.tap(); bekle(0.4)
            t.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 8) + (dil == "tr" ? "0,01" : "0.01"))
            klavyeKapat(app)
            kuruldu = guvenliDokun(app, .button, ["UPDATE ORDERS", "EMİRLERİ GÜNCELLE"], adim: 4)
        }
        print("=== X286 \(dil) 4-trail kuruldu: \(kuruldu) ===")
        var duyuldu = false
        if kuruldu {
            for _ in 0..<30 {
                bekle(2)
                let q = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@ OR label CONTAINS %@", "trailing stop · ", "izleyen stop · "))
                if q.count > 0 { duyuldu = true; break }
            }
        }
        olc(app, dil, "4-tetik", ["trailing stop · ", "izleyen stop · ", "trailing stop", "izleyen stop"])
        if duyuldu {
            _ = goster(app, .any, ["trailing stop · ", "izleyen stop · "], adim: 6)
            kaydet("tetik-haber", dil)
        } else { print("=== X286 \(dil) tetik kapanışı 60 sn'de gelmedi — ölçülemedi ===") }
        _ = kapatVarsa(app, dil, "tetik-sonrasi")
        app.terminate()
    }

    func testEN() { kos("en") }
    func testTR() { kos("tr") }
}
