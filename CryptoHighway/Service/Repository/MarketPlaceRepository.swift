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
    
    func getPairs() -> AnyPublisher<[PairData], APIError>{
        return service.getPairs()
            .eraseToAnyPublisher()
    }
}
