//
//  Hap482Olcum.swift
//  CryptoHighwayUITests
//
//  #482 (TF 2017 tarama 13) — SK Terminal'de hızlı FUN ↔ RANKED dizisi: hap dokunuşları ~1 sn arayla,
//  XCUITest'in «idle bekle» adımı kapatılarak gönderilir. ⚠ ÖLÇÜLDÜ (2026-11-23, yük 500–1000): olay sentezi yine
//  uygulamanın olayı almasını bekler — dokunuşlar ana iş parçacığı duruşunun ARKASINA dizilir (aralık ~5–7 sn),
//  yani insan parmağındaki KUYRUK BİRİKMESİ bu testle üretilemez; test her geçişin ara karelerini ölçer. Kare dışarıdan
//  (`simctl io screenshot`, 0,33 sn aralı) alınır; test yalnız damga yazar:
//    `<dizin>/hap482-damga.txt` → «hazir <t>» (koordinatlar kuruldu) · «dokunus <i> <FUN|RANKED> <t>» · «bitti <t>».
//  Gezinme a11y sorgusuyla yapılır, DİZİ SORGUSUZDUR (koordinatlar diziden önce bir kez kurulur).
//  Ortam: SK_KARE_DIZIN (damga dizini) · SK_DIL (tr|en) · SK_ARALIK (sn, varsayılan 1.0) · SK_ADET (varsayılan 6)
//  · SK_HAZIR_BEKLE (hazır damgasından sonra ilk dokunuşa dek sn, varsayılan 3).
//  Sahte veri yok: canlı besleme, gerçek kabuk. Bulunamayan öğe «ölçülemedi» ile düşer.
//

import XCTest
import ObjectiveC

final class Hap482Olcum: XCTestCase {

    private var ortam: [String: String] { ProcessInfo.processInfo.environment }

    private func damga(_ satir: String) {
        let t = String(format: "%.3f", Date().timeIntervalSince1970)
        print("=== HAP482 \(satir) \(t) ===")
        guard let dizin = ortam["SK_KARE_DIZIN"] else { return }
        let url = URL(fileURLWithPath: dizin).appendingPathComponent("hap482-damga.txt")
        let ek = "\(satir) \(t)\n"
        if let h = try? FileHandle(forWritingTo: url) {
            h.seekToEndOfFile(); h.write(ek.data(using: .utf8)!); try? h.close()
        } else {
            try? ek.write(to: url, atomically: true, encoding: .utf8)
        }
    }

    /// XCUITest her olaydan önce uygulamanın boşa çıkmasını bekler. Parmak beklemez: dizi süresince bu bekleme
    /// kapatılır (yalnız bu ölçüm sınıfında, `XCUIApplicationProcess`in bekleme seçicileri boş gövdeye bağlanır).
    private static func bekleyisiKapat() {
        guard let sinif = NSClassFromString("XCUIApplicationProcess") else { return }
        let bos1: @convention(block) (AnyObject, Bool) -> Void = { _, _ in }
        let bos2: @convention(block) (AnyObject, Bool, Bool) -> Void = { _, _, _ in }
        for (ad, blok) in [("waitForQuiescenceIncludingAnimationsIdle:", imp_implementationWithBlock(bos1)),
                           ("waitForQuiescenceIncludingAnimationsIdle:isPreEvent:", imp_implementationWithBlock(bos2))] {
            if let m = class_getInstanceMethod(sinif, NSSelectorFromString(ad)) {
                method_setImplementation(m, blok)
            }
        }
    }

    func testHizliDizi() throws {
        let dil = ortam["SK_DIL"] ?? "tr"
        let aralik = TimeInterval(ortam["SK_ARALIK"] ?? "1.0") ?? 1.0
        let adet = Int(ortam["SK_ADET"] ?? "6") ?? 6
        let hazirBekle = TimeInterval(ortam["SK_HAZIR_BEKLE"] ?? "3") ?? 3

        let app = XCUIApplication()
        app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop",
                               "-sk_kabuk", "sk", "-sk_pil", "terminal:ranked", "-app_language", dil]
        app.launch()

        let fun = app.buttons["FUN"].firstMatch
        let ranked = app.buttons["RANKED"].firstMatch
        if !ranked.waitForExistence(timeout: 30) {
            // Terminal dünyası açık değilse alt kapsülün ilk tuşu (Fun/Ranked) ile gir.
            let tus = app.buttons["Ranked"].firstMatch
            if tus.waitForExistence(timeout: 10) { tus.tap() }
        }
        guard ranked.waitForExistence(timeout: 30), fun.exists else {
            damga("olculemedi hap bulunamadi")
            XCTFail("ölçülemedi: FUN/RANKED hapı bulunamadı")
            return
        }
        sleep(6)   // ilk kurulum + besleme otursun
        let kF = fun.frame, kR = ranked.frame
        let pF = app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: kF.midX, dy: kF.midY))
        let pR = app.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: kR.midX, dy: kR.midY))
        damga("hazir FUN=\(Int(kF.midX)),\(Int(kF.midY)) RANKED=\(Int(kR.midX)),\(Int(kR.midY))")
        Thread.sleep(forTimeInterval: hazirBekle)

        Self.bekleyisiKapat()
        let t0 = Date()
        for i in 0..<adet {
            let hedefFun = i % 2 == 0   // Ranked'den başlar: FUN, RANKED, FUN, …
            let bekle = t0.addingTimeInterval(Double(i) * aralik).timeIntervalSinceNow
            if bekle > 0 { Thread.sleep(forTimeInterval: bekle) }
            damga("dokunus \(i + 1) \(hedefFun ? "FUN" : "RANKED")")
            (hedefFun ? pF : pR).tap()
        }
        damga("bitti")
        Thread.sleep(forTimeInterval: 8)
    }
}
