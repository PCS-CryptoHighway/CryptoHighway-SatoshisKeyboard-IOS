//
//  MarketPlaceService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.01.2026.
//

import Alamofire
import Combine
import Foundation

struct GetPairsResponse: Decodable {
    let data: [PairData]
}

final class MarketPlaceService {
    static let shared = MarketPlaceService()
    private init() {}

    func getPairs() -> AnyPublisher<[PairData], APIError> {

        return NetworkManager.shared.session
            .request(APIRouter.getPairs)
            .validate()
            .publishDecodable(
                type: GetPairsResponse.self,
                decoder: NetworkManager.shared.decoder
            )
            .value()
            .map(\.data)
            .mapError { APIError.from(afError: $0) }
            .eraseToAnyPublisher()
    }
}
