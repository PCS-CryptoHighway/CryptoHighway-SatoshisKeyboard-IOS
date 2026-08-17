//
//  DisclaimerService.swift
//  CryptoHighway
//

import Combine
import Foundation

struct DisclaimerResponse: Decodable {
    let data: DisclaimerData
}

struct DisclaimerData: Decodable {
    struct FirstLaunch: Decodable {
        let title: String
        let body: String
        let acceptLabel: String
    }

    struct TradingFooter: Decodable {
        let text: String
    }

    let firstLaunch: FirstLaunch
    let tradingFooter: TradingFooter
    let priceTag: String
    let currencySymbol: String
    let currencyName: String

    /// SUNUCUNUN SERVİS ETTİĞİ DİL — sözleşme alanı (2026-08-17).
    ///
    /// `Optional` olması ZORUNLU ve alanın bütün amacı budur: TR desteği
    /// OLMAYAN eski bir sunucu bunu göndermez → `nil` → istemci yerel Türkçe
    /// yedeğinde KALIR. `"tr"` gelirse gövdenin gerçekten Türkçe olduğunu
    /// SUNUCU beyan etmiştir ve backend kazanır.
    ///
    /// Onsuz TR dalını backend'e açmak REGRESYON olurdu: eski sunucu İngilizce
    /// döner, istemci "backend var" diye onu basar ve Türk oyuncu compliance
    /// metnini İngilizce okur. Tahmin etmiyoruz, SORUYORUZ.
    let locale: String?
}

final class DisclaimerService {
    static let shared = DisclaimerService()
    private let client = APIClient()
    private init() {}

    func getDisclaimer() -> AnyPublisher<DisclaimerResponse, APIError> {
        let endpoint = Endpoint(path: "/app-disclaimer", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none
        )
    }
}
