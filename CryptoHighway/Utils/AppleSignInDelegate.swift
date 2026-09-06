import Foundation
import AuthenticationServices
import UIKit

class AppleSignInDelegate: NSObject, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    // 20.47 — `didCompleteWithAuthorization` ve `didCompleteWithError` sözleşme
    // gereği birbirini dışlar, ama ikisi de gelirse (ya da biri iki kez)
    // `CheckedContinuation` uygulamayı ÖLDÜRÜR. Aynı şeklin kayıtlı kurbanı
    // `RealTimeService.sendPing`di; ikizini de sarmalıyoruz.
    private let devam: TekAtisDevami<ASAuthorization, Error>

    init(devam: TekAtisDevami<ASAuthorization, Error>) {
        self.devam = devam
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        devam.dondur(authorization)
    }

    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        devam.firlat(error)
    }

    /// Apple oturum sayfasının SUNULACAĞI pencere.
    ///
    /// ─────────────────────────────────────────────────────────────────────
    /// 🔴 CANLI HATA — ÖLÇÜLDÜ (2026-08-16, prod telemetrisi)
    ///
    /// `auth_fail` kayıtlarında **`apple.1000` × 25**: ilk 5 Ağustos, son
    /// BUGÜN, ve 228'den 246'ya kadar ON İKİ ayrı build'de. `apple.1000` =
    /// `ASAuthorizationError.unknown`; kullanıcı iptali DEĞİLDİR (o 1001) ve
    /// telemetri zaten iptalleri süzüyor. Yani Apple ile giriş — iki ön
    /// kapıdan biri — sistematik olarak başarısız oluyordu ve kimse görmedi.
    ///
    /// ÖNCEKİ KOD ÜÇ YERDEN KIRIKTI:
    ///   1. `connectedScenes.first` — `connectedScenes` bir **Set**'tir,
    ///      SIRASIZ. Arka planda ya da bağlantısı kesilmiş bir sahne
    ///      dönebilir; ön planda olmayan bir sahnede sayfa sunulamaz.
    ///   2. `windowScene.windows.first` — bu **anahtar pencere değildir**.
    ///      Klavye/alert pencereleri de bu dizidedir.
    ///   3. `return ASPresentationAnchor()` — "güvenli fallback" diye yazılmış
    ///      ama HİÇBİR sahneye bağlı olmayan, rootViewController'ı olmayan
    ///      BOŞ bir pencere döndürüyordu. Onun üstünde hiçbir şey sunulamaz →
    ///      sonuç **garantili 1000**. Yani kaçınılan şey çökme değil, sessiz
    ///      başarısızlıktı: `fatalError` bir kez ölür, bu her seferinde
    ///      kullanıcıyı kapıda bırakır.
    ///
    /// ŞİMDİ: ön planda AKTİF sahne → onun ANAHTAR penceresi. Bulunamazsa
    /// sırayla daralan gerçek adaylara düşülür. Hiçbiri yoksa ölü çapa
    /// döndürülür AMA SESSİZ DEĞİL — telemetriye ayrı bir kodla yazılır ki
    /// bir daha 25 kez görünmez kalmasın.
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let active = scenes.filter { $0.activationState == .foregroundActive }

        // Öncelik sırası: gerçekten görünen pencereden başlayıp daralır.
        let aday =
            active.compactMap({ $0.keyWindow }).first
            ?? active.flatMap({ $0.windows }).first(where: { $0.isKeyWindow })
            ?? active.flatMap({ $0.windows }).first(where: { !$0.isHidden })
            ?? scenes.compactMap({ $0.keyWindow }).first
            ?? scenes.flatMap({ $0.windows }).first(where: { $0.isKeyWindow })

        if let aday {
            return aday
        }

        // Buraya düşmek "sunulamaz" demektir ve Apple bunu 1000 olarak döner.
        // Ölü çapayı döndürmeye devam ediyoruz (çökmemek için) ama artık
        // AYRI BİR KODLA görünür: `apple.no_anchor` bir sonraki turda
        // doğrudan aranabilir.
        AuthTelemetry.shared.report(
            .oauth,
            code: "apple.no_anchor",
            provider: "apple",
            extra: [
                "scenes": String(scenes.count),
                "active": String(active.count),
            ]
        )
        return ASPresentationAnchor()
    }
}
