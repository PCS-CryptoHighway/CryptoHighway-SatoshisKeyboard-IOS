//
//  X336KapsulDokunus.swift
//  CryptoHighwayUITests
//
//  X336 · alt kapsülün dokunma alanı (TF 2017 öncesi). Akış doğrulaması (`RAPOR-AKIS.md` N4): kapsül küçükken Fun
//  simgesinin ≈ 22 pt solu (x 61) dokunuş almıyordu, simgenin ortası (x 83) alıyordu.
//  Ölçüm KOORDİNAT dokunuşudur (öğe sorgusu değil): beş hücre × iki hâl (tam · küçük) × nokta (orta · sol · sağ · üst ·
//  alt; Fun'ın solu ve Pro'nun sağı kapsülün iç kenarından 3 pt içeride; Fun'da raporun noktası «x61» de) + dört
//  köşenin DIŞI (kapsül kutusunun köşesinden 4 pt içeride, yarım dairenin dışında: sekme DEĞİŞMEZ beklenir). Sonuç
//  dokunuştan sonra seçili sekmedir (navigatörün tek anlık görüntüsünde `isSelected`). Geometri tam hâlde ölçülür:
//  kapsül = navigatörün kutusu (x = normalizeWidth(22) ⇒ birim), iç pay 4 birim, beş eşit hücre (kodun yerleşimi);
//  küçük hâl ×0,84 merkez çapalı (ağacın küçük hâldeki kutusu da yazılır). Başlangıç sekmesi Signal (hedef Signal iken Train);
//  küçük hâl için sayfa ≈ 300 pt aşağı kaydırılır; hâl her dokunuştan önce navigatörün eniyle doğrulanır. Süre bütçesi `TEST_RUNNER_SK_BUTCE` sn (varsayılan 300):
//  aşılırsa kalan satırlar «ölçülemedi». `TEST_RUNNER_SK_HAL` tam|kucuk (boş = ikisi) · `TEST_RUNNER_SK_ETIKET` (once|sonra) · `TEST_RUNNER_SK_KARE_DIZIN`. Perf YOK.
//

import XCTest

