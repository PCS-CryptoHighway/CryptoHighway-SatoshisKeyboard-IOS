// X162 StoreItems probe — gerçek `StoreItemsViewModel.swift`in OKUMA yarısı (dosyanın «MARK: - Mutations»
// başlığına kadar olan metni, değiştirilmeden + `dedup`) bu sahte depoyla derlenir.
import Combine
import Foundation

struct StoreItem { let id: String }
struct BidStoreItem { let id: String }
struct UserStoreItem { let id: String }
struct UserStoreBids { let id: String }
struct MarketBuyResult { let id: String }
struct Sayfa<T> { let items: [T]; let nextCursor: String? }

final class StoreItemsRepository {
    static let shared = StoreItemsRepository()
    struct QueryKey: Hashable { let searchText: String?; let sort: String?; let gameId: String? }
    private func s<T>(_ ad: String) -> AnyPublisher<Sayfa<T>, Error> { SahteAg.o.iste(ad, Sayfa<T>.self, Error.self) }
    func fetchUserStoreBidsFirstPage(userId: String, limit: Int, forceRefresh: Bool) -> AnyPublisher<Sayfa<UserStoreBids>, Error> { s("storeBids") }
    func fetchUserStoreBidsNextPage(userId: String, limit: Int) -> AnyPublisher<Sayfa<UserStoreBids>, Error> { s("storeBids+") }
    func fetchUserStoreItemsBidsFirstPage(userId: String, limit: Int, forceRefresh: Bool) -> AnyPublisher<Sayfa<BidStoreItem>, Error> { s("itemsBids") }
    func fetchUserStoreItemsBidsNextPage(userId: String, limit: Int) -> AnyPublisher<Sayfa<BidStoreItem>, Error> { s("itemsBids+") }
    func fetchUserStoreItemsFirstPage(userId: String, limit: Int, forceRefresh: Bool) -> AnyPublisher<Sayfa<UserStoreItem>, Error> { s("userItems") }
    func fetchUserStoreItemsNextPage(userId: String, limit: Int) -> AnyPublisher<Sayfa<UserStoreItem>, Error> { s("userItems+") }
    func fetchStoreItemsFirstPage(limit: Int, key: QueryKey, forceRefresh: Bool) -> AnyPublisher<Sayfa<StoreItem>, Error> { s("items:\(key.searchText ?? "-")") }
    func fetchStoreItemsNextPage(limit: Int, key: QueryKey) -> AnyPublisher<Sayfa<StoreItem>, Error> { s("items+") }
    func fetchUserBidsFirstPage(userId: String, limit: Int, forceRefresh: Bool) -> AnyPublisher<Sayfa<BidStoreItem>, Error> { s("bids") }
    func fetchUserBidsNextPage(userId: String, limit: Int) -> AnyPublisher<Sayfa<BidStoreItem>, Error> { s("bids+") }
    func invalidateUserStoreBids(for: String) {}
    func invalidateUserItemsBids(for: String) {}
    func invalidateUserItems(for: String) {}
    func invalidateItems(for: QueryKey) {}
    func invalidateBids(for: String) {}
}
