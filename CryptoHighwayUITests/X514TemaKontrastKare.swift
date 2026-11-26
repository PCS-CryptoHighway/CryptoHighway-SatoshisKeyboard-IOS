//
//  X514TemaKontrastKare.swift
//  CryptoHighwayUITests
//
//  sk-orkestra #514 — SK kabuğu › Train › Dōjō (`LFAPlayView`) ray haplarının KALICI durumları, tema başına:
//  sakin (DOKUN seçili) · ULTI açık (çekirdeğe dokunuştan 0,6 sn sonra) · ONE seçili (çekirdek → ULTI). Classic temayı
//  sabit Pro giyer (`TemaYonetici.classicTema`), temalı ray yalnız SK kabuğunda. Tema `-sk_tema <ad>` (argüman alanı,
//  kalıcı yazım yok). Metin boyunu test DEĞİŞTİRMEZ (`simctl ui content_size` koşudan önce).
//  Ortam: `SK_TEMALAR` (virgüllü; vars. v,pro,simple,focus,default) · `SK_DILLER` (vars. en,tr) · `SK_KARE_DIZIN` ·
//  `SK_ON` (dosya ön eki). Dokunuşlar koordinatla (ray yeri sakin karede bir kez okunur). Satır: `=== X514 … ===`.
//

import XCTest

final class X514TemaKontrastKare: XCTestCase {

    private var env: [String: String] { ProcessInfo.processInfo.environment.filter { !$0.value.isEmpty } }
    private var on: String { env["SK_ON"] ?? "x" }

    private func kaydet(_ ad: String) {
        let ss = XCUIScreen.main.screenshot()
        print("=== X514 kare \(on)-\(ad) \(Date()) ===")
        guard let dizin = env["SK_KARE_DIZIN"] else { return }
        try? ss.pngRepresentation.write(to: URL(fileURLWithPath: dizin).appendingPathComponent("\(on)-\(ad).png"))
    }

    func testX514TemaKontrast() {
        let temalar = (env["SK_TEMALAR"] ?? "v,pro,simple,focus,default").split(separator: ",").map(String.init)
        let diller = (env["SK_DILLER"] ?? "en,tr").split(separator: ",").map(String.init)
        for dil in diller {
            for tema in temalar {
                let app = XCUIApplication()
                app.launchArguments = ["-noPushPrompt", "-noAutoDailyReturn", "-noAchievementPop", "-sk_kabuk", "sk",
                                       "-sk_dunya", "train", "-sk_pil", "train:dojo", "-sk_tema", tema, "-app_language", dil]
                app.launch()
                let ad = "\(dil)-\(tema)"
                // Açılış: ray önce sönük/görünmez girer (ilk koşunun 7 sn karesi) → 7 sn ara kare, 15 sn kalıcı sakin kare.
                sleep(7); kaydet("\(ad)-k-acilis-7s")
                sleep(8); kaydet("\(ad)-k-sakin")
                let pencere = app.windows.firstMatch
                let boy = pencere.frame.size
                guard boy.width > 0,
                      let ulti = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "ULTI")).allElementsBoundByIndex
                        .filter({ $0.isHittable }).max(by: { $0.frame.minY < $1.frame.minY }) else {
                    print("=== X514 ölçülemedi: \(ad) ULTI hapı bulunamadı ===")
                    app.terminate(); continue
                }
                let f = ulti.frame
                print("=== X514 \(ad) ulti frame \(f) pencere \(boy) ===")
                let ultiK = pencere.coordinate(withNormalizedOffset: CGVector(dx: f.midX / boy.width, dy: f.midY / boy.height))
                let oda = pencere.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.47))
                // ULTI açık (1,9 sn pencere).
                oda.tap(); usleep(600_000); kaydet("\(ad)-k-ulti-acik")
                // Pencere kapandı, oturum sürüyor → DOKUN seçili (#514'ün kalıcı durumu).
                sleep(4); kaydet("\(ad)-k-dokun-oturum")
                // ONE seçili denemesi: çekirdek → hemen ULTI (XCUITest dokunuşu boşta bekler; tutmazsa kare ULTI/TAP gösterir).
                oda.tap(); ultiK.tap(); usleep(500_000); kaydet("\(ad)-k-one-secili")
                sleep(1)
                app.terminate()
            }
        }
    }
}
