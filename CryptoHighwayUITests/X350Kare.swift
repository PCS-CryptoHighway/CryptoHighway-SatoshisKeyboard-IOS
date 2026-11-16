//
//  X350Kare.swift
//  CryptoHighwayUITests
//
//  X350 · X351 · X353 (TF 2017 yükleme şartı · Ajan Y) — Piyasa / Pro 24 sa yüzdesi kanıt koşuları. Yalnız yerel dev API,
//  SANAL $, pozisyon açılmaz. Ekran kaydı testin DIŞINDA alınır (`xcrun simctl io … recordVideo`); test eylemi ve a11y
//  okumasını yazar. Perf YOK (a11y sorgusu ölçüm değil, yalnız okuma). `SK_DIL` en|tr · `SK_KARE_DIZIN` · `SK_ETIKET`.
//
//  · testTekSayi          — soğuk açılış: başlık ↔ arama satırı aynı sayı. İki tur: (A) açılıştan hemen sonra,
//                           (B) `SK_BEKLE` sn (varsayılan 78) sonra — Server'ın 60 sn'lik açılış önbelleği dolmuşken okuma
//                           `open24h`sız dönebilir (X350'nin kökü); satır yine başlıkla aynı sayıyı basmalı.
//  · testPiyasaCoin       — Fun › Piyasa: favori şeridinden BTC ↔ ETH × 5; her geçişte başlık 2,5 sn okunur.
//  · testProCoin          — Pro: coin kartı → seçme sayfası, BTC ↔ ETH × 5; kart + büyük başlık okunur.
//  · testIstatistikKarti  — CoinDetail (Classic `coinbtc` rotası) › Terminal: istatistik kartı karesi + yazıları.
//

import XCTest

