//
//  RealTimeService.swift
//  CryptoHighway
//
//  Created by ChatGPT on 06.10.2025.
//

import Foundation
import Combine
import FirebaseAuth

// MARK: - Mesaj Modelleri

/// Sunucudan örnek: { "type": "onlineCount", "count": 1 }
private struct OnlineCountMessage: Decodable {
    let type: String
    let count: Int
}

// MARK: - Servis

public final class RealTimeService: NSObject {
    
    // MARK: - State
    
    public enum State: Equatable {
        case disconnected
        case connecting
        case connected
        case closing
        case failed(String)
    }
    
    // MARK: - Public publishers
    
    public let statePublisher = CurrentValueSubject<State, Never>(.disconnected)
    public let onlineCount = CurrentValueSubject<Int, Never>(0)
    public let errors = PassthroughSubject<Error, Never>()
    
    // MARK: - Config
    
    public struct Configuration {
        public var pingInterval: TimeInterval = 20          // 0 => ping kapalı
        public var autoReconnect: Bool = true
        public var maxReconnectDelay: TimeInterval = 30
        public var additionalHeaders: [String: String] = [:] // Bu endpoint için gerekmiyor
        public init() {}
    }
    
    // MARK: - Init
    
    private let tokenProvider: () async throws -> String
    private var config: Configuration
    private let workQueue = DispatchQueue(label: "realtime.service.queue")
    
    public init(
        config: Configuration = .init(),
        tokenProvider: @escaping () async throws -> String
    ) {
        self.config = config
        self.tokenProvider = tokenProvider
        super.init()
        session = URLSession(configuration: .default, delegate: self, delegateQueue: nil)
    }
    
    deinit { closeInternal(code: .normalClosure, reason: "deinit", userInitiated: true) }
    
    // MARK: - Private properties
    
    private var session: URLSession!
    private var task: URLSessionWebSocketTask?
    private var receiveTask: Task<Void, Never>?
    private var pingTask: Task<Void, Never>?
    private var reconnectTask: Task<Void, Never>?
    private var reconnectAttempt: Int = 0
    private var isUserInitiatedClose = false
    
    // MARK: - Public API
    
