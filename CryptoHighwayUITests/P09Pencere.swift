//
//  P09Pencere.swift
//  CryptoHighwayUITests
//
//  P09-PLAN §3 «Canlı pencere» (I-P09a + I-P09b, orkestra 938ef051, yalnız yerel dev API). Oyuncunun yolundan:
//  Train › LESSONS › P09 kartı («Trend or range: read the box» / «Trend mi yatay mı: kutuyu oku») › oynatıcı.
//  Üç sim, her biri kendi hesabıyla (çıkış/giriş yok). Hesap başına TEK sefer: sefer yoksa START'a BİR KEZ; biten
//  seferde yeni sefer AÇILMAZ. `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_MOD`:
//    · `a`  (EN) — kart · kare 1 sayaç · kutu (15M + 1H) · okuma yokken karne · TREND kilidi → kare 3 · karne.
//    · `b`  (TR) — aynı yol, YATAY kilidi → hemen ikinci kilit yolu: SPACE sebebi + geri sayım (iki kare, saniye akar).
//    · `c`  (EN, `-sk_p09_onizleme_gecikme 35`) — (1) KAPANIS: önizleme çeyrek kapanışından ÖNCE alınır, kapanıştan
//           5 sn sonra TREND → 409 satırı; (2) OTURUYOR: sonraki kapanışların ilk saniyesinde TREND (en çok `SK_C_DENEME`,
//           vars. 3); ikisi de okuma harcamaz (sunucu sırası: OTURUYOR → SPACE → KAPANIS); (3) önizleme tazelenince tek
//           gerçek kilit → (4) ana ekran `SK_ARKA_SN` (vars. 120) sn → dönüş.
//    · `ek` (EN, 1b) — bir sonraki kilit (`SK_KARAR` TREND|YATAY, vars. TREND); yuvalar doluysa kilit denenmez, sebep karesi.
//    · `bak` — kilit yok: kareler (pencere 2 · karne · BITTI).
//  Bulunamayan öğe «=== P09 ölçülemedi: … ===» satırıyla biter. Perf bu testte YOK (XCUITest a11y artefaktı).
//

import XCTest

final class P09Pencere: XCTestCase {

