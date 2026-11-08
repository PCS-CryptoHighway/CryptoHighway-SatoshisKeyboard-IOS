//
//  X67DevirDokunus.swift
//  CryptoHighwayUITests
//
//  X67 (2026-11-08) — devir şeridi dokunuş kanıtı. Uygulamayı BAŞLATMAZ: ölçüm betiği iki aynı uid'li
//  klonu açar (A devredilir), bu test A'daki zaten açık süreci `activate()` ile alır ve «başka cihazda»
//  şeridine BİR kez dokunur. Classic tam bar · kompakt bar · SK şeridi aynı a11y/metin anahtarını taşır.
//  `SK_IZ` dosyasına `epoch dokundu|şerit-yok` yazar. Emir yok, para tuşu yok, yeni uid yok.
//

import XCTest

final class X67DevirDokunus: XCTestCase {

    func testSeritDokunusu() {
        let env = ProcessInfo.processInfo.environment
        sleep(UInt32(env["SK_ILK"] ?? "45") ?? 45)
        let app = XCUIApplication(bundleIdentifier: "com.pcs.cryptohighway")
        app.activate()
        sleep(2)
        let p = NSPredicate(format: "label CONTAINS[c] 'another device' OR label CONTAINS[c] 'başka cihaz' OR label CONTAINS[c] 'BURADA OYNA'")
        let adaylar = [app.buttons.matching(p).firstMatch, app.staticTexts.matching(p).firstMatch,
                       app.otherElements.matching(p).firstMatch]
        let hedef = adaylar.first { $0.waitForExistence(timeout: 3) && $0.isHittable }
        let sonuc: String
        if let hedef {
            let etiket = hedef.label   // dokunuştan ÖNCE: devralınca şerit kaybolur
            hedef.tap()
            sonuc = "dokundu \(etiket)"
        } else {
            sonuc = "şerit-yok"
        }
        print("=== X67 \(sonuc) ===")
        if let yol = env["SK_IZ"] {
            try? "\(Int(Date().timeIntervalSince1970)) \(sonuc)\n".write(toFile: yol, atomically: true, encoding: .utf8)
        }
        sleep(3)
    }
}
