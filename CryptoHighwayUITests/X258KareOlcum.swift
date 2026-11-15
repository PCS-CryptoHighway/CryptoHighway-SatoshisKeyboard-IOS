//
//  X258KareOlcum.swift
//  CryptoHighwayUITests
//
//  X258 + X251 KARESİ VE ÖLÇÜMÜ (TF 2017 öncesi), oyuncunun yolundan:
//   · Her sayfa: açılış karesi (`ust`), iki kaydırma sonrası (`orta` — içerik saat
//     şeridinin altından geçerken), sayfa sonu (`dip`).
//   · Dipte ÖLÇÜM (tek a11y snapshot'ı): alt kapsülün («Main navigator») üst
//     kenarı ile ekrandaki en alt öğenin alt kenarı; kapsülün ALTINDA kalan
//     etkileşimli öğeler (düğme, metin alanı, anahtar) ve metinler, adlarıyla.
//     Kapsülün kendi düğmeleri sayılmaz. Öğe bulunamazsa «ölçülemedi» yazılır.
//  Sahne GERÇEK: yerel API neyse o. Sahte veri YOK.
//
//  Kare `TEST_RUNNER_SK_KARE_DIZIN` (runner ortamında `SK_KARE_DIZIN`) dizinine
//  `<dil>-<sayfa>-<an>.png`; ölçümler `=== X258 …` satırlarında günlükte.
//

import XCTest

final class X258KareOlcum: XCTestCase {

    /// Bir sayfa: dünya (kapsül sırası 0…4), isteğe bağlı ray çipi (EN, TR),
    /// isteğe bağlı sonraki dokunuş (düğme/metin etiketleri; `CONTAINS[c]`).
    private struct Sayfa {
        let ad: String
        let dunya: Int
        var cip: [String]? = nil
        var sonra: [String]? = nil
        /// Pil değiştir (Train › DŌJŌ) — sayfadan sonra LESSONS'a geri.
        var mod = false
    }

    private static let hepsi: [Sayfa] = parcaA + parcaB + parcaX265 + parcaX276

    /// X276: Signal'den açılan sayfa — kupa düğmesi → Signal sıralaması (sheet).
    private static let parcaX276: [Sayfa] = [
        .init(ad: "signal-kupa", dunya: 3, sonra: ["trophy", "kupa"]),
    ]

    /// X265: yapışkan LFA kartlı itilen sayfalar (Dōjō pili üstünden).
    private static let parcaX265: [Sayfa] = [
        .init(ad: "dojo-equipment", dunya: 1, cip: ["LFA EQUIPMENT", "LFA TEÇHİZATI"], mod: true),
        .init(ad: "dojo-laser", dunya: 1, cip: ["LFA LASER"], mod: true),
    ]

    private static let parcaA: [Sayfa] = [
        .init(ad: "fun-terminal", dunya: 0),
        .init(ad: "fun-arcade", dunya: 0, cip: ["ARCADE"]),
        .init(ad: "fun-manipulation", dunya: 0, cip: ["MANIPULATION", "MANİPÜLASYON"]),
        .init(ad: "fun-events", dunya: 0, cip: ["EVENTS", "ETKİNLİKLER"]),
        .init(ad: "train-ana", dunya: 1),
        .init(ad: "train-lessons", dunya: 1, cip: ["LESSONS", "DERSLER"]),
        .init(ad: "train-ders-ici", dunya: 1, cip: ["LESSONS", "DERSLER"], sonra: ["CONTINUE", "DEVAM", "START", "BAŞLA"]),
        .init(ad: "train-paths", dunya: 1, cip: ["PATHS", "PATİKALAR"]),
        .init(ad: "train-masterclass", dunya: 1, cip: ["MASTERCLASS", "USTALIK DERSİ"]),
        .init(ad: "train-truemind", dunya: 1, cip: ["TRUE MIND"]),
        .init(ad: "train-tutorials", dunya: 1, cip: ["TUTORIALS", "REHBERLER"]),
        .init(ad: "train-progress", dunya: 1, cip: ["PROGRESS", "İLERLEME"]),
        .init(ad: "train-dojo-lfa", dunya: 1, mod: true),
        .init(ad: "keyboard-ana", dunya: 2),
        .init(ad: "keyboard-laser", dunya: 2, cip: ["LASER"]),
        .init(ad: "keyboard-reforge", dunya: 2, cip: ["QUANTUM REFORGE"]),
        .init(ad: "keyboard-packs", dunya: 2, cip: ["PACKS", "PAKETLER"]),
        .init(ad: "keyboard-inventory", dunya: 2, cip: ["INVENTORY", "ENVANTER"]),
    ]