    // Koşucu verilmeyen değişkeni boş geçer (`${SK_BASLIK:-}`); boş = yok, yoksa `?? varsayılan` çalışmaz
    // («kart yok»: `BEGINSWITH ""` hiçbir şeyi tutmaz).
    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] == "tr" }

    private func iz(_ s: String) { print("=== P09 \(s) \(Date()) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        iz("kare \(ad)")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
    }

    private func kaydir(_ app: XCUIApplication, yukari: Bool = true, adim: CGFloat = 0.40) {
        let w = app.windows.firstMatch
        let x = 4 / max(1, w.frame.width)
        let bas: CGFloat = yukari ? 0.78 : 0.22
        let a = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas))
        let b = w.coordinate(withNormalizedOffset: CGVector(dx: x, dy: bas + (yukari ? -adim : adim)))
        a.press(forDuration: 0.05, thenDragTo: b)
    }

    private func basa(_ app: XCUIApplication) {
        for _ in 0..<8 { kaydir(app, yukari: false); usleep(250_000) }
    }

    @discardableResult
    private func goster(_ app: XCUIApplication, _ e: XCUIElement) -> Bool {
        let h = app.windows.firstMatch.frame.height
        var n = 0
        while (!e.exists || e.frame.maxY > h * 0.82 || e.frame.minY < h * 0.12) && n < 16 {
            kaydir(app, yukari: !e.exists || e.frame.maxY > h * 0.82)
            sleep(1)
            n += 1
        }
        return e.exists && e.isHittable
    }

    private func tus(_ app: XCUIApplication, _ adlar: [String]) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label IN %@", adlar)).firstMatch
    }

    private func metin(_ app: XCUIApplication, basla: String) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", basla)).firstMatch
    }

    private func olculemedi(_ app: XCUIApplication, _ ne: String, _ kare: String) {
        kaydet(kare)
        iz("ölçülemedi: \(ne)")
    }

    // MARK: - Adlar (katalog)

    private var trendAdi: String { "TREND" }
    private var yatayAdi: String { tr ? "YATAY" : "RANGE" }
    private var kutuAdi: String { tr ? "KUTU" : "BOX" }
    private var seg1h: String { tr ? "1SA" : "1H" }
    private var seg15: String { tr ? "15DK" : "15M" }
    private var kapanisMetni: String { tr ? "Yeni mum kapandı" : "A new candle closed" }
    private var oturuyorMetni: String { tr ? "15DK mumu oturuyor" : "The 15M candle is settling" }

    // MARK: - Açılış

    private func p09Ac(_ app: XCUIApplication, ekArg: [String] = []) -> Bool {
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", tr ? "tr" : "en"] + ekArg
        app.launch()
        sleep(4)
        let train = app.buttons.matching(NSPredicate(format: "label IN %@", ["Train"])).firstMatch
        guard train.waitForExistence(timeout: 20) else { return false }
        train.tap()
        sleep(3)
        return karttanAc(app)
    }

    private func karttanAc(_ app: XCUIApplication) -> Bool {
        // `SK_BASLIK`: öteki dersin kartı (K2-7 karne regresyonu, yalnız `bak`).
        let baslik = env["SK_BASLIK"] ?? (tr ? "Trend mi yatay mı: kutuyu oku" : "Trend or range: read the box")
        let kart = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] %@", baslik)).firstMatch
        for deneme in 0..<3 {
            basa(app)
            let raylar = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).allElementsBoundByIndex
                .filter { $0.isHittable }
            if let ray = raylar.max(by: { $0.frame.minX < $1.frame.minX }) { ray.tap(); sleep(3) }
            var n = 0
            while !kart.exists && n < 16 { kaydir(app); sleep(1); n += 1 }
            if kart.exists { break }
            iz("kart yok, deneme \(deneme + 1)")
        }
        guard kart.exists else { return false }
        var k = 0
        while kart.frame.minY > app.windows.firstMatch.frame.height * 0.55 && k < 8 { kaydir(app); sleep(1); k += 1 }
        kaydet("0-kart")
        guard let t = app.buttons.matching(NSPredicate(format: "label IN %@", ["START", "BAŞLAT", "CONTINUE", "DEVAM", "DEVAM ET"]))
            .allElementsBoundByIndex.filter({ $0.frame.minY > kart.frame.minY }).min(by: { $0.frame.minY < $1.frame.minY })
        else { return false }
        t.tap()
        sleep(6)
        return true
    }

    /// Kalıbın kilit paneli («BOX/KUTU» rozeti ya da TREND tuşu) görünene dek aşağı.
    private func kalibaIn(_ app: XCUIApplication) -> Bool {
        let kutu = app.staticTexts.matching(NSPredicate(format: "label == %@", kutuAdi)).firstMatch
        let t = tus(app, [trendAdi])
        var n = 0
        while !(kutu.exists && kutu.isHittable) && !(t.exists && t.isHittable) && n < 30 {
            kaydir(app); usleep(600_000); n += 1
        }
        return (kutu.exists && kutu.isHittable) || (t.exists && t.isHittable)
    }

    /// Segment satırı ekranın üst kısmında (grafik + kilit paneli birlikte görünsün).
    private func segmenteGel(_ app: XCUIApplication) {
        let s = tus(app, [seg15])
        let h = app.windows.firstMatch.frame.height
        var n = 0
        // Grafik dolunca segment ile kilit paneli arası uzar: küçük adım (pencere 12:46, %40 adım segmenti atladı).
        while !(s.exists && s.frame.minY > h * 0.08 && s.frame.minY < h * 0.30) && n < 20 {
            kaydir(app, yukari: !s.exists || s.frame.minY > h * 0.30, adim: 0.15)
            usleep(600_000); n += 1
        }
    }

    private func seferHazir(_ app: XCUIApplication, _ on: String) -> Bool {
        if kalibaIn(app) { return true }
        if env["SK_SEFER_VAR"] == "1" { olculemedi(app, "sefer açık ama kalıp bulunamadı", "\(on)-kalip-yok"); return false }
        let yeni = tus(app, ["READ THE MARKET AGAIN", "PİYASAYI YENİDEN OKU", "START A NEW CAMPAIGN", "YENİ SEFER BAŞLAT"])
        if yeni.exists {
            olculemedi(app, "sefer bitmiş — yeni sefer açılmaz (orkestraya sor)", "\(on)-sefer-bitti")
            return false
        }
        basa(app)
        let sefer = tus(app, ["START", "BAŞLAT"])
        guard goster(app, sefer), sefer.isEnabled else { olculemedi(app, "sefer tuşu yok", "\(on)-sefer-yok"); return false }
        iz("TEK sefer açılıyor")
        sefer.tap()
        sleep(8)
        guard kalibaIn(app) else { olculemedi(app, "sefer açıldı, kalıp bulunamadı", "\(on)-kalip-yok"); return false }
        return true
    }

    // MARK: - Kareler

    /// Oynatıcının başı (kare 1 sayaç) → kutu 15M → 1H → 15M → aşağı (okumalar + karne) kare kare.
    private func turKareleri(_ app: XCUIApplication, _ on: String, segment: Bool = true, dip: Int = 6) {
        basa(app)
        kaydet("\(on)-ust")
        segmenteGel(app)
        kaydet("\(on)-kutu-15m")
        if segment {
            let s1 = tus(app, [seg1h])
            if s1.exists && s1.isHittable {
                s1.tap(); sleep(3)
                kaydet("\(on)-kutu-1h")
                tus(app, [seg15]).tap(); sleep(2)
            } else { iz("1H segmenti yok") }
        }
        for i in 0..<dip {
            kaydir(app); sleep(1)
            kaydet(String(format: "\(on)-asagi-%02d", i))
        }
    }

    /// Kilit tuşu: önce görünür olsun; açık değilse kilit DENENMEZ (sebep karesi).
    private func kilitle(_ app: XCUIApplication, _ on: String, _ karar: String) -> Bool {
        segmenteGel(app)
        let t = tus(app, [karar])
        guard goster(app, t) else { olculemedi(app, "\(karar) tuşu yok", "\(on)-tus-yok"); return false }
        kaydet("\(on)-kilit-once")
        guard t.isEnabled else { olculemedi(app, "\(karar) kapalı (sebep satırı karede)", "\(on)-kilit-kapali"); return false }
        iz("KİLİT \(karar)")
        t.tap()
        sleep(4)
        segmenteGel(app)
        kaydet("\(on)-kilit-sonra")
        return true
    }

    // MARK: - Saat (çeyrek kapanışları, cihaz saati = Mac saati)

    private func sonrakiCeyrek(_ t: Date = Date()) -> TimeInterval {
        (floor(t.timeIntervalSince1970 / 900) + 1) * 900
    }

    private func bekleAna(_ hedef: TimeInterval) {
        let kalan = hedef - Date().timeIntervalSince1970
        if kalan > 0 { usleep(useconds_t(kalan * 1_000_000)) }
    }

    /// 409 satırı: KAPANIS · OTURUYOR · başka.
    private func boxSatiri(_ app: XCUIApplication) -> String {
        if metin(app, basla: kapanisMetni).exists { return "KAPANIS" }
        if metin(app, basla: oturuyorMetni).exists { return "OTURUYOR" }
        return "yok"
    }

    // MARK: - Modlar

    func testP09() {
        let mod = env["SK_MOD"] ?? "a"
        let on = "p09-\(tr ? "tr" : "en")-\(mod)"
        let app = XCUIApplication()
        let ekArg = mod == "c" ? ["-sk_p09_onizleme_gecikme", env["SK_GECIKME"] ?? "35"] : []
        if mod == "c" {
            // Önizleme kapanıştan ÖNCE alınmalı: açılış ≈ 60–90 sn sürer; kapanışa < 150 sn varsa bir sonrakini bekle.
            let q = sonrakiCeyrek()
            if q - Date().timeIntervalSince1970 < 150 { iz("kapanışa az kaldı, sonraki çeyrek beklenir"); bekleAna(q + 5) }
        }
        guard p09Ac(app, ekArg: ekArg) else { olculemedi(app, "P09 oynatıcı açılmadı", "\(on)-kok"); return }
        kaydet("\(on)-0-oynatici")
        if mod == "bak" {
            guard kalibaIn(app) else { olculemedi(app, "kalıp yok", "\(on)-kalip-yok"); turKareleri(app, on, segment: false, dip: 10); return }
            turKareleri(app, on, dip: 10)
            return
        }
        guard seferHazir(app, on) else { return }
        switch mod {
        case "b":
            turKareleri(app, "\(on)-1-once")
            guard kilitle(app, "\(on)-2", yatayAdi) else { return }
            sleep(3)
            kaydet("\(on)-3-space-a")
            sleep(5)
            kaydet("\(on)-3-space-b")
            iz("B ikinci kilit: YATAY \(tus(app, [yatayAdi]).isEnabled ? "AÇIK (beklenmez)" : "kapalı") · TREND \(tus(app, [trendAdi]).isEnabled ? "AÇIK (beklenmez)" : "kapalı")")
            turKareleri(app, "\(on)-4-sonra")
        case "c":
            cAkisi(app, on)
        case "cs":
            // C (3)+(4) telafisi (pencere 13:00): OTURUYOR'dan sonraki tazeleme mumu henüz taşımıyordu → kilit KAPANIS
            // aldı, okuma doğmadı. Taze açılışta tek kilit + arka plan.
            guard kilitle(app, "\(on)-4", trendAdi) else { return }
            iz("C3 satır: \(boxSatiri(app))")
            arkaPlan(app, on)
        case "ek":
            let karar = env["SK_KARAR"] == "YATAY" ? yatayAdi : trendAdi
            turKareleri(app, "\(on)-1-once", dip: 2)
            _ = kilitle(app, "\(on)-2", karar)
            sleep(3)
            kaydet("\(on)-3-sonra")
            turKareleri(app, "\(on)-4", segment: false, dip: 8)
        default:
            turKareleri(app, "\(on)-1-once")
            guard kilitle(app, "\(on)-2", trendAdi) else { return }
            sleep(3)
            turKareleri(app, "\(on)-3-sonra")
        }
    }

    private func cAkisi(_ app: XCUIApplication, _ on: String) {
        segmenteGel(app)
        kaydet("\(on)-1-acilis")
        // (1) KAPANIS: önizleme kapanıştan önce alındı; tazeleme `SK_GECIKME` sn ertelendi → kapanış + 5 sn'de kilit.
        let t = tus(app, [trendAdi])
        guard goster(app, t) else { olculemedi(app, "TREND yok", "\(on)-tus-yok"); return }
        var q = sonrakiCeyrek()
        kaydet("\(on)-1-kapanis-once")
        bekleAna(q + 5)
        guard t.isEnabled else { olculemedi(app, "TREND kapalı (kapanış öncesi)", "\(on)-1-kapali"); return }
        iz("C1 KAPANIS denemesi (çeyrek \(Date(timeIntervalSince1970: q)))")
        t.tap()
        sleep(2)
        iz("C1 satır: \(boxSatiri(app))")
        kaydet("\(on)-2-kapanis-satir")
        sleep(6)
        kaydet("\(on)-2-kapanis-tazelendi")
        // (2) OTURUYOR: sonraki kapanışların ilk saniyesi (önizleme yine ertelenmiş; okuma harcanmaz).
        let enCok = Int(env["SK_C_DENEME"] ?? "") ?? 3
        var oturdu = false
        for i in 1...enCok {
            q = sonrakiCeyrek()
            _ = goster(app, t)
            bekleAna(q - 0.35)
            guard t.isEnabled else { olculemedi(app, "TREND kapalı (OTURUYOR \(i))", "\(on)-3-kapali-\(i)"); return }
            t.tap()
            iz("C2 OTURUYOR deneme \(i) dokunuş bitti (çeyrek \(Date(timeIntervalSince1970: q)))")
            sleep(2)
            let s = boxSatiri(app)
            iz("C2 deneme \(i) satır: \(s)")
            kaydet("\(on)-3-oturuyor-\(i)-\(s)")
            if s == "OTURUYOR" { oturdu = true; break }
        }
        if !oturdu { iz("ölçülemedi: OTURUYOR \(enCok) kapanışta tetiklenmedi") }
        // (3) Gerçek kilit: ertelenmiş tazeleme geçsin (kapanış + gecikme + pay).
        bekleAna(q + (Double(env["SK_GECIKME"] ?? "35") ?? 35) + 12)
        sleep(2)
        guard goster(app, t), t.isEnabled else { olculemedi(app, "TREND kapalı (gerçek kilit)", "\(on)-4-kapali"); return }
        kaydet("\(on)-4-kilit-once")
        iz("C3 KİLİT TREND")
        t.tap()
        sleep(4)
        iz("C3 satır: \(boxSatiri(app))")
        segmenteGel(app)
        kaydet("\(on)-4-kilit-sonra")
        arkaPlan(app, on)
    }

    /// (4) Arka plan → dönüş.
    private func arkaPlan(_ app: XCUIApplication, _ on: String) {
        let sn = UInt32(env["SK_ARKA_SN"] ?? "") ?? 120
        XCUIDevice.shared.press(.home)
        iz("C4 arka plan \(sn) sn")
        sleep(sn)
        app.activate()
        iz("C4 öne döndü")
        sleep(4)
        turKareleri(app, "\(on)-5-donus", segment: false, dip: 4)
    }
}
