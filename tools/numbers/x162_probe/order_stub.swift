// X162 Order probe — gerçek `OrderViewModel.swift`in istediği servis/depo/model (sahte ağdan).
import Combine
import Foundation

extension Notification.Name { static let gameActionPerformed = Notification.Name("x162.gameActionPerformed") }

struct Order { let id: String }
struct SiparisSayfasi { let orders: [Order]; let cursor: String? }

final class OrdersRepository {
    static let shared = OrdersRepository()
    func fetchOrders(bearerToken: String, status: String?, mode: String?, limit: Int, cursor: String?,
                     forceRefresh: Bool) -> AnyPublisher<SiparisSayfasi, APIError> {
        SahteAg.o.iste("liste:\(status ?? "-")", SiparisSayfasi.self, APIError.self)
    }
    func invalidateOnMutation() {}
}

final class OrderService {
    static let shared = OrderService()
    func createOrder(symbol: String, side: String, type: String, mode: String, baseEnergy: String, price: String?,
                     bearerToken: String) -> AnyPublisher<Bool, APIError> { SahteAg.o.iste("olustur") }
    func cancelOrders(id: String, bearerToken: String) -> AnyPublisher<Bool, APIError> { SahteAg.o.iste("iptal") }
    func editOrder(id: String, takeProfitPrice: String?, stopLossPrice: String?, bearerToken: String)
        -> AnyPublisher<Bool, APIError> { SahteAg.o.iste("duzenle") }
}
