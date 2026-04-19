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
    let firstLaunch: String
    let tradingFooter: String
    let currencySymbol: String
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
