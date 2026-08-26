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

    func getHome() -> AnyPublisher<TmeHomeResponse, APIError> {
        let endpoint = Endpoint(path: "/tme/home", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none)
    }
}
