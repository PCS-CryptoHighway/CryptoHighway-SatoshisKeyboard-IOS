//
//  X348Perde.swift
//  CryptoHighwayUITests
//
//  X348 (TF 2017 öncesi · Ajan D) — bekleme perdesinin kalanı + çift itme + Clash lobisi + Classic. Yalnız yerel dev
//  API, oyuncunun yolundan. Perde SÜRESİ bu testten okunmaz: koşu sırasında `simctl io recordVideo` kaydı alınır,
//  kareler `TF-2017-kanit/x348-kare/betik/` ile sayılır; test yalnız adımları yürütür ve her adıma duvar saatiyle
//  «=== X348 …» satırı basar (kayıttaki perde kümeleri bu satırlarla eşlenir). Perf YOK.
//    · testA_AyniSatir        — SK: TABLOLAR üstteyken çekmece › TABLOLAR (yığın boşalır + aynı hedef aynı turda itilir).
//    · testB_Cift             — SK: çekmece › GİZLİLİK'e ÇİFT dokunuş → geri kaydırmalarla kopya sayımı.
//    · testB2_CiftUstBar      — SK: üst çubuğun 🔥 çipine ve zile ÇİFT dokunuş (çubuk itilen ekranda da durur).
//    · testB3_CiftDers        — SK: Train › DERSLER listesi › ders kartının «DEVAM» tuşuna ÇİFT dokunuş.
//    · testB4_AyniTus         — SK: Streak üstteyken üst çubuğun 🔥 çipine yeniden dokunuş (2 sn arayla) → kopya sayımı.
//    · testC_Clash            — Clash lobisi: açılış anı (tuşun açık / kapalı hâli kayıttan okunur).
//    · testD_SinyalKapisi     — SK: itilen Signal'in «TERMİNALE DÖN» kapısı (`navigateToTerminal(.signal)`: dünya geçişi).
//    · testE_BaglantiClassic  — Classic: derin bağlantılar (Activity sekmesindeyken `activity` · itilen üç ekran ·
//                               Item Terminal üstteyken `terminal`).
//    · testF_BaglantiSK       — SK: Item Terminal üstteyken `terminal`.
//    · testG1/G2_Perde…Classic — D2: perde AÇIKKEN yutulan / itmesiz kuruluş (görünmeyen yığına itme + ikinci bağlantı).
//    · testH_MagazaSekmesiClassic — D2: Mağaza üstteyken (sekme değişmiş) yine `store` → istenen sekme yerinde.
//    · testZ_KuruKosu         — uygulamayı AÇMADAN yardımcıların sınaması (hesap kilidi gerekmez).
//  Derin bağlantıyı test GÖNDERMEZ (`XCUIApplication.open(_:)` uygulamayı yeniden başlatıyor: ölçüldü, her bağlantıda
//  açılış ekranı): `betik/kos.sh` `simctl openurl` ile gönderir, test sistemin «Open in “CryptoHighway”?» sorusunu
//  yanıtlar. Eşgüdüm dosyayla: test `hazir-<ad>` yazar, betik bağlantıları sırayla yollar ve `bitti-<ad>` yazar.
//  Öğe arama TEK erişilebilirlik görüntüsünden (`snapshot()`) yapılır, dokunuş koordinatla: kök ağaç büyük, öğe
//  sorgusu saniyeler sürüyor (ölçüldü: çekmece satırı aramasının 10 turu 88 sn).
//  `TEST_RUNNER_SK_KARE_DIZIN` kare + eşgüdüm klasörü.
//

import XCTest

