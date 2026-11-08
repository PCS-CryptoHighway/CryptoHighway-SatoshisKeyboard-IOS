//
//  X67SoketGezinti.swift
//  CryptoHighwayUITests
//
//  X67 (2026-11-08) — Classic kabukta WebSocket devri ölçümü. Uygulamayı YENİDEN BAŞLATMAZ: zaten açık olan
//  süreci (`simctl launch --console-pty` ile, konsolu dosyaya akan) `activate()` ile öne alır ve Classic
//  sekmeleri arasında gezer: LFA · Activity · Pro · Pro kaydırma · Long sheet aç/kapa · arka plan/ön plan.
//  Her adımın başlangıcı `SK_IZ` dosyasına `epoch adım` satırı olarak yazılır; ölçüm betiği istemci konsolundaki
//  «WS creating task» sayısını aynı saatle örnekler → hangi adımın yeni soket açtırdığı görünür.
//  Emir gönderilmez, para tuşuna basılmaz, yeni uid açılmaz.
//

import XCTest

final class X67SoketGezinti: XCTestCase {

    private var iz: FileHandle?

    private func adim(_ ad: String) {
        let satir = "\(Int(Date().timeIntervalSince1970)) \(ad)\n"
        print("=== X67 \(satir)", terminator: "")
        iz?.write(satir.data(using: .utf8)!)
    }

    private func dokun(_ app: XCUIApplication, _ etiket: String) -> Bool {
        let b = app.buttons.matching(NSPredicate(format: "label ==[c] %@", etiket)).firstMatch
        guard b.waitForExistence(timeout: 5), b.isHittable else { return false }
        b.tap()
        return true
    }

    func testClassicGezinti() {
        let env = ProcessInfo.processInfo.environment
        if let yol = env["SK_IZ"] {
            FileManager.default.createFile(atPath: yol, contents: nil)
            iz = FileHandle(forWritingAtPath: yol)
        }
        let tur = Int(env["SK_TUR"] ?? "3") ?? 3
        let bekle = UInt32(env["SK_BEKLE"] ?? "10") ?? 10
        // xcodebuild test kurulumu açık süreci öldürür; ölçüm betiği uygulamayı bu bekleyişte konsollu yeniden açar.
        sleep(UInt32(env["SK_ILK"] ?? "30") ?? 30)
        let app = XCUIApplication(bundleIdentifier: "com.pcs.cryptohighway")
        app.activate()
        sleep(3)
        adim("basla")
        for t in 1...tur {
            for sekme in ["LFA", "Activity", "Pro"] {
                adim("t\(t)-\(sekme)-\(dokun(app, sekme) ? "ok" : "yok")")
                sleep(bekle)
            }
            let w = app.windows.firstMatch
            w.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.8))
                .press(forDuration: 0.05, thenDragTo: w.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.4)))
            adim("t\(t)-pro-kaydir")
            sleep(bekle)
            let long = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Long' OR label CONTAINS[c] 'Uzun'")).firstMatch
            if long.exists && long.isHittable {
                long.tap()
                adim("t\(t)-long-sheet")
                sleep(bekle)
                app.swipeDown(velocity: .fast)
                adim("t\(t)-long-kapat")
                sleep(bekle)
            } else {
                adim("t\(t)-long-yok")
            }
            XCUIDevice.shared.press(.home)
            adim("t\(t)-arka-plan")
            sleep(bekle)
            app.activate()
            adim("t\(t)-on-plan")
            sleep(bekle)
        }
        adim("bitti")
        try? iz?.close()
    }
}
