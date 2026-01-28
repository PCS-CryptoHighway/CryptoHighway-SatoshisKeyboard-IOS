//
//  MarketPlaceRepository.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.01.2026.
//

import Combine

final class MarketPlaceRepository {
    static let shared = MarketPlaceRepository()
    private let service = MarketPlaceService.shared
    private init() {}

    func fetchPairs() -> AnyPublisher<[PairData], Error> {
        return FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                self.service.getPairs(bearerToken: token)
                    .map(\.data)
                    .mapError { $0 as Error }
            }
            .eraseToAnyPublisher()
    }
}