final class X336KapsulDokunus: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var etiket: String { env["SK_ETIKET"] ?? "olcum" }
    private var butce: TimeInterval { TimeInterval(env["SK_BUTCE"] ?? "") ?? 300 }

    private func iz(_ s: String) { print("=== X336 \(etiket) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(etiket)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        iz("kare \(ad)")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(etiket)-\(ad).png"))
    }

    private static let adlar = ["Fun", "Train", "Keyboard", "Signal", "Pro"]
    private static let oran: CGFloat = 0.84

    private struct Geo {
        var kapsul: CGRect      // tam hâlde çizilen kapsül
        var hucre: [CGRect]     // tam hâlde beş hücre (yerleşim kutusu)
        var merkez: CGPoint { CGPoint(x: kapsul.midX, y: kapsul.midY) }
        func olcekle(_ p: CGPoint, kucuk: Bool) -> CGPoint {
            guard kucuk else { return p }
            return CGPoint(x: merkez.x + (p.x - merkez.x) * X336KapsulDokunus.oran,
                           y: merkez.y + (p.y - merkez.y) * X336KapsulDokunus.oran)
        }
    }

    /// Kapsülün seçili tuşu — TEK anlık görüntü (navigatörün alt ağacı; öğe başına sorgu yok, ilk koşuda tuş
    /// başına sorgu deneme başına ≈ 8 sn yiyordu). Yalnız okuma: dokunuş koordinatladır.
    private func secili(_ nav: XCUIElement) -> String {
        guard let s = try? nav.snapshot() else { return "ölçülemedi(görüntü)" }
        var tus: [XCUIElementSnapshot] = []
        func yuru(_ e: XCUIElementSnapshot) {
            if e.elementType == .button, Self.adlar.contains(where: e.label.hasPrefix) { tus.append(e) }
            e.children.forEach(yuru)
        }
        yuru(s)
        guard tus.count == 5 else { return "ölçülemedi(\(tus.count) tuş)" }
        let sirali = tus.sorted { $0.frame.midX < $1.frame.midX }
        return sirali.firstIndex(where: { $0.isSelected }).map { Self.adlar[$0] } ?? "yok"
    }

    private func dokun(_ app: XCUIApplication, _ p: CGPoint) {
        app.windows.firstMatch.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: p.x, dy: p.y)).tap()
    }

    /// Sayfayı ≈ 300 pt aşağı kaydır (parmak yukarı) — kapsül küçülür.
    private func asagiKaydir(_ app: XCUIApplication) {
        let w = app.windows.firstMatch
        let bas = w.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.62))
        let son = bas.withOffset(CGVector(dx: 0, dy: -300))
        bas.press(forDuration: 0.05, thenDragTo: son)
        usleep(900_000)
    }

    private func noktalar(_ g: Geo, _ i: Int) -> [(String, CGPoint)] {
        let c = g.hucre[i], k = g.kapsul
        let y = k.midY
        let sol = i == 0 ? k.minX + 3 : c.minX + 3
        let sag = i == 4 ? k.maxX - 3 : c.maxX - 3
        var l: [(String, CGPoint)] = [
            ("orta", CGPoint(x: c.midX, y: y)),
            ("sol", CGPoint(x: sol, y: y)),
            ("sağ", CGPoint(x: sag, y: y)),
            ("üst", CGPoint(x: c.midX, y: k.minY + 3)),
            ("alt", CGPoint(x: c.midX, y: k.maxY - 3)),
        ]
        if i == 0 { l.append(("x61", CGPoint(x: c.midX - 22 / Self.oran, y: y))) }   // küçükte orta − 22 pt
        return l
    }

    func testDokunus() {
        let bas = Date()
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                               "-app_language", "tr", "-sk_dunya", "signal"]
        app.launch()
        sleep(6)

        let nav = app.descendants(matching: .any).matching(NSPredicate(format: "label IN %@", ["Main navigator", "Ana navigatör"])).firstMatch
        guard nav.exists else {
            iz("geometri ölçülemedi (navigatör yok)"); kaydet("olculemedi"); XCTFail("geometri"); return
        }
        // İlk koşu ölçtü: navigatörün erişilebilirlik kutusu çizilen kapsülün kendisidir (x = normalizeWidth(22)),
        // tuşların kutusu ise DOKUNMA alanıdır (seçili olmayan tuşta yalnız ikon + ad). Hücreler bu yüzden koddan
        // türetilir: iç pay 4 birim, beş eşit dilim (`HStack(spacing: 0)`, `maxWidth: .infinity`).
        let kapsul = nav.frame
        let birim = kapsul.minX / 22
        let pay = 4 * birim
        let en = (kapsul.width - 2 * pay) / 5
        let hucre = (0..<5).map { CGRect(x: kapsul.minX + pay + CGFloat($0) * en, y: kapsul.minY, width: en, height: kapsul.height) }
        let g = Geo(kapsul: kapsul, hucre: hucre)
        iz("ekran \(Int(app.windows.firstMatch.frame.width))×\(Int(app.windows.firstMatch.frame.height)) · kapsül \(kapsul) · birim \(birim) · hücre eni \(en)")
        if let s = try? nav.snapshot() {
            func yuru(_ e: XCUIElementSnapshot) {
                if e.elementType == .button { iz("tuş kutusu «\(e.label)» \(e.frame) seçili \(e.isSelected)") }
                e.children.forEach(yuru)
            }
            yuru(s)
        }
        kaydet("tam-acilis")

        // Ağacın küçük hâldeki kutuları (bilgi): ölçek erişilebilirlik kutusuna yansıyor mu.
        asagiKaydir(app)
        iz("küçük hâl ağaç: navigatör \(nav.frame) (beklenen en \(kapsul.width * Self.oran))")
        kaydet("kucuk-kaydirma")

        var satirlar: [String] = []
        var simdiki = secili(nav)     // Signal beklenir
        var hal: Bool? = true         // küçük hâlde mi (bilinen)
        let haller: [Bool] = env["SK_HAL"] == "tam" ? [false] : env["SK_HAL"] == "kucuk" ? [true] : [false, true]
        for kucuk in haller {
            // Beş hücrenin noktaları, sonra dört köşenin DIŞI (DENETIM-TUR6 A-3): kapsülün yarım dairesinin dışında,
            // eski dikdörtgen şeklin içinde; beklenen: sekme DEĞİŞMEZ (başlangıç Signal kalır).
            var denemeler: [(hedef: String, ad: String, p0: CGPoint)] = []
            for i in 0..<5 { for (ad, p0) in noktalar(g, i) { denemeler.append((Self.adlar[i], ad, p0)) } }
            let k = g.kapsul
            for (ad, p0) in [("köşe-dışı sol-üst", CGPoint(x: k.minX + 4, y: k.minY + 4)),
                             ("köşe-dışı sol-alt", CGPoint(x: k.minX + 4, y: k.maxY - 4)),
                             ("köşe-dışı sağ-üst", CGPoint(x: k.maxX - 4, y: k.minY + 4)),
                             ("köşe-dışı sağ-alt", CGPoint(x: k.maxX - 4, y: k.maxY - 4))] {
                denemeler.append(("Signal", ad, p0))
            }
            do {
                for (hedef, ad, p0) in denemeler {
                let baslangic = hedef == "Signal" && !ad.hasPrefix("köşe") ? 1 : 3
                    let satir = "\(kucuk ? "küçük" : "tam") · \(hedef) · \(ad)"
                    if Date().timeIntervalSince(bas) > butce { satirlar.append("\(satir) → ölçülemedi (bütçe)"); continue }
                    // Başlangıç durumunu kur: başlangıç sekmesi + hâl.
                    if simdiki != Self.adlar[baslangic] {
                        dokun(app, g.olcekle(CGPoint(x: g.hucre[baslangic].midX, y: g.kapsul.midY), kucuk: hal ?? false))
                        usleep(800_000)
                        simdiki = secili(nav); hal = false
                        if simdiki != Self.adlar[baslangic] {
                            satirlar.append("\(satir) → ölçülemedi (başlangıç \(Self.adlar[baslangic]) kurulamadı: \(simdiki))"); continue
                        }
                    }
                    // Küçük hâl her denemeden önce yeniden kurulur (yutulan dokunuş da, kendi tuşu da kapsülü
                    // değiştirebilir; zaten küçükken kaydırma onu küçük bırakır).
                    if kucuk { asagiKaydir(app); hal = true }
                    if !kucuk && hal != false {
                        // Tam hâl: sekmeyi değiştirip geri gelmek kapsülü tam boya döndürür (`sifirla`).
                        let ara = baslangic == 3 ? 1 : 3
                        dokun(app, g.olcekle(CGPoint(x: g.hucre[ara].midX, y: g.kapsul.midY), kucuk: hal ?? true)); usleep(700_000)
                        dokun(app, CGPoint(x: g.hucre[baslangic].midX, y: g.kapsul.midY)); usleep(800_000)
                        simdiki = secili(nav); hal = false
                    }
                    // Hâl dokunuştan HEMEN önce ölçülür (navigatör kutusunun eni): kurulamadıysa satır «ölçülemedi».
                    var en = nav.frame.width
                    if kucuk && abs(en - g.kapsul.width * Self.oran) > 3 { asagiKaydir(app); en = nav.frame.width }
                    let beklenen = kucuk ? g.kapsul.width * Self.oran : g.kapsul.width
                    guard abs(en - beklenen) <= 3 else {
                        satirlar.append("\(satir) → ölçülemedi (hâl kurulamadı: en \(Int(en)), beklenen \(Int(beklenen)))")
                        iz(satirlar.last!); continue
                    }
                    let p = g.olcekle(p0, kucuk: kucuk)
                    dokun(app, p)
                    usleep(700_000)
                    let sonuc = secili(nav)
                    let hukum = sonuc == hedef ? "✓" : "✗"
                    satirlar.append("\(satir) (x \(Int(p.x.rounded())), y \(Int(p.y.rounded()))) → \(sonuc) \(hukum)")
                    iz(satirlar.last!)
                    if sonuc != simdiki { hal = false }   // sekme değişti ⇒ kapsül tam boya döndü
                    simdiki = sonuc
                }
            }
        }
        kaydet("son")
        iz("TABLO BAŞI · \(Int(Date().timeIntervalSince(bas))) sn")
        for s in satirlar { iz("T " + s) }
        iz("TABLO SONU · ✓ \(satirlar.filter { $0.hasSuffix("✓") }.count) / \(satirlar.count)")
        app.terminate()
    }
}
