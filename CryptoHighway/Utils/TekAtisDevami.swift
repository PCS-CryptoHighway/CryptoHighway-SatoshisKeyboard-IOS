//
//  TekAtisDevami.swift
//  CryptoHighway
//
//  TEK-ATIŞ DEVAM — 20.47 (2026-09-06)
//  ==================================
//  🔴 CANLI ÇÖKME, KAYDI ELDE. Reader'ın telefonundan çekilen 21 çökme kaydının
//  **8'i** (2'si RELEASE = gerçek oyuncu kurulumu) tek bir yerdeydi:
//
//      0 libswiftCore          _assertionFailure
//      1 libswift_Concurrency  CheckedContinuation.resume(returning:)
//      2 CryptoHighway         closure #1 … in RealTimeService.sendPing()
//      3 CryptoHighway         thunk … (@guaranteed Error?) -> ()
//        (thread: com.apple.NSURLSession-delegate)
//
//  Yani `URLSessionWebSocketTask.sendPing`in tamamlayıcısı **BİRDEN FAZLA KEZ**
//  çağrıldı (iptal × pong yarışı) ve `CheckedContinuation` ikinci `resume`da
//  uygulamayı ÖLDÜRDÜ. "Checked" olan bu kontrolü Release'de de yapar — yani
//  bu bir DEBUG uyarısı değil, oyuncunun oturumunu bitiren gerçek bir çökmedir.
//
//  ═══ NEDEN TİP, NEDEN TEK YER ════════════════════════════════════════════
//  Kusur `sendPing`e özgü DEĞİL, **şekle** özgü: "bir kez çağrılacağına söz
//  verilen bir tamamlayıcıdan continuation'ı resume etmek". Depoda aynı şekilde
//  dört yer var (`sendPing` · Firebase `getIDTokenForcingRefresh` ·
//  `ASAuthorizationController` delegesi ×2). Tek yerde kapatılan kusur ikizinde
//  yaşar — bu yüzden çözüm bir sarmalayıcı ve bir nöbet:
//  `tools/numbers/tek_atis_devam_guard.py` yeni bir `withChecked*Continuation`
//  bu sarmalayıcı olmadan doğarsa KIRMIZI yanar.
//
//  ⚠ `@unchecked Sendable` bilinçli: kilit ile korunuyor. Tamamlayıcılar başka
//    thread'lerden (URLSession delege kuyruğu, Firebase iş parçacığı) gelir.
//
import Foundation

/// `CheckedContinuation`ı **tam bir kez** resume eden sarmalayıcı.
/// İkinci çağrı sessizce yutulur — çünkü alternatif `fatalError`dır.
final class TekAtisDevami<T, E: Error>: @unchecked Sendable {
    private let kilit = NSLock()
    private var devam: CheckedContinuation<T, E>?

    init(_ devam: CheckedContinuation<T, E>) {
        self.devam = devam
    }

    /// Başarıyla bitir. İkinci çağrı NO-OP.
    @discardableResult
    func dondur(_ deger: T) -> Bool {
        guard let d = al() else { return false }
        d.resume(returning: deger)
        return true
    }

    /// Hatayla bitir. İkinci çağrı NO-OP.
    @discardableResult
    func firlat(_ hata: E) -> Bool {
        guard let d = al() else { return false }
        d.resume(throwing: hata)
        return true
    }

    private func al() -> CheckedContinuation<T, E>? {
        kilit.lock()
        defer { kilit.unlock() }
        let d = devam
        devam = nil
        return d
    }
}

extension TekAtisDevami where T == Void {
    /// Değersiz bitiş (`Void`) — `sendPing` gibi yalnız "bitti" diyen yollar.
    @discardableResult
    func bitir() -> Bool { dondur(()) }
}
