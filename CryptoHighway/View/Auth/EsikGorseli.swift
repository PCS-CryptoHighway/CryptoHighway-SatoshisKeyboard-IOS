//
//  EsikGorseli.swift — giriş duvarının arka planı BİR KEZ, ARKA PLANDA hazırlanır
//  (2026-09-06, HAT ㉒ · 20.27)
//
//  ─────────────────────────────────────────────────────────────────────────
//  🔴 NEDEN VAR (ölçüldü)
//
//  Prod'da ilk oturumun 67–230. saniyesinde 21 MetricKit donması (1.011–3.067 ms)
//  ölçüldü; donmadan önceki son huni olayına göre **9'u giriş duvarında**.
//
//  `startBG` asset kataloğunda **2048×2048, scale 1** kayıtlı (2x/3x slotları boş):
//      diskte  4.789.062 B (Assets.car, LZFSE)
//      bellekte 2048 × 2048 × 4 = 16.777.216 B = 16 MiB ARGB
//  SwiftUI `Image("startBG")` bu çözmeyi ÇİZİM ANINDA ve ANA THREAD'de yapar.
//  `ThresholdBackdrop` giriş zincirinin **12 ekranında** çiziliyor (SignIn ·
//  CreateAccount · CreateName · CreateUsername · CreatePassword · AvatarSelection ·
//  VerifyEmail · StartView · ForgotPassword · ForgotPasswordVerify · ResetPassword ·
//  ResetPasswordSuccess) ve `worn == nil` dalı — yani kimlik kuşanmamış oyuncu —
//  YALNIZ İLK OTURUMDA doğrudur: kusurun ilk-oturum-özel olmasının sebebi budur.
//  Üstüne bellek uyarısı gelince (AppDelegate telemetrisi) CoreUI çözülmüş
//  bitmap'i atar → bir sonraki duvar 16 MiB'ı YENİDEN açar. Tek asset, dokuz çözme.
//
//  ─────────────────────────────────────────────────────────────────────────
//  NE YAPAR
//
//  Görseli bir kez, `utility` kuyruğunda `preparingForDisplay()` ile çözer ve
//  tutar; duvarlar hazır bitmap'i çizer (piksel çıktısı BİREBİR aynı — asset
//  küçültülmedi, gradyanlar/kafes değişmedi). Hazır değilse eski yola düşer:
//  görsel HİÇBİR ZAMAN kaybolmaz, yalnız çözme anı öne alınır.
//
//  ⚠ 16 MiB bellekte tutulur; bellek uyarısında BIRAKILIR (`birak()`) ve bir
//  sonraki fırsatta yeniden ısıtılır — jetsam'a yem olmamak için.
//

import UIKit

enum EsikGorseli {
    private static let kilit = NSLock()
    nonisolated(unsafe) private static var onbellek: UIImage?

    /// Hazırsa çözülmüş bitmap; değilse nil (çağıran eski yola düşer).
    static var hazir: UIImage? {
        kilit.lock()
        defer { kilit.unlock() }
        return onbellek
    }

    /// Açılışta çağrılır — ana thread'e DOKUNMAZ. Onboarding sürerken (60+ sn)
    /// hazırlanır; oyuncu giriş duvarına vardığında çözme bitmiştir.
    static func isit() {
        DispatchQueue.global(qos: .utility).async {
            guard hazir == nil, let ham = UIImage(named: "startBG") else { return }
            let hazirlanmis = ham.preparingForDisplay() ?? ham
            kilit.lock()
            onbellek = hazirlanmis
            kilit.unlock()
        }
    }

    /// Bellek uyarısında bırakılır; `isit()` bir sonraki fırsatta geri doldurur.
    static func birak() {
        kilit.lock()
        onbellek = nil
        kilit.unlock()
    }
}
