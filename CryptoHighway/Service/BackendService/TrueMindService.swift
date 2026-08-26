//
//  TrueMindService.swift
//  CryptoHighway
//
//  TRUE MIND (TME) — `GET /tme/home` istemcisi.
//

// ─────────────────────────────────────────────────────────────────────────────
// ⚠ SUNUCU KARANLIKKEN `available: false` DÖNER ve bu bir HATA DEĞİLDİR.
//
// `TME_ENABLED` kapalıyken servis taban-1 bir gövde döndürür (streakDays 1,
// willDays 1, mindScore 1) ve `available: false` der. Yüzey bunu bir arıza gibi
// göstermez — HİÇ ÇİZİLMEZ. Karanlık sistemin yüzeyi olmaz (a5b1ad2 emsali).
//
// 🔴 VE BU SIRA BİR KARARIN SONUCU (2026-08-26, The Reader):
// Flag'i önce açmak istedim; ölçüm durdurdu. Sunucu zinciri TAM BAĞLI
// (`tickTme` üç noktadan çağrılıyor, cron 15 dk'da bir koşuyor) ama iOS'ta
// tek bir çağrı yoktu. Flag = **borç saatinin başlaması**; yüzey yoksa oyuncu
// GÖREMEDİĞİ bir borç biriktirirdi. Doktrinin kendi kuralına aykırı: acı
// HAK EDİLMİŞ olmalı, sürpriz değil. ⇒ Önce yüzey, sonra flag.
// ─────────────────────────────────────────────────────────────────────────────

import Foundation
import Combine

final class TrueMindService {
    static let shared = TrueMindService()
    private let client = APIClient()
    private init() {}

    /// 🔴 `bearerToken` PARAMETRE — ve bu eksiklik bir kareyle yakalandı.
    ///
    /// İlk yazımda `Endpoint(path:method:)` yeterli sanmıştım; emsal aldığım
    /// `AppInfoService` token GEÇMİYORDU — ama o uç **auth'suz**. `/tme/home`
    /// `authenticator`ın arkasında ve `req.user?.uid` yoksa 401 atıyor.
    ///
    /// Sonuç sessizdi: kart "veri yok" diye çizilmiyordu, hata hiçbir yerde
    /// görünmüyordu. Ancak KAREYE yazdırılan hata metni gösterdi:
    /// `server(status: 401, "Unauthorized")`. Emsali yanlış seçmek, çalışan
    /// bir kodun çalışmayan bir kopyasını üretir.
    func getHome(bearerToken: String) -> AnyPublisher<TmeHomeResponse, APIError> {
        // ⚠ `additionalHeaders` `Endpoint`in değil `client.send`in parametresi
        // (emsal: DailyChallengeService). İkinci kez emsal hatası yaptım —
        // ilkinde auth'suz bir servisi örnek aldım, ikincisinde imzayı tahmin
        // ettim. Emsal OKUNUR, hatırlanmaz.
        let endpoint = Endpoint(path: "/tme/home", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
