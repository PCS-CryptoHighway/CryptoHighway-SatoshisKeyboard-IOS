//
//  AvatarRepository.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.12.2025.
//

import Combine
import Foundation

final class AvatarRepository {
    static let shared = AvatarRepository()
    private init() {}

    // Sayfalama olmadığı için Cursor yerine sadece veriyi tutan yapı
    private struct CachedAvatars<Value> {
        let value: Value
        let expiry: Date
        var isExpired: Bool { Date() >= expiry }
    }

    private let ttl: TimeInterval = 60 * 60 // Avatarlar sık değişmez, 1 saat verdim
    
    private let queue = DispatchQueue(
        label: "AvatarRepository.CacheQueue",
        qos: .userInitiated
    )

    // Key: "kind" (Örn: "robot", "human"), Value: Cache verisi
    private var cache: [String: CachedAvatars<[AvatarData]>] = [:]
    
    // Aynı tür için üst üste istek atılmasını önlemek için
    private var activeFetches: Set<String> = []

    func fetchAvatars(kind: String, forceRefresh: Bool = false) -> AnyPublisher<[AvatarData], Error> {
        
        // 1. Cache Kontrolü
        if !forceRefresh,
           let c = queue.sync(execute: { cache[kind] }),
           !c.isExpired {
            return Just(c.value)
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        // 2. Halihazırda bu 'kind' için istek var mı kontrolü (Basit debounce)
        // Eğer o an fetch ediliyorsa bile eski cache varsa onu dönebiliriz ya da
        // akışı bekletebiliriz. Basitlik adına burada cache varsa dönüyoruz, yoksa devam ediyoruz.
        let isFetching = queue.sync { activeFetches.contains(kind) }
        
        // Eğer şu an çekiliyorsa ve elimizde cache varsa (expired olsa bile) geçici olarak onu dönebiliriz
        // veya isteğin bitmesini bekleyebiliriz. Ancak Combine yapısında yeni bir publisher başlatmak daha temiz.
        if isFetching {
             // (Opsiyonel: Burada logic eklenebilir, şimdilik akışına bırakıyoruz)
        }

        queue.sync { _ = activeFetches.insert(kind) }

        // 3. Servis İsteği (Authentication gerekmediği için token flatMap'i yok)
        return AvatarService.shared.getAvatar(kind: kind)
            .mapError { $0 as Error }
            .map { resp -> [AvatarData] in
                resp.data
            }
            .handleEvents(
                receiveOutput: { [weak self] items in
                    guard let self = self else { return }
                    self.queue.async {
                        // Cache'e kaydet
                        self.cache[kind] = CachedAvatars(
                            value: items,
                            expiry: Date().addingTimeInterval(self.ttl)
                        )
                    }
                },
                receiveCompletion: { [weak self] _ in
                    self?.queue.async {
                        _ = self?.activeFetches.remove(kind)
                    }
                }
            )
            .eraseToAnyPublisher()
    }

    /// Tüm cache'i temizler.
    func invalidate() {
        queue.async {
            self.cache.removeAll()
        }
    }
    
    /// Belirli bir türün cache'ini temizler.
    func invalidate(kind: String) {
        queue.async {
            self.cache[kind] = nil
        }
    }
}
