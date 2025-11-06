//
//  FavoritesService.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.11.2025.
//

import Foundation
import Combine

//MARK: Get Favorites Response
struct GetFavoritesResponse: Decodable{
    let data: [FavoritesCoin]
}

//MARK: Add Favorites Request
struct AddFavoritesRequest: Encodable {
    let coin: String
}

//MARK: Add Favorites Response
struct AddFavoritesResponse: Decodable {
    let data: FavoritesCoin
}


final class FavoritesService {
    static let shared = FavoritesService()
    private let client = APIClient()
    private init (){}
    
    //MARK: Get Favorites
    func getFavorites(bearerToken: String)->AnyPublisher<GetFavoritesResponse, APIError>{
        let endpoint = Endpoint(path: "/favorites", method: .GET)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
    
    //MARK: Add Favorites
    func addFavorites(coin: String, bearerToken: String)->AnyPublisher<AddFavoritesResponse, APIError>{
        let endpoint = Endpoint(path: "/favorites", method: .POST)
        let body = AddFavoritesRequest(coin: coin)
        return client.send(endpoint, body: body, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
    
    //MARK: Delete Favorites
    func deleteFavorites(coin: String, bearerToken: String)->AnyPublisher<EmptyResponseBody, APIError>{
        let endpoint = Endpoint(path: "/favorites/\(coin)", method: .DELETE)
        return client.send(endpoint, body: Optional<EmptyRequestBody>.none, additionalHeaders: ["Authorization": "Bearer \(bearerToken)"])
    }
}
