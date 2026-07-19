//
//  QuestHomeViewModel.swift
//  CryptoHighway
//
//  Dalga 12 (FAZ-2 quest-engine v1) — günlük görev durumu. Server tek
//  karar mercii (QUESTS_ENABLED + tanım active); available:false iken
//  Activity'de SIFIR iz (self-gating, dark-launch uyumu).
//

import Combine
import Foundation

@MainActor
final class QuestHomeViewModel: ObservableObject {
    static let shared = QuestHomeViewModel()

    @Published private(set) var home: QuestHomeData?
    @Published private(set) var claimingCode: String?
    /// Satır-içi claim kutlaması: az önce claim edilen görev kodu (1.6s).
    @Published private(set) var justClaimedCode: String?

    private var lastFetch: Date?
    private var cancellables = Set<AnyCancellable>()

    private init() {}

    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 60 { return }
        fetch()
    }

    func fetch() {
        lastFetch = Date()
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<QuestHomeResponse, Error> in
                QuestService.shared.getHome(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Sessiz düş — görevler kritik yol değil; şerit görünmez kalır.
            } receiveValue: { [weak self] response in
                self?.home = response.data
            }
            .store(in: &cancellables)
    }

    func claim(_ code: String) {
        guard claimingCode == nil else { return }
        claimingCode = code
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<QuestClaimResponse, Error> in
                QuestService.shared.claim(code: code, bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] result in
                if case .failure = result {
                    self?.claimingCode = nil
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                claimingCode = nil
                if response.data.claimed {
                    // Yeni yüzey ses sözleşmesi: playEnhanced + ödül haptic'i.
                    SFXManager.shared.playEnhanced(.success, haptic: .successPop)
                    AnalyticsManager.shared.track("quest_claimed", props: ["quest": code])
                    justClaimedCode = code
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak self] in
                        if self?.justClaimedCode == code { self?.justClaimedCode = nil }
                    }
                }
                // Durumu tazele (claimed işareti + cüzdan yansıması).
                fetch()
                NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
            }
            .store(in: &cancellables)
    }
}
