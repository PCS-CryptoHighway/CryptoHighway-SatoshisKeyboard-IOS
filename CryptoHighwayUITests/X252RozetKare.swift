//
//  X252RozetKare.swift
//  CryptoHighwayUITests
//
//  X252 (KARAR 97 Ek 1) · orkestra borç kareleri (X255 · X259). Yalnız yerel dev API. Oyuncunun yolundan; her adım bir
//  kare + «=== X252 …» satırı (rozet sözü ve üst bölgedeki sayılar erişilebilirlik ağacından okunur, uydurma yok).
//    · testP08   — P08 «Likidasyon çizgini vaktinde oku»: açılış · 45 sn sonra (pozisyon yok) · OPEN → pozisyon ·
//                  CLOSE → pozisyon yok. Rozet: önce «CANLI» (S13) · sonra «SON İŞLEM»; pozisyonda «CANLI».
//    · testP04   — ekranı spot akışı besleyen ders («Bölge çiz»): rozet «CANLI» kalır; bölge çizen grafik (X255-b).
//    · testPro   — Pro grafiği: varsayılan · «Tümü» (log) · 1D/1GÜN (doğrusal) · 24 sa Düşük ≤ fiyat ≤ Yüksek (X259).
//  `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_ETIKET` (önce|sonra). Perf YOK.
//

import XCTest

