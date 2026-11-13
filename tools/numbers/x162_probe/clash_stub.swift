// X162 Clash probe — gerçek `ClashViewModel.swift` + gerçek modeller (`ClashService.swift`in sınıftan önceki
// metni, değiştirilmeden) bu sahte servis ve WS dürtüsüyle derlenir.
import Combine
import Foundation

public struct ClashChange: Equatable {
    public let clashId: String
    public let reason: String
    public let turn: Int
    public let status: String
}

final class RealTimeCenter {
    static let shared = RealTimeCenter()
    let clashChanges = PassthroughSubject<ClashChange, Never>()
}

final class ClashService {
    static let shared = ClashService()
    func cards(bearerToken: String) -> AnyPublisher<[ClashCard], APIError> { SahteAg.o.iste("katalog") }
    func list(bearerToken: String) -> AnyPublisher<[ClashOzet], APIError> { SahteAg.o.iste("liste") }
    func view(id: String, bearerToken: String) -> AnyPublisher<ClashView, APIError> { SahteAg.o.iste("gorunum:\(id)") }
    func queueState(bearerToken: String) -> AnyPublisher<ClashQueueState, APIError> { SahteAg.o.iste("kuyruk") }
    func joinQueue(bearerToken: String) -> AnyPublisher<Bool, APIError> { SahteAg.o.iste("katil") }
    func leaveQueue(bearerToken: String) -> AnyPublisher<Bool, APIError> { SahteAg.o.iste("ayril") }
    func ladder(bearerToken: String) -> AnyPublisher<[ClashLadderRow], APIError> { SahteAg.o.iste("merdiven") }
    func submitTurn(id: String, moves: [ClashMove], bearerToken: String) -> AnyPublisher<ClashTurnResult.Sonuc, APIError> { SahteAg.o.iste("teslim") }
    func raise(id: String, bearerToken: String) -> AnyPublisher<Bool, APIError> { SahteAg.o.iste("yukselt") }
    func retreat(id: String, bearerToken: String) -> AnyPublisher<Bool, APIError> { SahteAg.o.iste("cekil") }
}
