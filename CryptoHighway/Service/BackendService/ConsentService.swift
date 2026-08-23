//
//  ConsentService.swift
//  CryptoHighway
//
//  §10 C·SOR — PAZARLAMA RIZASI (KVKK + 6563/İYS).
//
//  🔴 NEDEN AYRI BİR UÇ: `allowedTopics` bir TERCİHTİR, bir RIZA KANITI
//  değil. Prod ölçümü: 41 kullanıcıda MARKETING açıktı ve HİÇBİRİ bunu
//  seçmemişti — varsayılan yazmıştı. Varsayılan açık olmak "opt-out"tur ve
//  KVKK/İYS'de geçerli rıza sayılmaz.
//
//  Bu yüzden bildirim tercihinden AYRI bir kayıt tutulur: kim, ne zaman,
//  HANGİ METNE onay verdi. İYS her alıcının onayını ayrı ayrı ister.
//
//  ⚠ METİN SÜRÜMÜ SUNUCUDAN GELİR — istemci göndermez. Uydurma bir sürüm
//  İYS'ye YANLIŞ KANIT olarak yüklenirdi.
//

import Foundation
import Combine

struct MarketingConsentState: Decodable {
    let granted: Bool
    let grantedAt: String?
    let revokedAt: String?
    let textVersion: String?
    /// İstemcinin göstereceği metnin YÜRÜRLÜKTEKİ sürümü.
    let currentTextVersion: String
    /// true → eldeki rıza ESKİ bir metne ait; yeniden sorulmalı.
    let needsRenewal: Bool
}

struct MarketingConsentResponse: Decodable { let data: MarketingConsentState }

private struct ConsentGrantBody: Encodable { let source: String }

final class ConsentService {
    static let shared = ConsentService()
    private let client = APIClient()
    private init() {}

    /// GET /notifications/consent/marketing
    func getMarketing(bearerToken: String) -> AnyPublisher<MarketingConsentResponse, APIError> {
        client.send(Endpoint(path: "/notifications/consent/marketing", method: .GET),
                    body: Optional<EmptyRequestBody>.none,
                    additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    /// POST — AÇIK rıza. `source` sayılabilir olsun diye sabit küme.
    func grantMarketing(source: String, bearerToken: String) -> AnyPublisher<MarketingConsentResponse, APIError> {
        client.send(Endpoint(path: "/notifications/consent/marketing", method: .POST),
                    body: ConsentGrantBody(source: source),
                    additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    /// DELETE — ret. 6563 "kolay olmalı" der: bu uç `grant` ile AYNI
    /// yetki seviyesindedir, reddi zorlaştıran ek kapı YOKTUR.
    func revokeMarketing(bearerToken: String) -> AnyPublisher<MarketingConsentResponse, APIError> {
        client.send(Endpoint(path: "/notifications/consent/marketing", method: .DELETE),
                    body: Optional<EmptyRequestBody>.none,
                    additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
