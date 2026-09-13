import Combine
// CryptoHighway/Service/Repository/UserRepository.swift
import Foundation

final class UserRepository {
    static let shared = UserRepository()
    private init() {}

    private struct Cached<Value> {
        let value: Value
        let expiry: Date
        var isExpired: Bool { Date() >= expiry }
    }

    // TTL'ler
    private let walletTTL: TimeInterval = 30
    private let itemsTTL: TimeInterval = 60 * 5
    private let notificationsTTL: TimeInterval = 60 * 10

    // In-memory Cache
    private var walletCache: [String: Cached<UserWallet>] = [:]
    private var itemsCache: [String: Cached<[UserItem]>] = [:]
    private var notificationsCache: [String: Cached<[NotificationsData]>] = [:]

    // Thread-safety için hafif bir sıra
    private let queue = DispatchQueue(
        label: "UserRepository.CacheQueue",
        qos: .userInitiated
    )

    // MARK: - Public API

    // MARK: Fetch User Wallet
    func fetchUserWallet(userId: String, forceRefresh: Bool = false)
        -> AnyPublisher<UserWallet, Error>
    {
        let cached: Cached<UserWallet>? = queue.sync { walletCache[userId] }

        let network = SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                UserService.shared.getUserWallet(
                    userId: userId,
                    bearerToken: token
                )
                .map(\.data)
                .mapError { $0 as Error }
            }
            .handleEvents(receiveOutput: { [weak self] wallet in
                guard let self else { return }
                self.queue.async {
                    self.walletCache[userId] = Cached(
                        value: wallet,
                        expiry: Date().addingTimeInterval(self.walletTTL)
                    )
                }
            })

        if let cached {
            if !cached.isExpired && !forceRefresh {
                return Just(cached.value)
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }

            return Just(cached.value)
                .setFailureType(to: Error.self)
                .append(network)
                .eraseToAnyPublisher()
        }

        return network.eraseToAnyPublisher()
    }

    // MARK: Fetch User Items (first page: limit=20, cursor=nil)
    /// TEK KALEMİ KODUYLA getirir — sayfa sınırından BAĞIMSIZ.
    ///
    /// 🔴 NİYE AYRI YOL: `fetchUserItemsFirstPage` envanterin ilk sayfasını
    ///    çeker ve çağıran içinde arar. Sayfa `createdAt DESC` sıralı; GOLD
    ///    her hesabın EN ESKİ satırlarından biri ⇒ 100'den çok satırı olan
    ///    oyuncuda ilk sayfada YOKTUR ve üst şerit "-" gösterirdi
    ///    (`karne/probe/myorders.png`: şeritte "-", gövdede 1,045,368).
    ///    Kanıt: sunucu tarafında tests/item/gold-cipi-nobeti.test.ts (5/5).
    ///
    /// ⚠ LİSTE ÖNBELLEĞİNE DOKUNMAZ: tek satırlık cevap tüm envanterin
    ///   yerine geçseydi, envanter ekranı tek kaleme düşerdi.
    func fetchUserItemByCode(
        userId: String,
        itemCode: String
    ) -> AnyPublisher<UserItem?, Error> {
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                UserService.shared.getUserItems(
                    userId: userId,
                    bearerToken: token,
                    limit: 1,
                    cursor: nil,
                    itemCode: itemCode
                )
                .map { $0.data.first { $0.itemCode == itemCode } }
                .mapError { $0 as Error }
            }
            .eraseToAnyPublisher()
    }

    func fetchUserItemsFirstPage(
        userId: String,
        itemId: String? = nil,
        limit: Int = 20,
        forceRefresh: Bool = false
    ) -> AnyPublisher<[UserItem], Error> {
        if itemId == nil, !forceRefresh,
            let cached = queue.sync(execute: { itemsCache[userId] }),
            !cached.isExpired
        {
            return Just(cached.value).setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        return SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                UserService.shared.getUserItems(
                    userId: userId,
                    itemId: itemId,
                    bearerToken: token,
                    limit: limit,
                    cursor: nil
                )
                .map(\.data)
                .mapError { $0 as Error }
            }
            .handleEvents(receiveOutput: { [weak self] items in
                guard let self = self else { return }
                if itemId == nil {
                    self.queue.async {
                        self.itemsCache[userId] = Cached(
                            value: items,
                            expiry: Date().addingTimeInterval(self.itemsTTL)
                        )
                    }
                }
            })
            .eraseToAnyPublisher()
    }

    func fetchUserNotificationsFirstPage(
        userId: String,
        limit: Int = 20,
        forceRefresh: Bool = false
    ) -> AnyPublisher<[NotificationsData], Error> {
        if !forceRefresh,
            let cached = queue.sync(execute: { notificationsCache[userId] }),
            !cached.isExpired
        {
            return Just(cached.value).setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }

        return SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                UserService.shared.getUserNotifications(
                    userId: userId,
                    bearerToken: token,
                    limit: limit,
                    cursor: nil
                )
                .map(\.data)
                .mapError { $0 as Error }
            }
            .handleEvents(receiveOutput: { [weak self] items in
                guard let self = self else { return }
                self.queue.async {
                    self.notificationsCache[userId] = Cached(
                        value: items,
                        expiry: Date().addingTimeInterval(self.notificationsTTL)
                    )
                }
            })
            .eraseToAnyPublisher()

    }

    //MARK: Fetch Unread Count
    func fetchUnreadNotificationCount(userId: String) -> AnyPublisher<
        Int, Error
    > {
        return SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                UserService.shared.getUnreadNotificationCount(
                    userId: userId,
                    bearerToken: token
                )
                .map(\.data.count)
                .mapError { $0 as Error }
            }
            .eraseToAnyPublisher()
    }

    // MARK: Read All Notifications
    func readAllUserNotifications(userId: String) -> AnyPublisher<Bool, Error> {
        return SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                UserService.shared.readAllUserNotification(
                    userId: userId,
                    bearerToken: token
                )
                .map(\.success)
                .mapError { $0 as Error }
            }
            .handleEvents(receiveOutput: { [weak self] success in
                if success {
                    self?.queue.async {
                        self?.notificationsCache.removeValue(forKey: userId)
                    }
                }
            })
            .eraseToAnyPublisher()
    }

    // MARK: Read Single Notification
    func readUserNotification(userId: String, notificationId: String)
        -> AnyPublisher<Bool, Error>
    {
        return SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                UserService.shared.readUserNotification(
                    userId: userId,
                    id: notificationId,
                    bearerToken: token
                )
                .map(\.success)
                .mapError { $0 as Error }
            }
            .handleEvents(receiveOutput: { [weak self] success in
                // Invalidate cache to force a refresh on next list view
                if success {
                    self?.queue.async {
                        self?.notificationsCache.removeValue(forKey: userId)
                    }
                }
            })
            .eraseToAnyPublisher()
    }

    // MARK: - Invalidation

    func invalidateAll() {
        queue.async {
            self.walletCache.removeAll()
            self.itemsCache.removeAll()
            self.notificationsCache.removeAll()
        }
    }

    func invalidateUser(userId: String) {
        queue.async {
            self.walletCache.removeValue(forKey: userId)
            self.itemsCache.removeValue(forKey: userId)
            self.notificationsCache.removeValue(forKey: userId)
        }
    }
}
