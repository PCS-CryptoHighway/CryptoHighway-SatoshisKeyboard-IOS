//
//  OrdersRepository.swift
//  CryptoHighway
//
//  Created by AI Assistant on 7.11.2025.
//

import Combine
import Foundation

final class OrdersRepository {
    static let shared = OrdersRepository()
    private init() {}
    
    // MARK: - Cache Structure
    private struct OrdersCacheKey: Hashable {
        let status: String  // "PENDING", "FILLED", "CANCELLED"
        
        static func make(status: String?) -> Self {
            OrdersCacheKey(status: status ?? "ALL")
        }
    }
    
    private struct CachedOrders {
        let orders: [Order]
        let expiry: Date
        let cursor: String?
        var isExpired: Bool { Date() >= expiry }
    }
    
    // MARK: - Cache Storage
    private var cache: [OrdersCacheKey: CachedOrders] = [:]
    private let ttl: TimeInterval = 30 // 30 saniye
    private let queue = DispatchQueue(label: "OrdersRepository.CacheQueue", qos: .userInitiated)
    
    // MARK: - Fetch Orders (with cache)
    func fetchOrders(
        bearerToken: String,
        status: String?,
        limit: Int,
        cursor: String?,
        forceRefresh: Bool = false
    ) -> AnyPublisher<(orders: [Order], cursor: String?), APIError> {
        
        let cacheKey = OrdersCacheKey.make(status: status)
        
        // İlk sayfa için cache kontrol et
        if cursor == nil, !forceRefresh {
            if let cached = queue.sync(execute: { cache[cacheKey] }),
               !cached.isExpired {
//                print("📦 [OrdersRepo] Cache HIT for \(status ?? "ALL")")
                return Just((cached.orders, cached.cursor))
                    .setFailureType(to: APIError.self)
                    .eraseToAnyPublisher()
            }
        }
        
//        print("🌐 [OrdersRepo] Network fetch for \(status ?? "ALL")")
        
        // Network request
        return OrderService.shared.getOrders(
            bearerToken: bearerToken,
            limit: limit,
            cursor: cursor,
            status: status
        )
        .map { response in
            (orders: response.data, cursor: response.cursor)
        }
        .handleEvents(receiveOutput: { [weak self] result in
            guard let self else { return }
            
            // İlk sayfa için cache'le
            if cursor == nil {
                self.queue.async {
                    self.cache[cacheKey] = CachedOrders(
                        orders: result.orders,
                        expiry: Date().addingTimeInterval(self.ttl),
                        cursor: result.cursor
                    )
                }
            }
        })
        .eraseToAnyPublisher()
    }
    
    // MARK: - Cache Management
    func invalidate(status: String?) {
        let key = OrdersCacheKey.make(status: status)
        queue.async {
            self.cache.removeValue(forKey: key)
        }
    }
    
    func invalidateAll() {
        queue.async {
            self.cache.removeAll()
        }
    }
    
    // Order oluşturulduğunda veya iptal edildiğinde cache'i invalidate et
    func invalidateOnMutation() {
        invalidate(status: "PENDING")
        invalidate(status: "FILLED")
        invalidate(status: "CANCELLED")
    }
}