final class X348Perde: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var dizin: String { env["SK_KARE_DIZIN"] ?? NSTemporaryDirectory() }
    private let tahta = XCUIApplication(bundleIdentifier: "com.apple.springboard")

    private func an() -> String { String(format: "%.3f", Date().timeIntervalSince1970) }
    private func iz(_ s: String) { print("=== X348 \(an()) \(s) ===") }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        iz("kare \(ad)")
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("x348-\(ad).png"))
    }

    /// Önceki koşudan kalmış sistem sorusu varsa kapat (dokunuşları yutar).
    private func soruyuKapat() {
        let iptal = tahta.buttons["Cancel"]
        if iptal.exists { iptal.tap(); iz("kalan sistem sorusu kapatıldı"); usleep(500_000) }
    }

    private func baslat(kabuk: String, _ ek: [String] = []) -> XCUIApplication {
        soruyuKapat()
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", kabuk,
                               "-app_language", "tr"] + ek
        app.launch()
        sleep(7)
        iz("başladı kabuk=\(kabuk) \(ek)")
        return app
    }

    // MARK: - Tek görüntüden arama + koordinatla dokunuş

    private func gez(_ kok: XCUIElement, _ is: (XCUIElementSnapshot) -> Void) {
        guard let s = try? kok.snapshot() else { iz("görüntü alınamadı"); return }
        var yigin: [XCUIElementSnapshot] = [s]
        while let e = yigin.popLast() { `is`(e); yigin.append(contentsOf: e.children.reversed()) }
    }

    /// Etiketi `uygun` olan ilk öğenin çerçevesi (belge sırasıyla), `yer` süzgecinden geçen.
    private func cerceve(_ kok: XCUIElement, yer: (CGRect) -> Bool = { _ in true }, _ uygun: @escaping (String) -> Bool) -> CGRect? {
        var bulunan: CGRect?
        gez(kok) { e in
            if bulunan == nil, !e.label.isEmpty, uygun(e.label), e.frame.width > 1, yer(e.frame) { bulunan = e.frame }
        }
        return bulunan
    }

    private func nokta(_ kok: XCUIElement, _ p: CGPoint) -> XCUICoordinate {
        kok.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: p.x, dy: p.y))
    }

    private func orta(_ r: CGRect) -> CGPoint { CGPoint(x: r.midX, y: r.midY) }

    /// Görünen etiketlerin ilk 16'sı (hangi ekrandayız), tek görüntüden.
    private func neredeyim(_ app: XCUIApplication, _ ad: String) {
        var metin: [String] = []
        gez(app) { e in
            if e.elementType == .staticText, !e.label.isEmpty, e.frame.minY > 40, e.frame.minY < 760, metin.count < 16 {
                metin.append(String(e.label.prefix(24)))
            }
        }
        iz("\(ad) · metin \(metin)")
    }

    /// SK çekmecesini aç, satırı görünür yere kaydır; satırın orta noktası döner. Çekmece AÇIK kalır.
    /// Çekmece gövdesi tembel değil: satırın çerçevesi ekran dışındayken de görüntüde durur → gereken kaydırma
    /// sayısı TEK görüntüden hesaplanır, kaydırmalar aramasız yapılır, sonda bir doğrulama görüntüsü alınır.
    private func cekmecedeBul(_ app: XCUIApplication, _ ad: String) -> XCUICoordinate? {
        let ekran = app.frame
        guard let menu = cerceve(app, { $0 == "Menü" }) else { iz("menü düğmesi ölçülemedi (yok)"); return nil }
        nokta(app, orta(menu)).tap()
        usleep(1_200_000)
        let satirMi: (String) -> Bool = { $0 == ad || $0.hasPrefix(ad + ",") }
        let cekmecede: (CGRect) -> Bool = { $0.width > 150 && $0.maxX < ekran.width * 0.9 && $0.minX < ekran.width * 0.5 }
        let x = ekran.width * 0.3
        var n = 0
        while n < 4 {
            guard let r = cerceve(app, yer: cekmecede, satirMi) else { break }
            if r.midY > 170 && r.midY < ekran.height - 130 {
                iz("satır «\(ad)» çerçeve \(r) · \(n) tur")
                return nokta(app, orta(r))
            }
            var kalan = r.midY - ekran.height * 0.5
            while abs(kalan) > 30 {
                let adim = max(-560, min(560, kalan))
                let y0 = adim > 0 ? ekran.height * 0.84 : ekran.height * 0.22
                nokta(app, CGPoint(x: x, y: y0)).press(forDuration: 0.05, thenDragTo: nokta(app, CGPoint(x: x, y: y0 - adim)))
                kalan -= adim
            }
            usleep(400_000); n += 1
        }
        iz("satır «\(ad)» ölçülemedi (çekmecede bulunamadı / yerine gelmedi)")
        kaydet("satir-yok-\(ad)")
        return nil
    }

    /// Soldan sağa tam kaydırma = bir ekran geri (`FullSwipeBack`).
    private func geri(_ app: XCUIApplication) {
        let e = app.frame
        nokta(app, CGPoint(x: e.width * 0.08, y: e.height * 0.55))
            .press(forDuration: 0.05, thenDragTo: nokta(app, CGPoint(x: e.width * 0.92, y: e.height * 0.55)))
        sleep(2)
    }

    // MARK: - 1 · aynı ekran üstteyken aynı çekmece satırı (SK)

    func testA_AyniSatir() {
        let app = baslat(kabuk: "sk")
        for (i, ad) in ["c0 çekmece › TABLOLAR: itme (kontrol)", "c1 TABLOLAR üstteyken çekmece › TABLOLAR"].enumerated() {
            iz("ADIM \(ad)")
            if let k = cekmecedeBul(app, "TABLOLAR") { iz("dokunuş c\(i)"); k.tap(); iz("dokunuş c\(i) bitti"); sleep(3) }
            kaydet("dal-c\(i)-tablolar")
        }
        iz("BİTTİ aynı satır")
    }

    // MARK: - 2 · çift itme (SK)

    func testB_Cift() {
        let app = baslat(kabuk: "sk", ["-sk_pil", "train:lessons"])
        // GİZLİLİK: sahipsiz çekmece satırı → `yol.yurut` → `pushPrivacyPolicy` (kendi koruması yok).
        if let k = cekmecedeBul(app, "GİZLİLİK") {
            iz("ADIM g çift dokunuş GİZLİLİK")
            k.doubleTap(); iz("çift dokunuş bitti"); sleep(3)
            kaydet("cift-gizlilik-0")
            geri(app); kaydet("cift-gizlilik-1-geri")
            geri(app); kaydet("cift-gizlilik-2-geri")
        }
        iz("BİTTİ çift çekmece")
    }

    /// Koordinata çift dokunuş → kare; bir geri → kare; iki geri → kare.
    private func ciftVeGeri(_ app: XCUIApplication, _ r: CGRect, _ ad: String) {
        iz("ADIM çift dokunuş \(ad) \(r)")
        nokta(app, orta(r)).doubleTap(); iz("çift dokunuş bitti \(ad)"); sleep(3)
        kaydet("cift-\(ad)-0")
        geri(app); kaydet("cift-\(ad)-1-geri")
        geri(app); kaydet("cift-\(ad)-2-geri")
    }

    /// SK üst çubuğu itilen ekranda da durur: 🔥 çipi (`pushSkStreak`) ve zil (`pushNotificationsScreen`) kendi
    /// korumasını taşımaz, ikinci dokunuş aynı tuşa düşer.
    func testB2_CiftUstBar() {
        let app = baslat(kabuk: "sk")
        if let s = cerceve(app, yer: { $0.minY < 120 }, { $0.hasSuffix("Streak") && $0.contains("günlük") }) { ciftVeGeri(app, s, "streak") }
        else { neredeyim(app, "streak çipi ölçülemedi (yok)") }
        if let z = cerceve(app, yer: { $0.minY < 120 }, { $0 == "Bildirimler" }) { ciftVeGeri(app, z, "zil") }
        else { neredeyim(app, "zil ölçülemedi (yok)") }
        iz("BİTTİ çift üst bar")
    }

    /// Ders kartı: Train › DERSLER listesi (pil DERSLER ile açılır) › ikinci kartın «DEVAM» tuşu (`pushSkTrainDers`,
    /// kendi koruması var). Tuş erişilebilirlik görüntüsünde kendi çerçevesiyle çıkmıyor (üç denemede etiket araması
    /// başka öğeye düştü) → karedeki yerine koordinatla dokunulur (402 × 874 pt'de ≈ 337, 348).
    func testB3_CiftDers() {
        let app = baslat(kabuk: "sk", ["-sk_pil", "train:lessons"])
        let ekran = app.frame
        if let t = cerceve(app, yer: { $0.minY > ekran.height - 160 }, { $0 == "Train" }) { nokta(app, orta(t)).tap(); sleep(3) }
        kaydet("cift-ders-liste")
        let tus = CGRect(x: ekran.width * 0.84 - 20, y: ekran.height * 0.398 - 15, width: 40, height: 30)
        ciftVeGeri(app, tus, "ders")
        iz("BİTTİ çift ders")
    }

    /// Aynı ekran üstteyken aynı TUŞ (çekmecesiz): üst çubuğun 🔥 çipi → Streak; 2 sn sonra yine 🔥 (geçiş bitmiş,
    /// çip itilen ekranda da duruyor). `pushSkStreak` kendi korumasını taşımaz: ikinci dokunuş ikinci kopyayı iter mi.
    func testB4_AyniTus() {
        let app = baslat(kabuk: "sk")
        guard let s = cerceve(app, yer: { $0.minY < 120 }, { $0.hasSuffix("Streak") && $0.contains("günlük") }) else {
            neredeyim(app, "streak çipi ölçülemedi (yok)"); return
        }
        iz("ADIM t0 🔥 (itme)"); nokta(app, orta(s)).tap(); sleep(2)
        iz("ADIM t1 Streak üstteyken yine 🔥"); nokta(app, orta(s)).tap(); iz("dokunuş t1 bitti"); sleep(2)
        kaydet("aynitus-0")
        geri(app); kaydet("aynitus-1-geri")
        geri(app); kaydet("aynitus-2-geri")
        iz("BİTTİ aynı tuş")
    }

    // MARK: - 3 · Clash lobisi

    func testC_Clash() {
        // `-sk_yol clash`: kök kurulunca 1,5 sn sonra lobi itilir (çekmece › CLASH'in çağırdığı `yurut`); açılış anı kayıtta.
        let app = baslat(kabuk: "sk", ["-sk_yol", "clash"])
        var hal = "tuş yok"
        gez(app) { e in
            if ["KUYRUĞA GİR", "GİRİLİYOR…", "KUYRUKTAN ÇIK"].contains(e.label) { hal = "\(e.label) tür=\(e.elementType.rawValue) açık=\(e.isEnabled)" }
        }
        iz("clash · \(hal)")
        kaydet("clash-son")
        iz("BİTTİ clash")
    }

    // MARK: - 4 · Signal'in «TERMİNALE DÖN» kapısı: dünya geçişi, itme yok (SK)

    func testD_SinyalKapisi() {
        let app = baslat(kabuk: "sk", ["-sk_yol", "signal"])
        sleep(2)
        kaydet("dal-a0-signal")
        if let k = cerceve(app, { $0.uppercased(with: Locale(identifier: "tr")).contains("TERMİNALE DÖN") }) {
            iz("ADIM a1 «TERMİNALE DÖN» (dünya geçişi, itme YOK) dokunuş \(k)")
            nokta(app, orta(k)).tap(); sleep(3)
            kaydet("dal-a1-signal-dunya")
            neredeyim(app, "a1 sonrası")
        } else {
            neredeyim(app, "a1 «TERMİNALE DÖN» kapısı ölçülemedi (ekranda yok)")
        }
        iz("BİTTİ sinyal kapısı")
    }

    // MARK: - 5 · derin bağlantılar (betik yollar, test sistem sorusunu yanıtlar)

    /// `hazir-<ad>` yaz; `bitti-<ad>` görünene dek (en çok `ust` sn) sistem sorusunun `tus`una dokun.
    private func sorulariYanitla(_ ad: String, tus: String, ust: TimeInterval) {
        let hazir = URL(fileURLWithPath: dizin).appendingPathComponent("hazir-\(ad)")
        let bitti = URL(fileURLWithPath: dizin).appendingPathComponent("bitti-\(ad)")
        try? FileManager.default.removeItem(at: bitti)
        try? Data().write(to: hazir)
        iz("hazır \(ad)")
        let t0 = Date()
        var n = 0
        while Date().timeIntervalSince(t0) < ust, !FileManager.default.fileExists(atPath: bitti.path) {
            let b = tahta.buttons[tus]
            if b.exists {
                b.tap(); n += 1
                iz("soru \(n) «\(tus)» dokunuldu")
                usleep(600_000)
            } else { usleep(60_000) }
        }
        try? FileManager.default.removeItem(at: hazir)
        iz("sorular bitti \(ad): \(n) yanıt")
    }

    func testE_BaglantiClassic() {
        let app = baslat(kabuk: "classic")
        sorulariYanitla("classic", tus: "Open", ust: 60)
        kaydet("classic-son"); neredeyim(app, "classic son")
        iz("BİTTİ bağlantı classic")
    }

    func testF_BaglantiSK() {
        let app = baslat(kabuk: "sk")
        sorulariYanitla("sk", tus: "Open", ust: 40)
        kaydet("sk-son"); neredeyim(app, "sk son")
        iz("BİTTİ bağlantı sk")
    }

    // MARK: - 6 · D2 (denetim tur 12) · perde açıkken itmesiz / yutulan kuruluş — Classic

    /// Classic Pro sekmesinde `terminal` bağlantısı Item Terminal'i GÖRÜNMEYEN yığına iter (`navigateToTerminal`:
    /// `selectedBottomTab != .main` → `streakPath`): hedef görünmez, hazır sinyali doğmaz → perde 120 ms'de AÇILIR.
    /// Perde açıkken betik ikinci bağlantıyı yollar: `d2a` yutulan aynı hedef (`terminal`, Item Terminal zaten üstte)
    /// · `d2b` itmesiz kuruluş (`activity`: yığın boşalır + sekme geçişi). Uçta (fde5818c) perde kilitli kalıyordu
    /// (tam ekran dokunuş yutar); onarımda kapanır. Süre kayıttan sayılır; test yalnız sistem sorusunu yanıtlar.
    func testG1_PerdeYutulanClassic() {
        let app = baslat(kabuk: "classic")
        sorulariYanitla("d2a", tus: "Open", ust: 50)
        kaydet("d2a-son"); neredeyim(app, "d2a son")
        iz("BİTTİ d2a")
    }

    func testG2_PerdeItmesizClassic() {
        let app = baslat(kabuk: "classic")
        sorulariYanitla("d2b", tus: "Open", ust: 50)
        kaydet("d2b-son"); neredeyim(app, "d2b son")
        iz("BİTTİ d2b")
    }

    /// D2 devamı: yalnız görünmeyen yığına itme (Pro sekmesinde `terminal`), ikinci bağlantı yok. Uçta perde 450 ms
    /// kurulmuş Pro ekranının üstünde açılıyordu; onarımda açılmaz (yalnız görünen yığın itme sayılır).
    func testG3_GorunmeyenYiginClassic() {
        let app = baslat(kabuk: "classic")
        sorulariYanitla("d2c", tus: "Open", ust: 40)
        kaydet("d2c-son"); neredeyim(app, "d2c son")
        iz("BİTTİ d2c")
    }

    /// D2 son tur: Classic Pro sekmesinden Item Terminal (`terminal` bağlantısı = yan menü › Item Terminal'in çağrısı)
    /// GÖRÜNEN yığına itilir: tören ekranı → dokununca geçilir → Item Terminal; bir geri → Pro kökü.
    func testG4_ProdanItemTerminalClassic() {
        let app = baslat(kabuk: "classic")
        sorulariYanitla("d2d", tus: "Open", ust: 40)
        kaydet("d2d-1-toren"); neredeyim(app, "d2d-1 itmeden 1,5 sn sonra")
        let e = app.frame
        iz("ADIM d2d-2 törene dokunuş"); nokta(app, CGPoint(x: e.width * 0.5, y: e.height * 0.5)).press(forDuration: 0.15); sleep(3)
        kaydet("d2d-2-item-terminal"); neredeyim(app, "d2d-2 tören sonrası")
        geri(app); kaydet("d2d-3-bir-geri"); neredeyim(app, "d2d-3 bir geri sonrası")
        iz("BİTTİ d2d")
    }

    // MARK: - 8 · D2 devamı · Liderlik Tablosu üstteyken aynı rota: girişteki hâle yerinde (Classic)

    /// `-uiProbe leaderboard` → Liderlik (`.lfa`) → «Haftalık» → yan menü (başlık satırı) › Account-Management ›
    /// «Liderlik Tabloları» (`pushLeaderBoard(context: .lfa)`, aynı rota). Taban: yeni kopya (Günlük); uç: hiçbir şey
    /// (Haftalık kalır); onarım: aynı kopyada Günlük. (Kompakt başlığın sayacı yan menüyü açar, Liderlik'i değil.)
    func testI_LiderlikClassic() {
        let app = baslat(kabuk: "classic", ["-uiProbe", "leaderboard"])
        sleep(2)
        kaydet("lider-0-acildi"); neredeyim(app, "l0 açılış")
        if let h = cerceve(app, { $0 == "Haftalık" }) { iz("ADIM l1 Haftalık \(h)"); nokta(app, orta(h)).press(forDuration: 0.15); sleep(2) }
        else { neredeyim(app, "Haftalık ölçülemedi (yok)") }
        kaydet("lider-1-haftalik")
        let sayac: (String) -> Bool = { $0.uppercased(with: Locale(identifier: "tr")).contains("ÇEVRİMİÇİ") }
        guard let c = cerceve(app, yer: { $0.minY < 140 }, sayac) else { neredeyim(app, "başlık satırı ölçülemedi (yok)"); return }
        iz("ADIM l2a yan menü (başlık satırı) \(c)"); nokta(app, orta(c)).press(forDuration: 0.15); sleep(2)
        var satir = cerceve(app, { $0 == "Liderlik Tabloları" || $0.hasPrefix("Liderlik Tabloları,") })
        if satir == nil, let b = cerceve(app, { $0.lowercased().contains("account") }) {
            iz("ADIM l2b bölüm aç \(b)"); nokta(app, orta(b)).press(forDuration: 0.15); sleep(2)
            satir = cerceve(app, { $0 == "Liderlik Tabloları" || $0.hasPrefix("Liderlik Tabloları,") })
        }
        guard let s = satir else { kaydet("lider-satir-yok"); neredeyim(app, "«Liderlik Tabloları» satırı ölçülemedi (yok)"); return }
        iz("ADIM l2 Liderlik üstteyken yan menü › Liderlik Tabloları \(s)"); nokta(app, orta(s)).press(forDuration: 0.15); sleep(3)
        kaydet("lider-2-yine"); neredeyim(app, "l2 sonrası")
        geri(app); kaydet("lider-3-bir-geri"); neredeyim(app, "l3 bir geri sonrası")
        iz("BİTTİ liderlik")
    }

    // MARK: - 7 · D2 · Mağaza üstteyken Mağaza rotası: istenen sekme yerinde (Classic)

    /// Betik `store` yollar (Mağaza, ilk sekme) → test «Gold» sekmesine dokunur → betik yine `store` yollar. Taban:
    /// ikinci kopya itilirdi (ilk sekmede); uç: hiçbir şey olmuyordu (Gold'da kalır); onarım: aynı kopyada ilk sekme.
    func testH_MagazaSekmesiClassic() {
        let app = baslat(kabuk: "classic")
        sorulariYanitla("magaza1", tus: "Open", ust: 30)
        kaydet("magaza-0-acildi")
        if let g = cerceve(app, { $0 == "Gold" }) {
            iz("ADIM m1 Gold sekmesi \(g)"); nokta(app, orta(g)).tap(); sleep(2)
        } else { neredeyim(app, "Gold sekmesi ölçülemedi (yok)") }
        kaydet("magaza-1-gold")
        sorulariYanitla("magaza2", tus: "Open", ust: 30)
        kaydet("magaza-2-yine-store"); neredeyim(app, "m2 yine store sonrası")
        geri(app); kaydet("magaza-3-bir-geri"); neredeyim(app, "m3 bir geri sonrası")
        iz("BİTTİ mağaza")
    }

    // MARK: - Kuru koşu: uygulama AÇILMAZ (hesap kilidi gerekmez)

    func testZ_KuruKosu() {
        soruyuKapat()
        // (1) sistem sorusu eşgüdümü: betik bağlantı yollar, test «Cancel»a dokunur (uygulama açılmaz).
        sorulariYanitla("kuru", tus: "Cancel", ust: 25)
        // (2) tek görüntüden arama + koordinatla dokunuş: Ayarlar › General.
        let ayar = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        ayar.launch(); sleep(2)
        if let g = cerceve(ayar, { $0 == "General" }) {
            iz("General çerçeve \(g)")
            nokta(ayar, orta(g)).tap(); sleep(2)
            iz("About \(cerceve(ayar, { $0 == "About" }) != nil ? "bulundu" : "yok")")
            let e = ayar.frame
            nokta(ayar, CGPoint(x: e.width * 0.08, y: e.height * 0.55))
                .press(forDuration: 0.05, thenDragTo: nokta(ayar, CGPoint(x: e.width * 0.92, y: e.height * 0.55)))
            sleep(1)
            iz("geri sonrası General \(cerceve(ayar, { $0 == "General" }) != nil ? "bulundu" : "yok")")
        } else { iz("General yok") }
        neredeyim(ayar, "ayarlar")
        ayar.terminate()
        iz("BİTTİ kuru")
    }
}
