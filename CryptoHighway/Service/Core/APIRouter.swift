//
//  APIRouter.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.01.2026.
//

import Alamofire
import Foundation

enum APIRouter: URLRequestConvertible {
    
    // --- Base URL ---
    static let baseURLString = "https://api.cryptohighway.app"
    
    case getPairs
    
    // --- Path Ayarları ---
    var path: String {
        switch self {
        case .getPairs:
            return "/marketplace/pairs"
        }
    }
    
    // --- Method Ayarları ---
    var method: HTTPMethod {
        switch self {
        case .getPairs:
            return .GET
        }
    }
    
    // --- Parametre Ayarları ---
    var parameters: Parameters? {
        switch self {
        default:
            return nil
        }
    }
    
    // --- Alamofire İçin İstek Oluşturucu ---
    func asURLRequest() throws -> URLRequest {
        let url = try APIRouter.baseURLString.asURL()
        var urlRequest = URLRequest(url: url.appendingPathComponent(path))
        
        // HTTP Method
        urlRequest.httpMethod = method.rawValue
        
        // Parametrelerin Kodlanması (Query veya Body)
        if let parameters = parameters {
            if method == .GET {
                urlRequest = try URLEncoding.default.encode(urlRequest, with: parameters)
            } else {
                urlRequest = try JSONEncoding.default.encode(urlRequest, with: parameters)
            }
        }
        
        return urlRequest
    }
}
