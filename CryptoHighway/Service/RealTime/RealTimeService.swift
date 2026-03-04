//
//  RealTimeService.swift
//  CryptoHighway
//
//  Created by ChatGPT on 06.10.2025.
//  Revised: Presence subscribe + onlineCount payload envelope + pnlUpdate handling
//

import Combine
import FirebaseAuth
import Foundation
import Network

// MARK: - Outgoing Subscribe Models

private enum Topic: String, Codable {
    case presence
    case pnl
    case positions
    case equity
}

private struct SubscribePayload: Codable {
    let topics: [Topic]
    let positionIds: [String]?  // presence için nil, pnl/positions için [] (backend semantiğine göre)
}

private struct SubscribeMessage: Codable {
    var type: String = "subscribe"
    let payload: SubscribePayload
}

// MARK: - Incoming Envelopes

private struct EnvelopePeek: Decodable {
    let type: String
}

// onlineCount { type, payload: { count } }
private struct OnlineCountEnvelope: Decodable {
    let type: String  // "onlineCount"
    let payload: OnlineCountPayload
}
private struct OnlineCountPayload: Decodable {
    let count: Int
}

// subscribed { type, payload: { topics: ["presence"] } }
private struct SubscribedEnvelope: Decodable {
    let type: String  // "subscribed"
    let payload: SubscribedPayload
}
private struct SubscribedPayload: Decodable {
    let topics: [String]
}

// pnlUpdate { type, payload: { positionId, userId, pnl: "3653.02" } }
public struct PnlUpdate: Equatable {
    public let positionId: String
    public let userId: String
    public let pnl: Decimal
}
private struct PnlUpdateEnvelope: Decodable {
    let type: String  // "pnlUpdate"
    let payload: PnlUpdatePayload
}
private struct PnlUpdatePayload: Decodable {
    let positionId: String
    let userId: String
    let pnl: String
    var pnlDecimal: Decimal {
        Decimal(string: pnl, locale: Locale(identifier: "en_US_POSIX")) ?? .zero
    }
}

//MARK: Equity Update Models
public struct EquityUpdate: Equatable {
    public let userId: String
    public let balance: Decimal
    public let reserved: Decimal
    public let margin: Decimal
    public let unrealizedPnl: Decimal
    public let projected: Decimal
}

private struct EquityUpdateEnvelope: Decodable {
    let type: String
    let payload: EquityUpdatePayload
}

private struct EquityUpdatePayload: Decodable {
    let userId: String
    let balanceUsd: String
    let reservedUsd: String
    let marginUsd: String
    let unrealizedPnlUsd: String
    let projectedUsd: String

    // String -> Decimal Dönüştürücü Helper
    func toDomain() -> EquityUpdate {
        let locale = Locale(identifier: "en_US_POSIX")
        return EquityUpdate(
            userId: userId,
            balance: Decimal(string: balanceUsd, locale: locale) ?? .zero,
            reserved: Decimal(string: reservedUsd, locale: locale) ?? .zero,
            margin: Decimal(string: marginUsd, locale: locale) ?? .zero,
            unrealizedPnl: Decimal(string: unrealizedPnlUsd, locale: locale)
                ?? .zero,
            projected: Decimal(string: projectedUsd, locale: locale) ?? .zero
        )
    }
}

// MARK: - Service

public final class RealTimeService: NSObject {

    // MARK: State

    public enum State: Equatable {
        case disconnected
        case connecting
        case connected
        case closing
        case failed(String)
    }

    // MARK: Publishers

    public let statePublisher = CurrentValueSubject<State, Never>(.disconnected)
    public let onlineCount = CurrentValueSubject<Int, Never>(0)
    public let errors = PassthroughSubject<Error, Never>()
    public let pnlUpdates = PassthroughSubject<PnlUpdate, Never>()
    public let latestPnlByPosition = CurrentValueSubject<
        [String: Decimal], Never
    >([:])
    public let equityUpdates = PassthroughSubject<EquityUpdate, Never>()

    // MARK: Config

    public struct Configuration {
        public var pingInterval: TimeInterval = 20
        public var autoReconnect: Bool = true
        public var maxReconnectDelay: TimeInterval = 30
        public var maxReconnectAttempts: Int? = nil
        public var additionalHeaders: [String: String] = [:]
        public init() {}
    }

