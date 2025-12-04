//
//  SignalService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.11.2025.
//

import Combine
import Foundation

struct SignalResponse: Decodable {
    let data: SignalData
}

final class SignalService {
    static let shared = SignalService()
    private let client = APIClient()
    private init() {}
    
    //MARK: Get Current Signal
    func getCurrentSignal(bearerToken: String)->AnyPublisher<SignalResponse, APIError>{
        let endpoint = Endpoint(path: "/signals/current", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
    
    func applySignal(bearerToken: String){
        //
    }
}
