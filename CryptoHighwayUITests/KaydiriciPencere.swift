//
//  KaydiriciPencere.swift
//  CryptoHighwayUITests
//
//  P10 KUYRUK K4 · elle kaydırıcı (orkestra 938ef051, yalnız yerel dev API, sessiz pencere). `SKKaldiracKaydirici`
//  (P08 kaldıraç + P10 tahmin) sayfanın dikey kaydırmasını yutmuyor mu (iOS sk bea805e6, P10 KUYRUK K1)?
//  Oyuncunun yolundan: Train › LESSONS › ders kartı › oynatıcı › sürgü. Her ölçüm iki kare + bir «=== KAY …» satırı:
//    · DIKEY  — sürgünün ortasından 160 pt aşağı: değer AYNI kalmalı, sayfa kaymalı (sürgünün minY'si değişir).
//    · YATAY  — ortadan 90 pt sağa, 6 pt dikey titreşimle: değer DEĞİŞMELİ; sayfanın kayması pt olarak yazılır.
//    · DOKUN  — sürgünün %25'ine tek dokunuş: değer DEĞİŞMELİ (anında karar).
//  `SK_DERS` p08|p10 · `SK_DIL` en|tr · `SK_KARE_DIZIN`. Sefer AÇILMAZ (açık sefer yoksa «ölçülemedi»). Perf YOK.
//

import XCTest

