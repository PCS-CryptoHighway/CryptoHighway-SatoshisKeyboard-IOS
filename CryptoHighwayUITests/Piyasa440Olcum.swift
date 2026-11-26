//
//  Piyasa440Olcum.swift
//  CryptoHighwayUITests
//
//  #440 — Piyasa boşta perf ölçümünün GEZİNME aracı (Release build'de `-uiProbe` / `-sk_yol` derlenmez; yol oyuncunun
//  yolundan, dokunuşla açılır: SK çekmecesi › PİYASA · İŞLEM › PİYASA).
//    · `testGez` — `SK_ADIM_DOSYASI`ndaki adımları sırayla yürütür, «hazir» damgasını yazar, sonra `SK_BEKLE` sn yalnız
//      UYUR. Ölçüm (xctrace attach + Time Profiler) bu uykuda yapılır: pencerede erişilebilirlik sorgusu yoktur
//      (sorgu = uygulamada a11y anlık görüntüsü = yığına sızan iş).
//  Adım satırları:  bas <etiket>  ·  nokta <dx> <dy>  ·  cek <dy1> <dy2>  ·  bekle <sn>  ·  kare <ad>  ·  agac <ad>  ·  yukari | asagi
//  `SK_KARE_DIZIN` kare / ağaç / damga klasörü · `SK_DIL` tr|en (varsayılan tr). Sahte veri YOK: yerel dev API, canlı besleme.
//  Bulunamayan öğe «ölçülemedi» satırı basar ve testi düşürür (yanlış ekranda ölçüm alınmasın).
//

import XCTest

final class Piyasa440Olcum: XCTestCase {

    private var ortam: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }

    private func yaz(_ ad: String, _ metin: String) {
        guard let dizin = ortam["SK_KARE_DIZIN"] else { return }
        try? metin.write(to: URL(fileURLWithPath: dizin).appendingPathComponent(ad), atomically: true, encoding: .utf8)
    }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        guard let dizin = ortam["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(ad).png"))
    }

    /// Etiketi taşıyan, ekranın içinde duran ilk öğenin çerçevesi. Ağacın anlık görüntüsü bir kez alınır, etiket Swift'te
    /// karşılaştırılır (uzak yüklem «İ» taşıyan etikette eşleşmedi); satır kıvrımın altındaysa birkaç kez kaydırıp arar.
    private func bul(_ app: XCUIApplication, _ etiket: String) -> CGRect? {
        func ara(_ s: XCUIElementSnapshot, _ boy: CGFloat) -> CGRect? {
            if s.label == etiket, !s.frame.isEmpty, s.frame.minY >= 40, s.frame.maxY <= boy - 20 { return s.frame }
            for c in s.children { if let f = ara(c, boy) { return f } }
            return nil
        }
        for tur in 0..<8 {
            if let kok = try? app.snapshot(), let f = ara(kok, kok.frame.height) { return f }
            if tur > 0 {
                app.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.75))
                    .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.45)))
            }
            Thread.sleep(forTimeInterval: 1.2)
        }
        return nil
    }

    func testGez() throws {
        guard let dosya = ortam["SK_ADIM_DOSYASI"], let ham = try? String(contentsOfFile: dosya, encoding: .utf8) else {
            throw XCTSkip("SK_ADIM_DOSYASI yok — gezinme aracı elle koşulur")
        }
        let dil = ortam["SK_DIL"] ?? "tr"
        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk", "-app_language", dil,
                               "-AppleLanguages", "(\(dil))", "-AppleLocale", dil == "tr" ? "tr_TR" : "en_US"]
        app.launch()
        for satir in ham.split(separator: "\n").map({ $0.trimmingCharacters(in: .whitespaces) }) where !satir.isEmpty && !satir.hasPrefix("#") {
            let parca = satir.split(separator: " ", maxSplits: 1).map(String.init)
            let deger = parca.count > 1 ? parca[1] : ""
            switch parca[0] {
            case "bas":
                guard let e = bul(app, deger) else {
                    print("=== P440 «\(deger)» ölçülemedi (öğe yok) ===")
                    yaz("hata.txt", "öğe yok: \(deger)\n\(app.debugDescription)")
                    kaydet("hata")
                    XCTFail("öğe yok: \(deger)")
                    return
                }
                app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: e.midX, dy: e.midY)).tap()
                print("=== P440 bas «\(deger)» ===")
            case "nokta":
                let s = deger.split(separator: " ").compactMap { Double($0) }
                guard s.count == 2 else { XCTFail("nokta <dx> <dy>"); return }
                app.coordinate(withNormalizedOffset: CGVector(dx: s[0], dy: s[1])).tap()
            case "cek":
                let s = deger.split(separator: " ").compactMap { Double($0) }
                guard s.count == 2 else { XCTFail("cek <dy1> <dy2>"); return }
                app.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: s[0]))
                    .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: s[1])))
            case "bekle":
                Thread.sleep(forTimeInterval: Double(deger) ?? 1)
            case "kare":
                kaydet(deger)
            case "agac":
                yaz("\(deger).txt", app.debugDescription)
            case "yukari", "asagi":
                let y: CGFloat = parca[0] == "yukari" ? 0.7 : 0.4, y2: CGFloat = parca[0] == "yukari" ? 0.45 : 0.65
                app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: y))
                    .press(forDuration: 0.05, thenDragTo: app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: y2)))
            default:
                XCTFail("bilinmeyen adım: \(satir)")
                return
            }
        }
        yaz("hazir.txt", "hazir \(Date().timeIntervalSince1970)\n")
        print("=== P440 hazir ===")
        // ÖLÇÜM PENCERESİ SORGUSUZDUR (543-b emsali): test yalnız uyur, uygulamanın ağacını sorgulamaz; Time Profiler bu
        // pencerede çalışan sürece attach ile bağlıdır. Test bitince koşucu uygulamayı kapatır.
        Thread.sleep(forTimeInterval: Double(ortam["SK_BEKLE"] ?? "") ?? 0)
    }
}
