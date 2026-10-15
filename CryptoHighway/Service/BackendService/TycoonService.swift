//
//  TycoonService.swift
//  CryptoHighway
//

import Foundation
import Combine

// MARK: - Models

struct TycoonHarvestResponse: Decodable {
    let data: TycoonHarvestResult?

    // Some backends wrap in { claimed, amount, offlineHours } directly
    let claimed: Bool?
    let amount: String?
    let offlineHours: Double?
    // 📡 ORAN — sunucudan gelir, istemcide ASLA yeniden yazılmaz.
    // OPSİYONEL: alan gelmezse satır çizilmez, ekran bozulmaz (eski sunucu
    // ya da kısmi yanıt). `keyNotFound` riski YOK.
    let ratePerHour: String?
    let maxHours: Double?

    var result: TycoonHarvestResult {
        if let data { return data }
        return TycoonHarvestResult(
            claimed: claimed ?? false,
            amount: amount ?? "0",
            offlineHours: offlineHours ?? 0,
            ratePerHour: ratePerHour,
            maxHours: maxHours
        )
    }
}

struct TycoonHarvestResult: Codable {
    let claimed: Bool
    let amount: String
    let offlineHours: Double
    /// Saat başına biriken P1X — SUNUCUDAN. Opsiyonel: yoksa oran satırı
    /// çizilmez. ⚠ Buraya sabit yazmak yasak — aynı gerçeğin iki kaynağı
    /// bu deponun kayıtlı kusur sınıfıdır (Gold tier-2: sunucu 7.500,
    /// vitrin "5.000").
    var ratePerHour: String? = nil
    /// Birikimin tavanı (saat) — SUNUCUDAN.
    var maxHours: Double? = nil

    var amountDouble: Double {
        Double(amount) ?? 0
    }

    /// SAYI POLİTİKASI §7b.2 FACT-6 — hasat edilip BAKİYEYE yazılan P1X.
    /// Eski `%.1fK` half-up yuvarlıyordu (1.250 → "1.3K"); oyuncu cüzdanına
    /// düşenden farklı bir sayı görüyordu. Artık tam, gruplu.
    /// dalga-8 (h.34 + KARAR 52): P1X → sanal $ (÷100, tam) — "$12.50".
    var formattedAmount: String {
        P1XSymbol.dolar(amountDouble, dil: AppLocale.paraDili)
    }

    /// Saat başına oran — aynı kanonik biçimlendiriciden geçer ki hasat
    /// tutarıyla AYNI dili konuşsun (iki farklı biçim = iki farklı gerçek
    /// izlenimi).
    var formattedRate: String? {
        guard let ratePerHour, let d = Double(ratePerHour), d > 0 else { return nil }
        return P1XSymbol.dolar(d, dil: AppLocale.paraDili)
    }

    var formattedHours: String {
        String(format: "%.1f", offlineHours)
    }
}

// MARK: - Service

final class TycoonService {
    static let shared = TycoonService()
    private let client = APIClient()
    private init() {}

    /// GET /v3/tycoon/overload/preview — SALT OKUR (iOS Blok 348 · KARAR 112 D-2).
    /// Soğuk açılışta birikim · oran · tavan · `canClaim` Server'dan; sekiz alan
    /// zorunlu (`TycoonOnizleme`), okunamazsa ekran OFFLINE yazar.
    func previewPassiveHarvest(bearerToken: String) -> AnyPublisher<TycoonOnizlemeYaniti, APIError> {
        let endpoint = Endpoint(path: "/v3/tycoon/overload/preview", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }

    /// POST /v3/tycoon/overload
    func claimPassiveHarvest(bearerToken: String) -> AnyPublisher<TycoonHarvestResponse, APIError> {
        let endpoint = Endpoint(path: "/v3/tycoon/overload", method: .POST)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