final class KaydiriciPencere: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var ders: String { env["SK_DERS"] ?? "p08" }

    private func iz(_ s: String) { print("=== KAY \(ders) \(s) \(Date()) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        iz("kare \(ad)")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ders)-\(ad).png"))
    }

    private var baslik: String {
        switch (ders, tr) {
        case ("p10", false): return "Correlation: moving together"
        case ("p10", true): return "Korelasyon: birlikte hareket"
        case (_, false): return "Read your liquidation line in time"
        case (_, true): return "Likidasyon çizgini vaktinde oku"
        }
    }

    /// Kenardan (sürgüye değmeden) sayfa kaydırması.
    private func kaydir(_ app: XCUIApplication, yukari: Bool = true, adim: CGFloat = 0.30) {
        let w = app.windows.firstMatch
        let x = 4 / max(1, w.frame.width)
        let bas: CGFloat = yukari ? 0.78 : 0.22
        w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas))
            .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas + (yukari ? -adim : adim))))
    }

    private func basa(_ app: XCUIApplication) {
        for _ in 0..<8 { kaydir(app, yukari: false); usleep(250_000) }
    }

    private func olculemedi(_ ne: String, _ kare: String) {
        kaydet(kare)
        iz("ölçülemedi: \(ne)")
    }

    private func ac(_ app: XCUIApplication) -> Bool {
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", tr ? "tr" : "en"]
        app.launch()
        sleep(4)
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
        guard train.waitForExistence(timeout: 20) else { return false }
        train.tap()
        sleep(3)
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] %@", baslik)).firstMatch
        for _ in 0..<3 {
            basa(app)
            let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
                .filter { $0.isHittable }
            if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
            var n = 0
            while !kart.exists && n < 16 { kaydir(app); sleep(1); n += 1 }
            if kart.exists { break }
        }
        guard kart.exists else { return false }
        var k = 0
        while kart.frame.minY > app.windows.firstMatch.frame.height * 0.55 && k < 8 { kaydir(app); sleep(1); k += 1 }
        guard let t = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT", "CONTINUE", "DEVAM", "DEVAM ET"]))
            .allElementsBoundByIndex.filter({ $0.frame.minY > kart.frame.minY }).min(by: { $0.frame.minY < $1.frame.minY })
        else { return false }
        t.tap()
        sleep(6)
        return true
    }

    /// K19: sürgünün VoiceOver adı dersinki — P08 «LEVERAGE/KALDIRAÇ», P10 tahmin etiketi (artık «LEVERAGE» DEĞİL).
    private var surguAdi: String {
        switch (ders, tr) {
        case ("p10", false): return "YOUR GUESS · -1 … +1"
        case ("p10", true): return "TAHMİNİN · -1 … +1"
        case (_, false): return "LEVERAGE"
        case (_, true): return "KALDIRAÇ"
        }
    }

    /// Sürgü: bu adı taşıyan öğelerin EN ALTTAKİ (aynı metinli başlık `Text` sürgünün üstünde durur). SwiftUI
    /// `accessibilityAdjustableAction` öğesi XCUITest'te `slider` tipiyle gelmiyor (11-06 kare: `sliders` boş).
    private func surgu(_ app: XCUIApplication) -> XCUIElement {
        let l = app.descendants(matching: .any).matching(NSPredicate(format: "label == %@", surguAdi)).allElementsBoundByIndex
            .filter { $0.exists && $0.frame.height > 20 }
        return l.max(by: { $0.frame.minY < $1.frame.minY }) ?? app.sliders.matching(NSPredicate(format: "label == %@", surguAdi)).firstMatch
    }

    /// Sürgü ekranın ortasına gelene dek kenardan kaydır.
    private func surguyeGel(_ app: XCUIApplication) -> XCUIElement? {
        let s = surgu(app)
        let h = app.windows.firstMatch.frame.height
        var n = 0
        while !(s.exists && s.frame.midY > h * 0.35 && s.frame.midY < h * 0.65) && n < 30 {
            kaydir(app, yukari: !s.exists || s.frame.midY > h * 0.65, adim: 0.15)
            usleep(600_000); n += 1
        }
        return s.exists && s.isHittable ? s : nil
    }

    private func deger(_ e: XCUIElement) -> String { (e.value as? String) ?? "?" }

    func testKaydirici() {
        let app = XCUIApplication()
        guard ac(app) else { olculemedi("ders kartı/oynatıcı açılamadı", "acilis"); return }
        var bulunan = surguyeGel(app)
        // Orkestra onayı (11-06): `SK_SEFER_AC=1` → sefer yoksa TEK yeni sefer (P08: yalnız YENİ POZİSYON sürgüsü, pozisyon AÇILMAZ).
        if bulunan == nil, env["SK_SEFER_AC"] == "1" {
            let start = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT"])).allElementsBoundByIndex
                .filter { $0.isHittable }.max(by: { $0.frame.minY < $1.frame.minY })
            if let start {
                kaydet("0-sefer-once")
                iz("TEK sefer açılıyor")
                start.tap()
                sleep(8)
                bulunan = surguyeGel(app)
            }
        }
        guard let s = bulunan else { olculemedi("sürgü yok (açık sefer/tur yok)", "surgu-yok"); return }
        guard s.isEnabled else { olculemedi("sürgü kilitli", "surgu-kilitli"); return }
        iz("sürgü öğesi tip \(s.elementType.rawValue) çerçeve \(s.frame)")
        let yanlis = app.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", ["LEVERAGE", "KALDIRAÇ"])).count
        iz("VOICEOVER ad «\(s.label)» değer «\(deger(s))» · " + (ders == "p10" ? "LEVERAGE adlı sürgü \(yanlis) · " : "")
           + (s.label == surguAdi && (ders != "p10" || yanlis == 0) ? "GEÇTİ" : "KALDI"))
        // KONTROL — aynı çekiş sürgünün 60 pt altından (hareketsiz satır): XCUITest çekişi sayfayı kaydırıyor mu?
        let yk = s.frame.minY
        let alt = s.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).withOffset(CGVector(dx: 0, dy: 60))
        alt.press(forDuration: 0.05, thenDragTo: alt.withOffset(CGVector(dx: 0, dy: 160)))
        sleep(2)
        iz("KONTROL satırdan çekiş · sayfa kayması \(Int((yk - s.frame.minY).rounded())) pt")
        guard surguyeGel(app) != nil else { olculemedi("kontrolden sonra sürgü yok", "kontrol"); return }

        // DIKEY
        var d0 = deger(s), y0 = s.frame.minY
        kaydet("1-dikey-once")
        let orta = s.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        // Parmak AŞAĞI (sayfa en altta durabilir: yukarı çekiş kayacak yer bulamaz — 11-06 ilk koşu 0 pt).
        orta.press(forDuration: 0.05, thenDragTo: orta.withOffset(CGVector(dx: 0, dy: 160)))
        sleep(2)
        kaydet("1-dikey-sonra")
        iz("DIKEY değer \(d0) → \(deger(s)) · sayfa kayması \(Int((y0 - s.frame.minY).rounded())) pt · "
           + (deger(s) == d0 && abs(y0 - s.frame.minY) > 40 ? "GEÇTİ" : "KALDI"))

        // YATAY (sürgü yeniden ortaya)
        guard let s2 = surguyeGel(app) else { olculemedi("dikeyden sonra sürgü kayboldu", "2-surgu-yok"); return }
        d0 = deger(s2); y0 = s2.frame.minY
        kaydet("2-yatay-once")
        let bas = s2.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        bas.press(forDuration: 0.05, thenDragTo: bas.withOffset(CGVector(dx: 90, dy: 6)))
        sleep(2)
        kaydet("2-yatay-sonra")
        iz("YATAY değer \(d0) → \(deger(s2)) · sayfa kayması \(Int((y0 - s2.frame.minY).rounded())) pt · "
           + (deger(s2) != d0 ? "GEÇTİ" : "KALDI"))

        // DOKUN
        d0 = deger(s2)
        s2.coordinate(withNormalizedOffset: CGVector(dx: 0.25, dy: 0.5)).tap()
        sleep(2)
        kaydet("3-dokun-sonra")
        iz("DOKUN değer \(d0) → \(deger(s2)) · " + (deger(s2) != d0 ? "GEÇTİ" : "KALDI"))
    }
}
