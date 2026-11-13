// X162 iniş 2 · Friends probe — gerçek `FriendsViewModel.swift`in istediği depo/servis/model (sahte ağdan).
import Combine
import Foundation

struct Friend { let id: String }
struct ArkadasSayfasi { let items: [Friend]; let nextCursor: String? }
struct IstekCevabi { struct Veri { let id: String }; let data: Veri }
enum AppLocale { static func t(_ k: String) -> String { k } }

final class FriendsRepository {
    static let shared = FriendsRepository()
    enum FriendsRepositoryError: Error { case noMorePages }
    func fetchFirstPage(limit: Int, forceRefresh: Bool) -> AnyPublisher<ArkadasSayfasi, Error> { SahteAg.o.iste("arkadas") }
    func fetchFirstRequestsPage(limit: Int, forceRefresh: Bool) -> AnyPublisher<ArkadasSayfasi, Error> { SahteAg.o.iste("istek") }
    func fetchNextPage(limit: Int) -> AnyPublisher<ArkadasSayfasi, Error> { SahteAg.o.iste("arkadas+") }
    func fetchNextRequestsPage(limit: Int) -> AnyPublisher<ArkadasSayfasi, Error> { SahteAg.o.iste("istek+") }
    func invalidate() {}
}

final class FriendsService {
    static let shared = FriendsService()
    func acceptFriendRequest(id: String, bearerToken: String) -> AnyPublisher<IstekCevabi, APIError> { SahteAg.o.iste("kabul") }
    func rejectFriendRequest(id: String, bearerToken: String) -> AnyPublisher<IstekCevabi, APIError> { SahteAg.o.iste("ret") }
    func sendFriendRequest(username: String, bearerToken: String) -> AnyPublisher<IstekCevabi, APIError> { SahteAg.o.iste("gonder") }
}