    // MARK: Init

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
        session = URLSession(
            configuration: .default,
            delegate: self,
            delegateQueue: nil
        )
    }

    deinit {
        closeInternal(
            code: .normalClosure,
            reason: "deinit",
            userInitiated: true
        )
    }

    // MARK: Private

    private var session: URLSession!
    private var task: URLSessionWebSocketTask?
    private var receiveTask: Task<Void, Never>?
    private var pingTask: Task<Void, Never>?
    private var reconnectTask: Task<Void, Never>?
    private var reconnectAttempt: Int = 0
    private var isUserInitiatedClose = false

    /// İnternet bağlantısı durumu için Combine subscription
    private var networkCancellable: AnyCancellable?
    /// İnternet kesilmeden önceki bağlantı durumu (geri geldiğinde reconnect için)
    private var wasConnectedBeforeNetworkLoss = false

    // reconnect sonrası tekrar kurulacak “niyet”ler
    private var desiredPresence: Bool = false
    private var desiredPnlPositionIds: [String] = []

    // MARK: Public API

    public func connect() {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.isUserInitiatedClose = false
            self.startNetworkObserver()
            self.connectInternal()
        }
    }

    public func disconnect() {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.isUserInitiatedClose = true
            self.stopNetworkObserver()
            self.closeInternal(
                code: .normalClosure,
                reason: "user-initiated",
                userInitiated: true
            )
        }
    }

    public func reconnect() {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.isUserInitiatedClose = true
            self.closeInternal(
                code: .goingAway,
                reason: "manual-reconnect",
                userInitiated: true
            )
            self.isUserInitiatedClose = false
            self.connectInternal()
        }
    }

    // MARK: Subscriptions

    public func subscribePresence() {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.desiredPresence = true
            self.sendSubscribe(topics: [.presence], positionIds: nil)
        }
    }

    public func subscribePnl(positionIds: [String]) {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.desiredPnlPositionIds = positionIds
            self.sendSubscribe(
                topics: [.pnl, .positions],
                positionIds: positionIds
            )
        }
    }

    public func updatePnlPositions(_ ids: [String]) {
        workQueue.async { [weak self] in
            guard let self = self else { return }
            // Bağlantı varsa ve aktifse gönder
            guard self.task != nil,
                self.statePublisher.value == .connected
            else {
                return
            }
            self.subscribePnl(positionIds: ids)
        }
    }

    private var desiredEquity: Bool = false

    public func subscribeEquity() {
        workQueue.async { [weak self] in
            guard let self else { return }
            self.desiredEquity = true
            // Position ID gerekmez, sadece topic gönderiyoruz
            self.sendSubscribe(topics: [.equity], positionIds: nil)
        }
    }

    // MARK: Connect/Close internals

    private func connectInternal() {
        // İnternet yoksa bağlanmaya çalışma
        guard NetworkMonitor.shared.isConnected else {
            print("[RealTimeService] No internet connection, skipping connect")
            return
        }
        guard task == nil else { return }
        statePublisher.send(.connecting)

        Task { [weak self] in
            guard let self else { return }
            do {
                let token = try await tokenProvider()
                guard let url = Self.makeURL(with: token) else {
                    throw URLError(.badURL)
                }

                var request = URLRequest(url: url)
                request.timeoutInterval = 30
                for (k, v) in config.additionalHeaders {
                    request.setValue(v, forHTTPHeaderField: k)
                }

                self.workQueue.async { [weak self] in
                    guard let self else { return }
                    let t = self.session.webSocketTask(with: request)
                    self.task = t
                    t.resume()
                    self.startReceiveLoop()
                    self.startPing()
                    self.reconnectAttempt = 0
                    self.subscribeDesired()
                }
            } catch {
                self.handleFailure(error)
            }
        }
    }

    private func closeInternal(
        code: URLSessionWebSocketTask.CloseCode,
        reason: String?,
        userInitiated: Bool
    ) {
        statePublisher.send(.closing)
        stopPing()
        receiveTask?.cancel()
        reconnectTask?.cancel()

        let reasonData = reason?.data(using: .utf8)
        task?.cancel(with: code, reason: reasonData)
        task = nil

        statePublisher.send(.disconnected)
    }

    // MARK: URL helper

    private static func makeURL(with token: String) -> URL? {
        var comps = URLComponents()
        comps.scheme = "wss"
        comps.host = "api.cryptohighway.app"
        comps.queryItems = [URLQueryItem(name: "token", value: token)]
        return comps.url
    }

    // MARK: Subscribe helpers

    private func subscribeDesired() {
        if desiredPresence {
            sendSubscribe(topics: [.presence], positionIds: nil)
        }
        if desiredEquity {
            sendSubscribe(topics: [.equity], positionIds: nil)
        }
        // pnl/positions için boş array’i de iletir (backend semantiğine göre)
        sendSubscribe(
            topics: [.pnl, .positions],
            positionIds: desiredPnlPositionIds
        )
    }

    private func sendSubscribe(topics: [Topic], positionIds: [String]?) {
        guard task != nil else { return }
        let msg = SubscribeMessage(
            payload: .init(topics: topics, positionIds: positionIds)
        )
        sendJSON(msg)
    }

    // MARK: Sending

    private func sendJSON<T: Encodable>(_ value: T) {
        guard let t = self.task else { return }
        do {
            let data = try JSONEncoder().encode(value)
            guard let text = String(data: data, encoding: .utf8) else { return }
            t.send(.string(text)) { [weak self] error in
                if let error { self?.handleFailure(error) }
            }
        } catch {
            handleFailure(error)
        }
    }

    // MARK: Receive

    private func startReceiveLoop() {
        receiveTask?.cancel()
        receiveTask = Task { [weak self] in
            guard let self else { return }
            if case .connecting = self.statePublisher.value {
                self.statePublisher.send(.connected)
            }

            while !Task.isCancelled {
                do {
                    guard let t = self.task else { break }
                    let msg = try await t.receive()
                    switch msg {
                    case .string(let text): self.handleText(text)
                    case .data(let data): self.handleData(data)
                    @unknown default: break
                    }
                } catch {
                    // Only break silently if WE explicitly cancelled the task.
                    // If iOS cancelled it (e.g. app suspended by Unity), we must reconnect.
                    if (error as NSError).code == NSURLErrorCancelled && Task.isCancelled {
                        break
                    }
                    self.handleFailure(error)
                    break
                }
            }
        }
    }

    private func handleText(_ text: String) {
        guard let data = text.data(using: .utf8) else { return }
        let decoder = JSONDecoder()

        if let peek = try? JSONDecoder().decode(EnvelopePeek.self, from: data) {
            switch peek.type {
            case "onlineCount":
                if let env = try? JSONDecoder().decode(
                    OnlineCountEnvelope.self,
                    from: data
                ) {
                    onlineCount.send(env.payload.count)
                }

            case "pnlUpdate":
                if let env = try? JSONDecoder().decode(
                    PnlUpdateEnvelope.self,
                    from: data
                ) {
                    let upd = PnlUpdate(
                        positionId: env.payload.positionId,
                        userId: env.payload.userId,
                        pnl: env.payload.pnlDecimal
                    )
                    pnlUpdates.send(upd)
                    var map = latestPnlByPosition.value
                    map[upd.positionId] = upd.pnl
                    latestPnlByPosition.send(map)
                }

            case "subscribed":
                // İstersenizde burada ack’i işleyebilirsiniz:
                // let ack = try? JSONDecoder().decode(SubscribedEnvelope.self, from: data)
                break

            case "equityUpdate":
                do {
                    // try? yerine do-try-catch kullanıyoruz
                    let env = try decoder.decode(
                        EquityUpdateEnvelope.self,
                        from: data
                    )
                    let domainModel = env.payload.toDomain()

                    equityUpdates.send(domainModel)
                } catch {
                    // HATA KONSOLA BASILACAK
                    print("❌ Equity Decoding Hatası: \(error)")
                    print("❌ Gelen Hatalı Veri: \(text)")
                }

            default:
                break
            }
        }
    }

    private func handleData(_ data: Data) {
        // Şimdilik binary beklemiyoruz
    }

    // MARK: Ping

    private func startPing() {
        stopPing()
        guard config.pingInterval > 0 else { return }
        pingTask = Task { [weak self] in
            guard let self else { return }
            while !Task.isCancelled {
                try? await Task.sleep(
                    nanoseconds: UInt64(
                        self.config.pingInterval * 1_000_000_000
                    )
                )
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
                guard let self, let t = self.task else {
                    cont.resume()
                    return
                }
                t.sendPing { [weak self] error in
                    if let error { self?.handleFailure(error) }
                    cont.resume()
                }
            }
        }
    }

    // MARK: Reconnect

    private func scheduleReconnect() {
        guard config.autoReconnect, !isUserInitiatedClose else { return }

        // İnternet yoksa reconnect deneme
        guard NetworkMonitor.shared.isConnected else {
            print("[RealTimeService] No internet, skipping reconnect")
            return
        }

        if let max = config.maxReconnectAttempts, reconnectAttempt >= max {
            statePublisher.send(.failed("Max reconnect attemps reached"))
            return
        }

        reconnectTask?.cancel()
        let delay = nextBackoff()
        print(
            "[RealTimeService] Scheduling reconnect in \(delay)s (attempt \(reconnectAttempt + 1))"
        )
        reconnectTask = Task { [weak self] in
            guard let self else { return }
            try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            // Reconnect öncesi tekrar internet kontrolü
            guard NetworkMonitor.shared.isConnected else {
                print(
                    "[RealTimeService] No internet after delay, cancelling reconnect"
                )
                return
            }
            self.connectInternal()
        }
    }

    private func nextBackoff() -> TimeInterval {
        reconnectAttempt += 1
        let base: TimeInterval = 1.0
        return min(
            config.maxReconnectDelay,
            base * pow(2, Double(reconnectAttempt - 1))
        )
    }

    // MARK: Failure

    private func handleFailure(_ error: Error) {
        // İnternet yoksa hata loglamayı minimize et
        if !NetworkMonitor.shared.isConnected {
            print("[RealTimeService] Connection failed (no internet)")
            statePublisher.send(.disconnected)
            task = nil
            stopPing()
            receiveTask?.cancel()
            // Reconnect denemesi yapma - network observer halledecek
            return
        }

        errors.send(error)
        statePublisher.send(.failed(error.localizedDescription))
        task = nil
        stopPing()
        receiveTask?.cancel()
        scheduleReconnect()
    }

    // MARK: - Network Observer

    private func startNetworkObserver() {
        networkCancellable?.cancel()
        networkCancellable = NetworkMonitor.shared.$isConnected
            .dropFirst()
            .removeDuplicates()
            .receive(on: workQueue)
            .sink { [weak self] isConnected in
                guard let self else { return }
                if isConnected {
                    // İnternet geri geldi - reconnect dene
                    print(
                        "[RealTimeService] Internet restored, attempting reconnect"
                    )
                    if self.wasConnectedBeforeNetworkLoss && self.task == nil {
                        self.reconnectAttempt = 0
                        self.connectInternal()
                    }
                } else {
                    // İnternet kesildi - bağlantıyı kapat ve reconnect denemelerini iptal et
                    print("[RealTimeService] Internet lost, pausing connection")
                    self.wasConnectedBeforeNetworkLoss = (self.task != nil)
                    self.reconnectTask?.cancel()
                    self.reconnectTask = nil
                    // Mevcut task'ı temizle ama user-initiated değil
                    if self.task != nil {
                        self.stopPing()
                        self.receiveTask?.cancel()
                        self.task?.cancel(
                            with: .goingAway,
                            reason: "network-lost".data(using: .utf8)
                        )
                        self.task = nil
                        self.statePublisher.send(.disconnected)
                    }
                }
            }
    }

    private func stopNetworkObserver() {
        networkCancellable?.cancel()
        networkCancellable = nil
    }
}

