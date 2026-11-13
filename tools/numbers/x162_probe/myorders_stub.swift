// X162 iniş 2 · MyOrders probe — gerçek `MyOrdersViewModel.swift`in istediği servis/model (sahte ağdan).
import Combine
import Foundation

struct MarketOrder { let id: String; var isOpen: Bool { true } }
struct EmirlerYaniti { let data: [MarketOrder] }
enum X162Ses { case dismiss }
enum X162Dokunus { case light }

final class MarketPlaceService {
    static let shared = MarketPlaceService()
    func getMyOrders(bearerToken: String) -> AnyPublisher<EmirlerYaniti, APIError> { SahteAg.o.iste("liste") }
    func cancelOrder(bearerToken: String, orderId: String) -> AnyPublisher<Bool, APIError> { SahteAg.o.iste("iptal") }
}

@MainActor
final class PulseLedger {
    static let shared = PulseLedger()
    func setOpenOrders(_ n: Int) {}
}

final class SFXManager {
    static let shared = SFXManager()
    func playEnhanced(_ s: X162Ses, haptic: X162Dokunus) {}
}
