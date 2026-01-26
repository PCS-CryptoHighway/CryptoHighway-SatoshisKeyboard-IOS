//
//  NetworkManager.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.01.2026.
//

import Alamofire
import Foundation

final class NetworkManager {
    
    // Singleton - Tek erişim noktası
    static let shared = NetworkManager()
    
    // Alamofire Session (Cache, Interceptor ve Timeout ayarlı)
    let session: Session
    
    // APIClient'taki özel Decoder'ın aynısı (Tarih formatları için KRİTİK)
    let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .custom { decoder -> Date in
            let container = try decoder.singleValueContainer()
            let str = try container.decode(String.self)
            
            // APIClient'taki formatlayıcıyı buraya taşıdık
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [
                .withInternetDateTime,
                .withFractionalSeconds
            ]
            
            if let date = formatter.date(from: str) {
                return date
            }
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Invalid date format: \(str)"
            )
        }
        return d
    }()
    
    private init() {
        // 1. Temel Konfigürasyon
        let config = URLSessionConfiguration.default
        config.requestCachePolicy = .returnCacheDataElseLoad // Cache varsa kullan
        config.timeoutIntervalForRequest = 30 // Saniye
        
        // 2. Cache Kapasite Ayarları (20MB RAM, 100MB Disk)
        let cache = URLCache(
            memoryCapacity: 20 * 1024 * 1024,
            diskCapacity: 100 * 1024 * 1024,
            diskPath: "crypto_highway_alamofire_cache"
        )
        config.urlCache = cache
        
        // 3. Auth Interceptor (Firebase Token ekleyen sınıf)
        let interceptor = AuthInterceptor()
        
        // 4. Session Oluşturma
        self.session = Session(configuration: config, interceptor: interceptor)
    }
}