    private static let parcaB: [Sayfa] = [
        .init(ad: "signal-ana", dunya: 3),
        .init(ad: "signal-board", dunya: 3, cip: ["SIGNAL BOARD", "SİNYAL PANOSU"]),
        .init(ad: "signal-alerts", dunya: 3, cip: ["ALERTS", "UYARILAR"]),
        .init(ad: "pro-ana", dunya: 4),
        .init(ad: "pro-activity", dunya: 4, cip: ["ACTIVITY"]),
        .init(ad: "pro-itemterminal", dunya: 4, cip: ["ITEM TERMINAL"]),
        .init(ad: "pro-leaderboards", dunya: 4, cip: ["LEADERBOARDS", "LİDERLİK TABLOLARI"]),
        .init(ad: "pro-wallet", dunya: 4, cip: ["WALLET", "CÜZDAN"]),
        .init(ad: "pro-streak", dunya: 4, cip: ["STREAK"]),
        .init(ad: "pro-achievements", dunya: 4, cip: ["ACHIEVEMENTS", "BAŞARILAR"]),
        .init(ad: "pro-notifications", dunya: 4, cip: ["NOTIFICATIONS", "BİLDİRİMLER"]),
        .init(ad: "pro-settings", dunya: 4, cip: ["SETTINGS", "AYARLAR"]),
        .init(ad: "pro-lisanslar", dunya: 4, cip: ["SETTINGS", "AYARLAR"],
              sonra: ["Open Source Licenses", "Açık Kaynak Lisansları", "Açık kaynak lisansları"]),
    ]

    /// TR turu: kusurların görüldüğü sayfalar.
    private static let parcaTR: [Sayfa] = [
        .init(ad: "fun-terminal", dunya: 0),
        .init(ad: "train-lessons", dunya: 1, cip: ["LESSONS", "DERSLER"]),
        .init(ad: "train-ders-ici", dunya: 1, cip: ["LESSONS", "DERSLER"], sonra: ["CONTINUE", "DEVAM", "START", "BAŞLA"]),
        .init(ad: "signal-ana", dunya: 3),
        .init(ad: "pro-activity", dunya: 4, cip: ["ACTIVITY"]),
        .init(ad: "pro-settings", dunya: 4, cip: ["SETTINGS", "AYARLAR"]),
    ]

