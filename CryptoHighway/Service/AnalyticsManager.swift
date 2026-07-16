//
//  AnalyticsManager.swift
//  CryptoHighway
//
//  FAZ-0 — İLK-PARTİ analytics. Üçüncü-parti SDK YOK (gizlilik sayfası
//  taahhüdü: "no third-party advertising or tracking SDKs" — korunur;
//  veri yalnız kendi backend'imize gider, kendi DB'mizde kalır).
//
//  Tasarım: track() ana thread'i BLOKLAMAZ — event bellek buffer'ına düşer;
//  20 event birikince YA DA 30 sn'de bir batch olarak POST edilir.
//  Background'a geçişte flush. Auth yoksa buffer bekler (login sonrası gider).
//  Ağ hatasında batch buffer'a geri konur (kayıp yok, sıra bozulabilir).
//
//  Taksonomi (snake_case): app_open, screen_view(tab), login, signup,
//  lfa_session_start/end, trade_submit, trade_filled, purchase_success,
//  purchase_fail, tutorial_step. Yenileri eklerken backend zod regex'ine uy.
//

import Combine
import Foundation
import UIKit

@MainActor
final class AnalyticsManager: ObservableObject {
    static let shared = AnalyticsManager()

    private struct PendingEvent: Encodable {
        let name: String
        let props: [String: String]?
        let sessionId: String
        let clientTs: Int
    }

    private struct BatchBody: Encodable {
        let platform = "ios"
        let appVersion: String?
        let events: [PendingEvent]
    }

    private struct AcceptedResponse: Decodable { let accepted: Int }

    private let client = APIClient()
    private var cancellables = Set<AnyCancellable>()
    private var buffer: [PendingEvent] = []
    private var flushTimer: Timer?
    private var isSending = false
    private let sessionId = UUID().uuidString
    private let appVersion =
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String

    private static let batchSize = 20
    private static let flushInterval: TimeInterval = 30

    private init() {
        flushTimer = Timer.scheduledTimer(withTimeInterval: Self.flushInterval, repeats: true) { _ in
            Task { @MainActor in AnalyticsManager.shared.flush() }
        }
        NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification,
            object: nil, queue: .main
        ) { _ in
            Task { @MainActor in AnalyticsManager.shared.flush() }
        }
    }

    /// Ana API — her yerden güvenle çağrılır; props değerleri String'e indirgenir
    /// (backend Json kabul eder; istemci tarafında sade tutuyoruz).
    func track(_ name: String, props: [String: String]? = nil) {
        buffer.append(
            PendingEvent(
                name: name,
                props: props,
                sessionId: sessionId,
                clientTs: Int(Date().timeIntervalSince1970 * 1000)
            )
        )
        if buffer.count >= Self.batchSize { flush() }
    }

    func flush() {
        guard !isSending, !buffer.isEmpty else { return }
        let batch = Array(buffer.prefix(50))
        buffer.removeFirst(min(50, buffer.count))
        isSending = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<AcceptedResponse, Error> in
                let endpoint = Endpoint(path: "/analytics/events", method: .POST)
                return self.client.send(
                    endpoint,
                    body: BatchBody(appVersion: self.appVersion, events: batch),
                    additionalHeaders: ["Authorization": "Bearer \(token)"]
                )
                .mapError { $0 as Error }
                .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isSending = false
                if case .failure = completion {
                    // Kaybetme: başarısız batch'i kuyruğun önüne geri koy.
                    self.buffer.insert(contentsOf: batch, at: 0)
                    // Taşmayı sınırla (offline uzarsa en eskiler düşer).
                    if self.buffer.count > 500 {
                        self.buffer.removeLast(self.buffer.count - 500)
                    }
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }
}
