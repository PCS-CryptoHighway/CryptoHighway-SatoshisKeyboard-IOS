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