final class X252RozetKare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }
    private var etiket: String { env["SK_ETIKET"] ?? "kare" }
    private var dil: String { tr ? "tr" : "en" }

    private func iz(_ s: String) { print("=== X252 \(etiket) \(dil) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(etiket)-\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        iz("kare \(ad) \(Date())")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(etiket)-\(dil)-\(ad).png"))
    }

    private static let rozetSozleri = ["LIVE", "Live prices", "CANLI", "Canlı fiyatlar", "LAST TRADE", "SON İŞLEM",
                                       "CONNECTING", "BAĞLANIYOR", "OFFLINE", "ÇEVRİMDIŞI"]

    /// Rozet sözü + üst bölgedeki (y < sınır) bütün etiketler — ölçülen, yorum yok.
    private func oku(_ app: XCUIApplication, _ ad: String, sinir: CGFloat = 260) {
        let rozet = app.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", Self.rozetSozleri))
            .allElementsBoundByIndex.filter { $0.exists && $0.frame.minY < sinir }
        iz("\(ad) rozet: \(rozet.isEmpty ? "ölçülemedi (öğe yok)" : rozet.map { "«\($0.label)» y\(Int($0.frame.minY))" }.joined(separator: " "))")
        let ustler = app.staticTexts.allElementsBoundByIndex.filter { $0.exists && $0.frame.minY < sinir && $0.frame.minY > 40 }
        iz("\(ad) üst: " + ustler.map { "«\($0.label)»" }.joined(separator: " "))
    }

    private func etiketler(_ app: XCUIApplication, _ ad: String, iceren: [String]) {
        for s in iceren {
            let l = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] %@", s)).allElementsBoundByIndex
                .filter { $0.exists }
            iz("\(ad) «\(s)»: " + (l.isEmpty ? "yok" : l.prefix(6).map { "«\($0.label)» y\(Int($0.frame.minY))" }.joined(separator: " ")))
        }
    }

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

    private func baslat() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", dil]
        app.launch()
        sleep(4)
        return app
    }

    private func dugme(_ app: XCUIApplication, _ adlar: [String]) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label IN %@", adlar)).firstMatch
    }

    /// Train › LESSONS › ders kartı › START/CONTINUE (KaydiriciPencere `ac` emsali).
    private func dersAc(_ app: XCUIApplication, _ baslik: String) -> Bool {
        let train = dugme(app, ["Train"])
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
        sleep(8)
        return true
    }

    func testP08() {
        let app = baslat()
        guard dersAc(app, tr ? "Likidasyon çizgini vaktinde oku" : "Read your liquidation line in time") else {
            kaydet("p08-olculemedi"); iz("ölçülemedi: P08 açılmadı"); return
        }
        basa(app)
        kaydet("p08-acilis")
        oku(app, "p08-acilis")
        sleep(45)
        kaydet("p08-45sn")
        oku(app, "p08-45sn")
        // Grafik (X255-b): ekranı aşağı kaydırmadan önce grafik görünür; bir adım kaydırıp grafiği tam al.
        kaydir(app, adim: 0.22)
        sleep(2)
        kaydet("p08-grafik")
        etiketler(app, "p08-grafik", iceren: ["LIQ", "ENTRY", "GİRİŞ"])
        // Oynanış: OPEN → pozisyon (rozet canlıya döner) → CLOSE → pozisyon yok (geri döner).
        var n = 0
        let ac = app.buttons.matching(NSPredicate(format: tr ? "label ENDSWITH %@" : "label BEGINSWITH %@", tr ? " AÇ" : "OPEN ")).firstMatch
        while !(ac.exists && ac.isHittable) && n < 6 { kaydir(app); sleep(1); n += 1 }
        guard ac.exists, ac.isHittable, ac.isEnabled else { kaydet("p08-ac-yok"); iz("ölçülemedi: OPEN tuşu yok/kapalı"); return }
        iz("open «\(ac.label)»")
        ac.tap()
        sleep(8)
        basa(app)
        kaydet("p08-pozisyon")
        oku(app, "p08-pozisyon")
        sleep(5)
        oku(app, "p08-pozisyon-5sn")
        let kapat = dugme(app, ["CLOSE POSITION", "POZİSYONU KAPAT"])
        n = 0
        while !(kapat.exists && kapat.isHittable) && n < 8 { kaydir(app); sleep(1); n += 1 }
        guard kapat.exists, kapat.isHittable else { kaydet("p08-kapat-yok"); iz("ölçülemedi: CLOSE tuşu yok"); return }
        kapat.tap()
        sleep(8)
        basa(app)
        kaydet("p08-kapandi")
        oku(app, "p08-kapandi")
        app.terminate()
    }

    func testP04() {
        let app = baslat()
        guard dersAc(app, tr ? "Bölge çiz" : "Draw zones") else { kaydet("p04-olculemedi"); iz("ölçülemedi: P04 açılmadı"); return }
        basa(app)
        kaydet("p04-acilis")
        oku(app, "p04-acilis")
        sleep(10)
        kaydet("p04-10sn")
        oku(app, "p04-10sn")
        kaydir(app, adim: 0.22)
        sleep(2)
        kaydet("p04-grafik")
        app.terminate()
    }

    func testPro() {
        let app = baslat()
        let pro = dugme(app, ["Pro"])
        guard pro.waitForExistence(timeout: 20) else { kaydet("pro-olculemedi"); iz("ölçülemedi: Pro sekmesi yok"); return }
        pro.tap()
        sleep(15)
        kaydet("pro-varsayilan")
        etiketler(app, "pro-varsayilan", iceren: ["24h", "24sa", "$"])
        let tumu = dugme(app, ["All", "Tümü"])
        if tumu.waitForExistence(timeout: 5) {
            tumu.tap(); sleep(10)
            kaydet("pro-tumu")
        } else { iz("ölçülemedi: Tümü tuşu yok") }
        let gun = dugme(app, ["1D", "1GÜN"])
        if gun.waitForExistence(timeout: 5) {
            gun.tap(); sleep(10)
            kaydet("pro-1gun")
        } else { iz("ölçülemedi: 1D tuşu yok") }
        // X259: 24 sa uçları canlı fiyatla aynı karede.
        var n = 0
        let yuksek = app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS[c] %@", tr ? "24sa Yüksek" : "24h High")).firstMatch
        while !(yuksek.exists && yuksek.isHittable) && n < 6 { kaydir(app, adim: 0.2); sleep(1); n += 1 }
        kaydet("pro-24sa")
        etiketler(app, "pro-24sa", iceren: ["24h", "24sa", "$"])
        app.terminate()
    }
}