final class X350Kare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var tr: Bool { env["SK_DIL"] != "en" }
    private var dil: String { tr ? "tr" : "en" }
    private var etiket: String { env["SK_ETIKET"] ?? "sonra" }
    private var t0 = Date()

    private func iz(_ s: String) { print(String(format: "=== X350 %@ %@ t+%.1f %@ ===", etiket, dil, Date().timeIntervalSince(t0), s)) }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        let ek = XCTAttachment(screenshot: ss)
        ek.name = "\(etiket)-\(dil)-\(ad)"
        ek.lifetime = .keepAlways
        add(ek)
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(etiket)-\(dil)-\(ad).png"))
    }

    private func baslat(_ ek: [String], kabuk: String = "sk") -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", kabuk, "-app_language", dil] + ek
        t0 = Date()
        app.launch()
        return app
    }

    /// Ekrandaki yazılar + düğmeler TEK anlık görüntüden (sorgu sırasında kaybolan öğe testi düşürmesin).
    private func ogeler(_ app: XCUIApplication, dugme: Bool = false) -> [(String, CGRect)] {
        guard let kok = try? app.snapshot() else { return [] }
        var sonuc: [(String, CGRect)] = []
        func gez(_ s: XCUIElementSnapshot) {
            if (s.elementType == .staticText || (dugme && s.elementType == .button)), !s.label.isEmpty { sonuc.append((s.label, s.frame)) }
            s.children.forEach(gez)
        }
        gez(kok)
        return sonuc
    }

    /// «+%0,65» / «+0.65%» / «-%1,2» → sayı; «—» ya da sayı değilse nil.
    private func sayi(_ s: String) -> Double? {
        var t = s.replacingOccurrences(of: "%", with: "").replacingOccurrences(of: "+", with: "").replacingOccurrences(of: "−", with: "-")
        t = tr ? t.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".") : t.replacingOccurrences(of: ",", with: "")
        return Double(t.trimmingCharacters(in: .whitespaces))
    }

    /// Piyasa başlığı: coin simgesiyle (alt denetimlerin üstündeki BTC / ETH / SOL) aynı satırdaki «—» ya da «%»li yazı.
    private func piyasaBasligi(_ app: XCUIApplication) -> (coin: String, yuzde: String)? {
        let y = ogeler(app)
        guard let coin = y.filter({ ["BTC", "ETH", "SOL"].contains($0.0) && $0.1.midY > 450 }).max(by: { $0.1.midY < $1.1.midY }) else { return nil }
        let yuzde = y.filter { ($0.0.contains("%") || $0.0 == "—") && abs($0.1.midY - coin.1.midY) < 14 && $0.1.minX > coin.1.minX }
            .min(by: { $0.1.minX < $1.1.minX })
        return (coin.0, yuzde?.0 ?? "YOK")
    }

    /// Arama satırı: «COIN/USDT» yazısının satırındaki yüzde (fiyatın ALTINDA: satır ortasından 0…22 pt aşağıda).
    private func satirYuzdesi(_ app: XCUIApplication, _ coin: String) -> String? {
        let hepsi = ogeler(app)
        guard let s = hepsi.first(where: { $0.0.hasPrefix("\(coin)/USDT") }) else { return nil }
        return hepsi.filter { ($0.0.contains("%") || $0.0 == "—") && $0.1.midY - s.1.midY > -2 && $0.1.midY - s.1.midY < 22 && $0.1.minX > s.1.maxX }
            .first?.0
    }

    private func buyutec(_ app: XCUIApplication) -> XCUIElement { app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'magnif'")).firstMatch }
    private func sekme(_ app: XCUIApplication, _ i: Int) -> XCUIElement {
        let ad = i == 0 ? (tr ? "Favoriler" : "Favorites") : (tr ? "Tümü" : "All")
        return app.buttons.matching(NSPredicate(format: "label == %@", ad)).firstMatch
    }
    private func satir(_ app: XCUIApplication, _ coin: String) -> XCUIElement {
        app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "\(coin)/USDT")).firstMatch
    }
    private func dokun(_ app: XCUIApplication, _ p: CGPoint) {
        app.windows.firstMatch.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: p.x, dy: p.y)).tap()
    }

    /// Başlık bir sayı (ya da «—») gösterene dek bekler; her DEĞİŞİMİ yazar.
    private func basligiBekle(_ app: XCUIApplication, sn: Double, ad: String) {
        var onceki = ""
        let bitis = Date().addingTimeInterval(sn)
        while Date() < bitis {
            let b = piyasaBasligi(app).map { "\($0.coin) «\($0.yuzde)»" } ?? "başlık yok"
            if b != onceki { iz("\(ad) başlık \(b)"); onceki = b }
            usleep(200_000)
        }
    }

    /// Bir tur: sayfayı aç → «Tümü» → satırı `okumaSn` oku → sayfayı kapat → başlığı oku. Satırın SON okuması ile başlığın İLK
    /// okuması (aynı coin) karşılaştırılır; ikisi de sayıysa fark yüzde puanı olarak yazılır.
    private func tekSayiTuru(_ app: XCUIApplication, _ ad: String) {
        guard let onceB = piyasaBasligi(app) else { iz("\(ad): başlık okunamadı (ölçülemedi)"); kaydet("\(ad)-hata-baslik"); return }
        iz("\(ad) sayfa öncesi başlık \(onceB.coin) «\(onceB.yuzde)»")
        let b = buyutec(app)
        guard b.waitForExistence(timeout: 8) else { iz("\(ad): büyüteç yok (ölçülemedi)"); return }
        b.tap()
        guard sekme(app, 1).waitForExistence(timeout: 5) else { iz("\(ad): Tümü sekmesi yok (ölçülemedi)"); return }
        sekme(app, 1).tap()
        var sonSatir = "YOK"; var sonSatirAn = Date()
        let bitis = Date().addingTimeInterval(4.0)
        var ilk = true
        while Date() < bitis {
            if let s = satirYuzdesi(app, onceB.coin) {
                if s != sonSatir || ilk { iz("\(ad) satır \(onceB.coin) «\(s)»"); ilk = false }
                sonSatir = s; sonSatirAn = Date()
            }
            usleep(250_000)
        }
        kaydet("\(ad)-1-satir")
        app.swipeDown(velocity: .fast)
        var baslik = "YOK"; var baslikAn = Date()
        for _ in 0..<12 {
            usleep(200_000)
            if let h = piyasaBasligi(app), h.yuzde != "YOK" { baslik = h.yuzde; baslikAn = Date(); break }
        }
        kaydet("\(ad)-2-baslik")
        let dt = baslikAn.timeIntervalSince(sonSatirAn)
        if let a = sayi(sonSatir), let c = sayi(baslik) {
            iz(String(format: "%@ TEK SAYI %@ · satır «%@» · başlık «%@» · fark %.2f puan · arası %.1f sn", ad, abs(a - c) <= 0.03 ? "✓" : "✗", sonSatir, baslik, abs(a - c), dt))
        } else {
            iz(String(format: "%@ TEK SAYI %@ · satır «%@» · başlık «%@» · arası %.1f sn", ad, sonSatir == baslik ? "✓ (ikisi aynı metin)" : "✗", sonSatir, baslik, dt))
        }
    }

    func testTekSayi() {
        let app = baslat(["-uiProbe", "market"])
        basligiBekle(app, sn: 14, ad: "A")
        kaydet("A-0-acilis")
        tekSayiTuru(app, "A")
        let bekle = Double(env["SK_BEKLE"] ?? "78") ?? 78
        while Date().timeIntervalSince(t0) < bekle {
            if let h = piyasaBasligi(app) { iz("ara başlık \(h.coin) «\(h.yuzde)»") }
            sleep(5)
        }
        tekSayiTuru(app, "B")
        app.terminate()
    }

    /// Geçişten sonra `sn` boyunca başlığı okur; okunan her yüzde sayısını döndürür (|yüzde| büyükse çağıran «SAÇMA» yazar).
    private func gecisiOku(_ app: XCUIApplication, _ ad: String, sn: Double, oku: () -> String) -> [Double] {
        var sayilar: [Double] = []
        var onceki = ""
        let bitis = Date().addingTimeInterval(sn)
        while Date() < bitis {
            let b = oku()
            if b != onceki { iz("\(ad) \(b)"); onceki = b }
            for parca in b.components(separatedBy: "«").dropFirst() {
                if let v = sayi(String(parca.prefix { $0 != "»" })) { sayilar.append(v) }
            }
            usleep(120_000)
        }
        return sayilar
    }

    func testPiyasaCoin() {
        let app = baslat(["-uiProbe", "market"])
        basligiBekle(app, sn: 12, ad: "ön")
        // Favori şeridi boşsa coin değiştirilemez: BTC + ETH yıldızlanır, iş bitince AYNEN geri alınır.
        guard buyutec(app).waitForExistence(timeout: 8) else { iz("büyüteç yok (ölçülemedi)"); return }
        buyutec(app).tap()
        guard sekme(app, 0).waitForExistence(timeout: 5) else { iz("sekme yok (ölçülemedi)"); return }
        sekme(app, 0).tap(); sleep(2)
        let ilkFavoriler = ["BTC", "ETH", "SOL"].filter { satir(app, $0).exists }
        iz("başlangıç favorileri \(ilkFavoriler)")
        var yildizlanan: [String] = []
        sekme(app, 1).tap(); sleep(2)
        for c in ["BTC", "ETH"] where !ilkFavoriler.contains(c) {
            let s = satir(app, c)
            guard s.exists else { iz("\(c) satırı yok"); continue }
            dokun(app, CGPoint(x: s.frame.minX - 20, y: s.frame.midY)); sleep(1)
            yildizlanan.append(c)
        }
        iz("yıldızlanan \(yildizlanan)")
        app.swipeDown(velocity: .fast); sleep(2)
        kaydet("piyasa-0-serit")
        var hepsi: [Double] = []
        for tur in 1...5 {
            for hedef in ["ETH", "BTC"] {
                let cip = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", hedef)).allElementsBoundByIndex
                    .first { $0.exists && $0.frame.midY < 450 && $0.frame.midY > 200 }
                guard let cip else { iz("tur \(tur) çip \(hedef): yok (ölçülemedi)"); kaydet("piyasa-hata-cip-\(tur)-\(hedef)"); continue }
                cip.tap()
                let v = gecisiOku(app, "tur \(tur) → \(hedef):", sn: 2.5) { self.piyasaBasligi(app).map { "\($0.coin) «\($0.yuzde)»" } ?? "başlık yok" }
                hepsi += v
                if tur == 1 { kaydet("piyasa-\(tur)-\(hedef)") }
            }
        }
        let enBuyuk = hepsi.map { abs($0) }.max() ?? 0
        iz(String(format: "PİYASA COIN DEĞİŞİMİ × 5: %d okuma · en büyük |yüzde| %.2f · %@", hepsi.count, enBuyuk, enBuyuk < 20 ? "SAÇMA YÜZDE YOK ✓" : "SAÇMA YÜZDE ✗"))
        // Geri al.
        if !yildizlanan.isEmpty, buyutec(app).waitForExistence(timeout: 5) {
            buyutec(app).tap()
            if sekme(app, 1).waitForExistence(timeout: 5) {
                sekme(app, 1).tap(); sleep(2)
                for c in yildizlanan {
                    let s = satir(app, c)
                    if s.exists { dokun(app, CGPoint(x: s.frame.minX - 20, y: s.frame.midY)); sleep(1) }
                }
                sekme(app, 0).tap(); sleep(2)
                iz("geri alma sonrası favoriler \(["BTC", "ETH", "SOL"].filter { satir(app, $0).exists }) (başlangıç \(ilkFavoriler))")
            }
        }
        app.terminate()
    }

    /// Pro: üstteki coin kartı + büyük başlık bölgesindeki (y < 330 pt) «%» / «—» taşıyan yazı ve düğmeler.
    private func proBasligi(_ app: XCUIApplication) -> String {
        let o = ogeler(app, dugme: true).filter { $0.1.midY > 120 && $0.1.midY < 330 && ($0.0.contains("%") || $0.0.contains("—")) }
        return o.isEmpty ? "yüzde yok" : o.map { "[\($0.0.replacingOccurrences(of: "\n", with: " ")) y\(Int($0.1.midY))]" }.joined(separator: " ")
    }

    private func proYuzdeleri(_ s: String) -> [Double] {
        // «BTC, $64.404,56, +%0,65» gibi birleşik etiketten yalnız «%» taşıyan parça.
        var v: [Double] = []
        // Yalnız boşluktan bölünür: ondalık virgül («-%0,32») parçalanmasın (ilk koşuda virgülden bölünüyor, özet 0,00 yazıyordu).
        for kutu in s.components(separatedBy: "[").dropFirst() {
            for parca in kutu.components(separatedBy: CharacterSet(charactersIn: " ]")) where parca.contains("%") {
                if let d = sayi(parca.trimmingCharacters(in: CharacterSet(charactersIn: ","))) { v.append(d) }
            }
        }
        return v
    }

    func testProCoin() {
        let app = baslat(["-sk_dunya", "pro"])
        sleep(10)
        iz("ön \(proBasligi(app))")
        kaydet("pro-0-acilis")
        var hepsi: [Double] = []
        for tur in 1...5 {
            for (hedef, ad) in [("ETH", "Ethereum"), ("BTC", "Bitcoin")] {
                // Coin kartı: sembolle başlayan, coin adını taşımayan düğme (seçme sayfasının satırı «ETH Ethereum»).
                let kart = app.buttons.allElementsBoundByIndex.first { d in
                    d.exists && d.frame.midY > 120 && d.frame.midY < 300 && ["BTC", "ETH", "SOL"].contains { s in d.label.hasPrefix(s) }
                }
                guard let kart else { iz("tur \(tur): coin kartı yok (ölçülemedi)"); kaydet("pro-hata-kart-\(tur)"); return }
                kart.tap()
                let sec = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", ad)).firstMatch
                guard sec.waitForExistence(timeout: 5) else { iz("tur \(tur): seçme sayfasında \(ad) yok (ölçülemedi)"); kaydet("pro-hata-sayfa-\(tur)"); return }
                sec.tap()
                var okunan = ""
                let bitis = Date().addingTimeInterval(3.0)
                while Date() < bitis {
                    let b = proBasligi(app)
                    if b != okunan { iz("tur \(tur) → \(hedef): \(b)"); okunan = b; hepsi += proYuzdeleri(b) }
                    usleep(120_000)
                }
                if tur == 1 { kaydet("pro-\(tur)-\(hedef)") }
            }
        }
        let enBuyuk = hepsi.map { abs($0) }.max() ?? 0
        iz(String(format: "PRO COIN DEĞİŞİMİ × 5: %d okuma · en büyük |yüzde| %.2f · %@", hepsi.count, enBuyuk, enBuyuk < 20 ? "SAÇMA YÜZDE YOK ✓" : "SAÇMA YÜZDE ✗"))
        app.terminate()
    }

    func testIstatistikKarti() {
        // CoinDetail yalnız Classic'in probe rotasında (`MainTabView` `coinbtc`); SK kabuğu o rotayı taşımaz (K163Kare emsali).
        let app = baslat(["-uiProbe", "coinbtc"], kabuk: "classic")
        sleep(12)
        let terminal = app.buttons.matching(NSPredicate(format: "label CONTAINS 'Terminal'")).firstMatch
        if terminal.waitForExistence(timeout: 5) { terminal.tap(); sleep(2) }
        let y = ogeler(app).filter { $0.1.midY > 380 }.map { "«\($0.0)»" }
        iz("istatistik kartı yazıları: \(y.joined(separator: " "))")
        kaydet("istatistik-karti")
        app.terminate()
    }
}