// MARK: - URLSessionWebSocketDelegate

extension RealTimeService: URLSessionWebSocketDelegate {
    public func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didOpenWithProtocol `protocol`: String?
    ) {
        statePublisher.send(.connected)
        reconnectAttempt = 0
        subscribeDesired()
    }

    public func urlSession(
        _ session: URLSession,
        webSocketTask: URLSessionWebSocketTask,
        didCloseWith closeCode: URLSessionWebSocketTask.CloseCode,
        reason: Data?
    ) {
        let r = reason.flatMap { String(data: $0, encoding: .utf8) } ?? ""
        if isUserInitiatedClose {
            statePublisher.send(.disconnected)
        } else {
            statePublisher.send(.failed("closed: \(closeCode.rawValue) \(r)"))
            scheduleReconnect()
        }
    }
}

// MARK: - Convenience Center

public final class RealTimeCenter {
    public static let shared = RealTimeCenter()
    public let service: RealTimeService

    private init() {
        var cfg = RealTimeService.Configuration()
        cfg.pingInterval = 30
        cfg.autoReconnect = true
        cfg.maxReconnectDelay = 60
        cfg.maxReconnectAttempts = 5
        self.service = RealTimeService(
            config: cfg,
            tokenProvider: {
                try await FirebaseAuthService.shared.getIdTokenAsync(
                    forceRefresh: false
                )
            }
        )
    }

    public func connect() { service.connect() }
    public func disconnect() { service.disconnect() }
    public func reconnect() { service.reconnect() }

    public func subscribePresence() { service.subscribePresence() }
    public func subscribePnl(positionIds: [String]) {
        service.subscribePnl(positionIds: positionIds)
    }
    public func subscribeEquity() { service.subscribeEquity() }
}

// MARK: - FirebaseAuthService helper

extension FirebaseAuthService {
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
                    cont.resume(
                        throwing: error ?? URLError(.cannotLoadFromNetwork)
                    )
                }
            }
        }
    }
}