    private var dil = "en"

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        if let dizin = ProcessInfo.processInfo.environment["SK_KARE_DIZIN"] {
            try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(dil)-\(ad).png"))
        }
    }

    private func yaz(_ s: String) { print("=== X258 \(dil) \(s) ===") }

    private func baslat() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-seedProbeDefaults", "-noPushPrompt", "-noAutoDailyReturn",
                               "-noAchievementPop", "-app_language", dil]
        app.launch()
        return app
    }

    private func surukle(_ app: XCUIApplication, _ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat) {
        let a = app.coordinate(withNormalizedOffset: CGVector(dx: x0, dy: y0))
        let b = app.coordinate(withNormalizedOffset: CGVector(dx: x1, dy: y1))
        a.press(forDuration: 0.05, thenDragTo: b, withVelocity: .fast, thenHoldForDuration: 0)
    }

    // MARK: Snapshot

    private func duzle(_ s: XCUIElementSnapshot, _ out: inout [XCUIElementSnapshot]) {
        out.append(s)
        for c in s.children { duzle(c, &out) }
    }

    private func agac(_ app: XCUIApplication) -> [XCUIElementSnapshot] {
        guard let s = try? app.snapshot() else { return [] }
        var out: [XCUIElementSnapshot] = []
        duzle(s, &out)
        return out
    }

    private static let navEtiket: Set<String> = ["Main navigator", "Ana navigatör"]

    private func navCercevesi(_ hepsi: [XCUIElementSnapshot]) -> (CGRect, [CGRect])? {
        guard let nav = hepsi.first(where: { Self.navEtiket.contains($0.label) }) else { return nil }
        var alt: [XCUIElementSnapshot] = []
        duzle(nav, &alt)
        let dugmeler = alt.filter { $0.elementType == .button }.map(\.frame)
        return (nav.frame, dugmeler)
    }

    private func sekmeyeDokun(_ app: XCUIApplication, _ i: Int) -> Bool {
        guard let (nav, dugmeler) = navCercevesi(agac(app)) else {
            yaz("sekme-\(i): ölçülemedi (navigatör yok)")
            return false
        }
        let x: CGFloat
        if dugmeler.count == 5 {
            x = dugmeler.sorted { $0.minX < $1.minX }[i].midX
        } else {
            x = nav.minX + nav.width * CGFloat(2 * i + 1) / 10
        }
        app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: x, dy: nav.midY)).tap()
        return true
    }

    private func ekranda(_ app: XCUIApplication, _ e: XCUIElement) -> Bool {
        guard e.exists else { return false }
        let f = e.frame
        return f.width > 0 && f.minX >= 0 && f.maxX <= app.frame.width && f.minY >= 0
    }

    private func cipeDokun(_ app: XCUIApplication, _ etiketler: [String]) -> Bool {
        let e = app.buttons.matching(NSPredicate(format: "label IN %@", etiketler)).firstMatch
        var i = 0
        while !ekranda(app, e) && i < 8 { surukle(app, 0.85, 0.136, 0.45, 0.136); i += 1 }
        i = 0
        while !ekranda(app, e) && i < 10 { surukle(app, 0.15, 0.136, 0.75, 0.136); i += 1 }
        guard ekranda(app, e) else { return false }
        e.tap()
        return true
    }

    private func sonrakineDokun(_ app: XCUIApplication, _ etiketler: [String]) -> Bool {
        let p = NSPredicate(format: etiketler.map { _ in "label CONTAINS[c] %@" }.joined(separator: " OR "),
                            argumentArray: etiketler)
        for _ in 0..<6 {
            let e = app.descendants(matching: .any).matching(p).allElementsBoundByIndex
                .first { ekranda(app, $0) && $0.frame.maxY < app.frame.height * 0.85 }
            if let e { e.tap(); return true }
            surukle(app, 0.5, 0.75, 0.5, 0.45)
            Thread.sleep(forTimeInterval: 0.8)
        }
        return false
    }

    // MARK: Ölçüm

    private static let etkilesimli: Set<XCUIElement.ElementType> = [.button, .textField, .textView, .secureTextField, .switch, .slider, .link]
    private static let metin: Set<XCUIElement.ElementType> = [.staticText]

    private func dipOlcumu(_ app: XCUIApplication, _ ad: String) {
        let hepsi = agac(app)
        guard let (nav, navDugme) = navCercevesi(hepsi) else {
            yaz("\(ad) dip: ölçülemedi (navigatör yok)")
            return
        }
        let H = app.frame.height
        let navIci: (CGRect) -> Bool = { f in
            navDugme.contains { $0.insetBy(dx: -2, dy: -2).contains(f) } || nav.insetBy(dx: -2, dy: -2).contains(f) && f.height < 2
        }
        let gorunen = hepsi.filter {
            let f = $0.frame
            return f.height > 0.5 && f.width > 0.5 && f.minY < H && f.maxY > 0 && !navIci(f)
                && !Self.navEtiket.contains($0.label)
                && (Self.etkilesimli.contains($0.elementType) || Self.metin.contains($0.elementType))
        }
        let enAlt = gorunen.map(\.frame.maxY).max() ?? 0
        let alttaE = gorunen.filter { Self.etkilesimli.contains($0.elementType) && $0.frame.maxY > nav.minY + 0.5 }
        let alttaM = gorunen.filter { Self.metin.contains($0.elementType) && $0.frame.maxY > nav.minY + 0.5 }
        let ad3: ([XCUIElementSnapshot]) -> String = { l in
            l.prefix(6).map { "«\($0.label.prefix(28))» y\(Int($0.frame.minY))-\(Int($0.frame.maxY))" }.joined(separator: ", ")
        }
        yaz("\(ad) dip: navUst \(Int(nav.minY)) · enAltOge \(Int(enAlt)) · pay \(Int(nav.minY - enAlt)) · kapsül altında etkileşimli \(alttaE.count) [\(ad3(alttaE))] · metin \(alttaM.count) [\(ad3(alttaM))]")
    }

    /// X265 · kaydırılmış hâlde yapışkan LFA kartı: kart başlığının («LFA …») üst kenarı ve kartın ÜSTÜNDE
    /// görünen içerik öğesi sayısı. Kart saat şeridinin altına yapışınca `kartUst` ≈ saat bandı ve üstünde 0
    /// öğe; çubuk inset kalınca kart çubuğun eski yerine yapışır, içerik kartın üstünden akar (öğe > 0).
    private func kartOlcumu(_ app: XCUIApplication, _ ad: String) {
        let hepsi = agac(app)
        let H = app.frame.height
        let gorunur: (XCUIElementSnapshot) -> Bool = { e in
            e.frame.height > 0.5 && e.frame.width > 0.5 && e.frame.minY >= 0 && e.frame.maxY <= H
        }
        let kartlar = hepsi.filter { $0.elementType == .staticText && $0.label.hasPrefix("LFA ") && gorunur($0) }
        guard let kart = kartlar.min(by: { $0.frame.minY < $1.frame.minY }) else {
            yaz("\(ad) kart: yok")
            return
        }
        let ust = hepsi.filter {
            gorunur($0) && $0.frame.maxY < kart.frame.minY - 4 && $0.frame.minY > 0
                && (Self.etkilesimli.contains($0.elementType) || Self.metin.contains($0.elementType))
        }
        let ad3 = ust.prefix(4).map { "«\($0.label.prefix(24))» y\(Int($0.frame.minY))" }.joined(separator: ", ")
        yaz("\(ad) kart: «\(kart.label.prefix(24))» kartUst \(Int(kart.frame.minY)) · kart üstünde öğe \(ust.count) [\(ad3)]")
    }

    // MARK: Tur

    private func sayfa(_ app: XCUIApplication, _ s: Sayfa) {
        // Önceki sayfadan tepeye dön (üst çubuk + ray geri gelsin), sonra dünya.
        for _ in 0..<5 { surukle(app, 0.5, 0.3, 0.5, 0.85) }
        guard sekmeyeDokun(app, s.dunya) else { return }
        Thread.sleep(forTimeInterval: 1.5)
        if s.mod {
            let m = app.buttons.matching(NSPredicate(format: "label IN %@", ["DŌJŌ", "DOJO"])).firstMatch
            guard m.waitForExistence(timeout: 3) else { yaz("\(s.ad): ölçülemedi (DŌJŌ pili yok)"); return }
            m.tap()
            Thread.sleep(forTimeInterval: 2)
        }
        if let cip = s.cip {
            guard cipeDokun(app, cip) else { yaz("\(s.ad): ölçülemedi (çip yok: \(cip))"); return }
            Thread.sleep(forTimeInterval: 2.5)
        }
        if let sonra = s.sonra {
            guard sonrakineDokun(app, sonra) else { yaz("\(s.ad): ölçülemedi (öğe yok: \(sonra))"); return }
            Thread.sleep(forTimeInterval: 2.5)
        }
        kaydet("\(s.ad)-ust")
        for _ in 0..<2 { surukle(app, 0.5, 0.7, 0.5, 0.45) }
        Thread.sleep(forTimeInterval: 1.2)
        kaydet("\(s.ad)-orta")
        kartOlcumu(app, s.ad)
        for _ in 0..<9 { surukle(app, 0.5, 0.8, 0.5, 0.2) }
        Thread.sleep(forTimeInterval: 2.5)
        kaydet("\(s.ad)-dip")
        dipOlcumu(app, s.ad)
        if s.mod {
            // Pili geri çevir (Train › LESSONS): sonraki koşu aynı yerden başlasın.
            for _ in 0..<5 { surukle(app, 0.5, 0.3, 0.5, 0.85) }
            let m = app.buttons.matching(NSPredicate(format: "label IN %@", ["LESSONS", "DERSLER"])).firstMatch
            if m.waitForExistence(timeout: 3) { m.tap(); Thread.sleep(forTimeInterval: 1.5) }
        }
    }

    private func kos(_ dil: String, _ sayfalar: [Sayfa]) {
        self.dil = dil
        let app = baslat()
        Thread.sleep(forTimeInterval: 12)
        for s in sayfalar { sayfa(app, s) }
        app.terminate()
    }

    func testX258A_EN() { kos("en", Self.parcaA) }
    func testX258B_EN() { kos("en", Self.parcaB) }
    func testX258_TR() { kos("tr", Self.parcaTR) }

    /// Seçmeli koşu (her koşu kısa kalsın — hesap kilidi 10 dk): runner ortamında
    /// `SK_X258_DIL` (en|tr) ve `SK_X258_SAYFALAR` (virgüllü sayfa adları).
    func testX258Secmeli() throws {
        let env = ProcessInfo.processInfo.environment
        let adlar = (env["SK_X258_SAYFALAR"] ?? "").split(separator: ",").map(String.init)
        let secili = adlar.compactMap { ad in Self.hepsi.first { $0.ad == ad } }
        guard !secili.isEmpty else { throw XCTSkip("SK_X258_SAYFALAR boş") }
        kos(env["SK_X258_DIL"] ?? "en", secili)
    }
}
