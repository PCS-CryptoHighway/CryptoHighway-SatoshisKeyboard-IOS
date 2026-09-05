//
//  SiwaIptal.swift — Sign in with Apple grant iptali, hesap silmede
//  (2026-09-05, HAT ⑯ · 18.9)
//
//  Apple 5.1.1(v) + 2022-06-30 şartı: hesap silinince Apple ile giriş yetkisi
//  de iptal edilir (Ayarlar > Apple Hesabı > "Apple ile Giriş" listesinden
//  düşer; inceleme bunu kontrol eder).
//
//  Ölçüldü (09-05): eski yol GİRİŞTE saklanan tek kullanımlık kodu kullanıyordu —
//  Apple kodu ~5 dk yaşar, silme dakikalar/günler sonra gelir → `invalid_grant`,
//  sessiz. Üstelik `Auth.revokeToken` Firebase'e oturumdaki kullanıcının
//  idToken'ıyla gider (SDK `RevokeTokenRequest.idToken`) ve sunucu `DELETE
//  /users/{uid}` Firebase hesabını da sildiği için çağrı SUNUCUDAN SONRA
//  yapılınca kullanıcı yoktur. İki halka birden kırıktı: grant pratikte hiç
//  iptal edilmiyordu.
//
//  Yeni sıra: TAZE kod (Apple ile yeniden yetkilendirme) → revoke (Firebase
//  kullanıcısı hâlâ oturumdayken) → sunucu DELETE → Firebase delete.
//  - Kullanıcı Apple sayfasını kapatırsa (vazgeçme) silme YAPILMAZ: hiçbir
//    şey silinmedi, hesap sağlam.
//  - Yetkilendirme başka nedenle düşerse (Apple ID cihazdan kaldırılmış vb.)
//    ya da revoke düşerse silme revoke'suz DEVAM eder — oyuncunun silme
//    hakkı Apple'ın ucuna rehin bırakılmaz — ve sonuç telemetriye yazılır
//    (`auth_fail step=siwa_revoke asama=yetki|revoke`): sessiz düşme yok.
//  - Kod SAKLANMAZ (UserDefaults stash'i söküldü); bellekte alınır, hemen
//    harcanır.
//
//  Silme sırası KARAR 08-10 (backend-önce Firebase) KORUNUR: iptal üçüncü bir
//  adımdır, Firebase silme değil.

import FirebaseAuth
import Foundation

enum SiwaIptalSonucu: Equatable {
    /// Apple grant'ı iptal edildi.
    case tamam
    /// Kullanıcı Apple sayfasını kapattı — silme yapılmaz.
    case vazgecti
    /// Yetkilendirme (`yetki`) ya da revoke (`revoke`) düştü; silme revoke'suz sürer.
    case atlandi(String)
}

enum SiwaIptal {
    /// `kodAl`: Apple ile yeniden yetkilendirip TAZE `authorizationCode` döndürür
    /// (`AuthViewModel.tazeAppleYetkiKodu`). Firebase kullanıcısı hâlâ oturumdayken
    /// çağrılmalı — sunucu DELETE'ten ÖNCE.
    @MainActor
    static func calistir(kodAl: () async throws -> String) async -> SiwaIptalSonucu {
        FunnelTelemetry.shared.authStep(.siwaRevoke, .enter, provider: "apple")
        let kod: String
        do {
            kod = try await kodAl()
        } catch {
            // Vazgeçme hata değildir (oauth dalıyla aynı kural) ama SESSİZ DE DEĞİLDİR:
            // Apple 1001 her zaman "kullanıcı kapattı" değil (App ID kayıt arızası
            // "Sign Up Not Completed" da 1001 döner — çürütme paneli 09-05). Huniye
            // `blocked` yazılır ki `enter` var / `ok` yok satırı yorumsuz kalmasın.
            if AuthTelemetry.isUserCancellation(error) {
                FunnelTelemetry.shared.authStep(.siwaRevoke, .blocked, provider: "apple")
                return .vazgecti
            }
            AuthTelemetry.shared.report(
                .siwaRevoke, error: error, provider: "apple", extra: ["asama": "yetki"])
            return .atlandi("yetki")
        }
        // SDK gerçeği (Auth.swift `revokeToken`: `_currentUser?.internalGetToken`): oturumda
        // kullanıcı yoksa completion HİÇ dönmez → `await` sonsuza dek bekler, silme asılı
        // kalır. Yarış hâli için burada da kapı: kullanıcı yoksa revoke atlanır, silme sürer.
        guard Auth.auth().currentUser != nil else {
            AuthTelemetry.shared.report(
                .siwaRevoke, code: "client.no_current_user", provider: "apple",
                extra: ["asama": "oturum"])
            return .atlandi("oturum")
        }
        do {
            try await Auth.auth().revokeToken(withAuthorizationCode: kod)
            FunnelTelemetry.shared.authStep(.siwaRevoke, .ok, provider: "apple")
            return .tamam
        } catch {
            AuthTelemetry.shared.report(
                .siwaRevoke, error: error, provider: "apple", extra: ["asama": "revoke"])
            return .atlandi("revoke")
        }
    }
}
