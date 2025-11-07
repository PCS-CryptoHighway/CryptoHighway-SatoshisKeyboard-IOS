//
//  PositionsRepository.swift
//  CryptoHighway
//
//  Created by AI Assistant on 7.11.2025.
//

import Combine
import Foundation

final class PositionsRepository {
    static let shared = PositionsRepository()
    private init() {}
    
    // MARK: - Cache Structure
    private struct PositionsCacheKey: Hashable {
        let status: String  // "OPEN", "CLOSED"
        let mode: String    // "CRYPTO_MARKET"
        
        static func make(status: String?, mode: String?) -> Self {
            PositionsCacheKey(
                status: status ?? "ALL",
                mode: mode ?? "CRYPTO_MARKET"
            )
        }
    }
    
    private struct CachedPositions {
        let positions: [Position]
        let expiry: Date
        let cursor: String?
        var isExpired: Bool { Date() >= expiry }
    }
    
    // MARK: - Cache Storage
    private var cache: [PositionsCacheKey: CachedPositions] = [:]
    private let ttl: TimeInterval = 30 // 30 saniye (positions sık değişir)
    private let queue = DispatchQueue(label: "PositionsRepository.CacheQueue", qos: .userInitiated)
    
    // MARK: - Fetch Positions (with cache)
    func fetchPositions(
        bearerToken: String,
        status: String?,
        mode: String?,
        limit: Int,
        cursor: String?,
        forceRefresh: Bool = false
    ) -> AnyPublisher<(positions: [Position], cursor: String?), APIError> {
        
        let cacheKey = PositionsCacheKey.make(status: status, mode: mode)
        
        // İlk sayfa için cache kontrol et
        if cursor == nil, !forceRefresh {
            if let cached = queue.sync(execute: { cache[cacheKey] }),
               !cached.isExpired {
//                print("📦 [PositionsRepo] Cache HIT for \(status ?? "ALL")")
                return Just((cached.positions, cached.cursor))
                    .setFailureType(to: APIError.self)
                    .eraseToAnyPublisher()
            }
        }
        
//        print("🌐 [PositionsRepo] Network fetch for \(status ?? "ALL")")
        
        // Network request
        return PositionsService.shared.getPositions(
            bearerToken: bearerToken,
            limit: limit,
            cursor: cursor,
            status: status,
            mode: mode
        )
        .map { response in
            (positions: response.data, cursor: response.cursor)
        }
        .handleEvents(receiveOutput: { [weak self] result in
            guard let self else { return }
            
            // İlk sayfa için cache'le
            if cursor == nil {
                self.queue.async {
                    self.cache[cacheKey] = CachedPositions(
                        positions: result.positions,
                        expiry: Date().addingTimeInterval(self.ttl),
                        cursor: result.cursor
                    )
                }
            }
        })
        .eraseToAnyPublisher()
    }
    
    // MARK: - Cache Management
    func invalidate(status: String?, mode: String?) {
        let key = PositionsCacheKey.make(status: status, mode: mode)
        queue.async {
            self.cache.removeValue(forKey: key)
        }
    }
    
    func invalidateAll() {
        queue.async {
            self.cache.removeAll()
        }
    }
    
    // Position kapatıldığında veya oluşturulduğunda cache'i invalidate et
    func invalidateOnMutation() {
        // OPEN ve CLOSED cache'lerini temizle
        invalidate(status: "OPEN", mode: "CRYPTO_MARKET")
        invalidate(status: "CLOSED", mode: "CRYPTO_MARKET")
    }
}