    public func connect() {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.isUserInitiatedClose = false
            self.connectInternal()
        }
    }
    
    public func disconnect() {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.isUserInitiatedClose = true
            self.closeInternal(code: .normalClosure, reason: "user-initiated", userInitiated: true)
        }
    }
    
    public func reconnect() {
        workQueue.async { [weak self] in
            guard let self else { return }
            // Önce kullanıcı kaynaklı kapat ki delegate tarafında auto-reconnect tetiklenmesin
            self.isUserInitiatedClose = true
            self.closeInternal(code: .goingAway, reason: "manual-reconnect", userInitiated: true)
            // Sonra bayrağı sıfırla ve bağlan
            self.isUserInitiatedClose = false
            self.connectInternal()
        }
    }
    
    // MARK: - Internal connect/close
    
    private func connectInternal() {
        guard task == nil else { return }
        statePublisher.send(.connecting)
        
        Task { [weak self] in
            guard let self else { return }
            do {
                let token = try await tokenProvider()
                guard let url = Self.makeURL(with: token) else { throw URLError(.badURL) }
                
                var request = URLRequest(url: url)
                request.timeoutInterval = 30
                for (k, v) in config.additionalHeaders {
                    request.setValue(v, forHTTPHeaderField: k)
                }
                
                workQueue.async { [weak self] in
                    guard let self else { return }
                    let t = self.session.webSocketTask(with: request)
                    self.task = t
                    t.resume()
                    self.startReceiveLoop()
                    self.startPing()
                    self.reconnectAttempt = 0
                }
            } catch {
                self.handleFailure(error)
            }
        }
    }
    
    private func closeInternal(code: URLSessionWebSocketTask.CloseCode,
                               reason: String?,
                               userInitiated: Bool) {
        statePublisher.send(.closing)
        
        stopPing()
        receiveTask?.cancel()
        reconnectTask?.cancel()
        
        let reasonData = reason?.data(using: .utf8)
        task?.cancel(with: code, reason: reasonData)   // ✔️ Doğru kapatma yöntemi
        task = nil
        
        // Kullanıcı kaynaklı kapatma ise direkt disconnected durumuna geç
        statePublisher.send(.disconnected)
    }
    
    // MARK: - URL helper
    
    private static func makeURL(with token: String) -> URL? {
        var comps = URLComponents()
        comps.scheme = "wss"
        comps.host = "api.cryptohighway.app"
        comps.queryItems = [URLQueryItem(name: "token", value: token)]
        return comps.url
    }
    
    // MARK: - Receive loop
    
    private func startReceiveLoop() {
        receiveTask?.cancel()
        receiveTask = Task { [weak self] in
            guard let self else { return }
            if case .connecting = self.statePublisher.value { self.statePublisher.send(.connected) }
            
            while !Task.isCancelled {
                do {
                    guard let t = self.task else { break }
                    let msg = try await t.receive()
                    switch msg {
                    case .string(let text): self.handleText(text)
                    case .data(let data):   self.handleData(data)
                    @unknown default: break
                    }
                } catch {
                    if (error as NSError).code == NSURLErrorCancelled { break }
                    self.handleFailure(error)
                    break
                }
            }
        }
    }
    
    private func handleText(_ text: String) {
        if let data = text.data(using: .utf8),
           let msg = try? JSONDecoder().decode(OnlineCountMessage.self, from: data),
           msg.type == "onlineCount" {
            onlineCount.send(msg.count)
        }
    }
    
    private func handleData(_ data: Data) {
        // Şimdilik binary beklemiyoruz; gerekirse genişletilir.
    }
    
    // MARK: - Ping
    
    private func startPing() {
        stopPing()
        guard config.pingInterval > 0 else { return }
        pingTask = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(self.config.pingInterval * 1_000_000_000))
                await self.sendPing()
            }
        }
    }
    
    private func stopPing() {
        pingTask?.cancel()
        pingTask = nil
    }
    
    private func sendPing() async {
        await withCheckedContinuation { cont in
            workQueue.async { [weak self] in
                guard let self, let t = self.task else { cont.resume(); return }
                t.sendPing { [weak self] error in
                    if let error { self?.handleFailure(error) }
                    cont.resume()
                }
            }
        }
    }
    
    // MARK: - Reconnect
    
    private func scheduleReconnect() {
        guard config.autoReconnect, !isUserInitiatedClose else { return }
        reconnectTask?.cancel()
        let delay = nextBackoff()
        reconnectTask = Task { [weak self] in
            guard let self else { return }
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            self.connectInternal()
        }
    }
    
    private func nextBackoff() -> TimeInterval {
        reconnectAttempt += 1
        let base: TimeInterval = 1.0
        return min(config.maxReconnectDelay, base * pow(2, Double(reconnectAttempt - 1)))
    }
    
    // MARK: - Failure handler
    
    private func handleFailure(_ error: Error) {
        errors.send(error)
        statePublisher.send(.failed(error.localizedDescription))
        task = nil
        stopPing()
        receiveTask?.cancel()
        scheduleReconnect()
    }
}

// MARK: - URLSessionWebSocketDelegate

extension RealTimeService: URLSessionWebSocketDelegate {
    public func urlSession(_ session: URLSession,
                           webSocketTask: URLSessionWebSocketTask,
                           didOpenWithProtocol protocol: String?) {
        statePublisher.send(.connected)
        reconnectAttempt = 0
    }
    
    public func urlSession(_ session: URLSession,
                           webSocketTask: URLSessionWebSocketTask,
                           didCloseWith closeCode: URLSessionWebSocketTask.CloseCode,
                           reason: Data?) {
        let r = reason.flatMap { String(data: $0, encoding: .utf8) } ?? ""
        if isUserInitiatedClose {
            // Zaten disconnect akışında kapattık; ekstra işlem yok
            statePublisher.send(.disconnected)
        } else {
            statePublisher.send(.failed("closed: \(closeCode.rawValue) \(r)"))
            scheduleReconnect()
        }
    }
}


final class RealTimeCenter {
    static let shared = RealTimeCenter()
    let service: RealTimeService
    private init() {
        self.service = RealTimeService(
            config: .init(),
            tokenProvider: {
                try await FirebaseAuthService.shared.getIdTokenAsync(forceRefresh: false)
            }
        )
    }
    func connect()   { service.connect() }
    func disconnect(){ service.disconnect() }
    func reconnect() { service.reconnect() }
}

extension FirebaseAuthService {
    /// Tüm patikalarda continuation'ı kesinlikle resume eder.
    func getIdTokenAsync(forceRefresh: Bool = false) async throws -> String {
        try await withCheckedThrowingContinuation { cont in
            guard let user = Auth.auth().currentUser else {
                cont.resume(throwing: URLError(.userAuthenticationRequired))
                return
            }
            user.getIDTokenForcingRefresh(forceRefresh) { token, error in
                if let token {
                    cont.resume(returning: token)
                } else {
                    cont.resume(throwing: error ?? URLError(.cannotLoadFromNetwork))
                }
            }
        }
    }
}
