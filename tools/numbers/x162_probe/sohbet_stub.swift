// X162 sohbet probe — gerçek `DmInboxViewModel` · `ChatViewModel` · `DirectMessageViewModel` + gerçek DM modelleri
// (`DmThreadsService.swift`in sınıftan önceki metni) bu sahte WS/servisle derlenir.
import Combine
import Foundation

public struct ChatMessage: Identifiable, Equatable {
    public let id: String
    public let channel: String
    public let senderId: String
    public let senderUsername: String?
    public let body: String
    public let createdAt: String
}

public struct ChatSendResult: Equatable {
    public let ok: Bool
    public let code: String?
    public let message: String?
    public let bitis: String?
}

final class SahteWS {
    enum State: Equatable { case disconnected, connecting, connected, closing, failed(String) }
    let statePublisher = CurrentValueSubject<State, Never>(.connected)
}

final class RealTimeCenter {
    static let shared = RealTimeCenter()
    let service = SahteWS()
    let chatMessages = PassthroughSubject<ChatMessage, Never>()
    let chatHistory = PassthroughSubject<(String, [ChatMessage]), Never>()
    let chatSendResults = PassthroughSubject<ChatSendResult, Never>()
    func chatSubscribe(channels: [String], dmPeers: [String]? = nil) {}
    func chatUnsubscribe(channels: [String], dmPeers: [String]? = nil) {}
    func chatSend(channel: String, body: String, roomId: String? = nil, peerId: String? = nil) {}
    func chatRequestHistory(channel: String, limit: Int = 50, roomId: String? = nil, peerId: String? = nil) {}
}

struct ModerationOkResponse: Decodable { let data: Sonuc; struct Sonuc: Decodable { let ok: Bool? } }

final class ChatModerationService {
    static let shared = ChatModerationService()
    func block(userId: String, bearerToken: String) -> AnyPublisher<ModerationOkResponse, APIError> { SahteAg.o.iste("engelle") }
    func report(messageId: String, reason: String, bearerToken: String) -> AnyPublisher<ModerationOkResponse, APIError> { SahteAg.o.iste("bildir") }
}

final class DmThreadsService {
    static let shared = DmThreadsService()
    func list(bearerToken: String) -> AnyPublisher<DmThreadsResponse, APIError> { SahteAg.o.iste("kutu") }
    func markRead(peerId: String, bearerToken: String) -> AnyPublisher<MarkReadResponse, APIError> { SahteAg.o.iste("okundu") }
}

enum AppLocale {
    static func t(_ k: String) -> String { k }
}
