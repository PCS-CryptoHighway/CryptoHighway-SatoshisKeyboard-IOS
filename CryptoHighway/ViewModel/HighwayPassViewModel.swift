//
//  HighwayPassViewModel.swift
//  CryptoHighway
//
//  FAZ-3 — Highway Pass okuma + claim VM'i. Server-authoritative: home tek
//  kaynak; claim tetikler, sonuç geri gelince home yeniden çekilir (claimed
//  durumu server'dan). Kutlama+ses burada (QuestHome/DailyChallenge deseni);
//  bakiye tazeleme (userVM.refreshAfterAction) VIEW'ın onGold callback'inde.
//
//  Karanlık uyum: SEASON_ENABLED kapalıyken /season/home available:false →
//  home boş → tüm yüzeyler ve giriş noktaları görünmez.
//

import Combine
import Foundation

@MainActor
final class HighwayPassViewModel: ObservableObject {
    static let shared = HighwayPassViewModel()

    @Published private(set) var home: SeasonHomeData?
    @Published private(set) var isLoading = false
    /// Şu an claim edilen "tier:track" (buton spinner/disable için). "ALL" = claim-all.
    @Published private(set) var claimingKey: String?
    /// Kısa süreli "az önce claim edildi" morph anahtarı.
    @Published private(set) var justClaimedKey: String?

    private var lastFetch: Date?
    private var cancellables = Set<AnyCancellable>()

    private init() {}

    var available: Bool { home?.available == true }

    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 30 { return }
        fetch()
    }

    func fetch(showLoading: Bool = true) {
        lastFetch = Date()
        if showLoading { isLoading = true }
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<SeasonHomeResponse, Error> in
                SeasonService.shared.getHome(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.isLoading = false // sessiz düş — yüzey karanlık kalır
            } receiveValue: { [weak self] response in
                self?.home = response.data
                self?.isLoading = false
            }
            .store(in: &cancellables)
    }

    /// Tek tier claim. Başarıda ses+kutlama (VM) + home yenileme; `onGold`
    /// VIEW'da cüzdanı tazeler (BalanceDeltaWatcher +N GOLD toast'ı bedava).
    func claim(tier: Int, track: String, onGold: @escaping (Int) -> Void) {
        let key = "\(tier):\(track)"
        guard claimingKey == nil else { return }
        claimingKey = key
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<SeasonClaimResponse, Error> in
                SeasonService.shared.claim(tier: tier, track: track, bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.claimingKey = nil
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.claimingKey = nil
                let gold = response.data.reward?.deltaGold ?? 0
                if response.data.claimed {
                    let isMax = tier == (self.home?.season?.maxTier ?? 0)
                    self.celebrate(
                        title: "Tier \(tier) Claimed",
                        detail: gold > 0
                            ? "+\(gold) Gold secured. The highway continues."
                            : "Reward secured. The highway continues.",
                        track: track,
                        milestone: isMax,
                        idSuffix: key
                    )
                    self.justClaimedKey = key
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak self] in
                        if self?.justClaimedKey == key { self?.justClaimedKey = nil }
                    }
                    onGold(gold)
                }
                self.fetch(showLoading: false) // claimed durumu server'dan
            }
            .store(in: &cancellables)
    }

    /// Tüm claimable tier'ları topla — retro-unlock kaskadı (server sıralı+idempotent).
    func claimAll(onTotal: @escaping (Int) -> Void) {
        guard claimingKey == nil else { return }
        claimingKey = "ALL"
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<SeasonClaimAllResponse, Error> in
                SeasonService.shared.claimAll(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.claimingKey = nil
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.claimingKey = nil
                let granted = response.data.granted.filter { $0.claimed }
                let total = granted.reduce(0) { $0 + ($1.reward?.deltaGold ?? 0) }
                if !granted.isEmpty {
                    self.celebrate(
                        title: "\(granted.count) Rewards Claimed",
                        detail: total > 0 ? "+\(total) Gold from the Highway Pass." : "Rewards secured.",
                        track: "PREMIUM",
                        milestone: true,
                        idSuffix: "all"
                    )
                    onTotal(total)
                }
                self.fetch(showLoading: false)
            }
            .store(in: &cancellables)
    }

    private func celebrate(
        title: String,
        detail: String,
        track: String,
        milestone: Bool,
        idSuffix: String
    ) {
        SFXManager.shared.playEnhanced(ActionSound.win, haptic: .successPop)
        let payload = AchievementUnlockPayload(
            id: "season-claim-\(idSuffix)",
            title: title,
            description: detail,
            categoryColor: track == "PREMIUM" ? "00BFFF" : "FFD700",
            icon: "flag.checkered",
            headerLabel: "◇  HIGHWAY PASS  ◇",
            isMilestone: milestone
        )
        NotificationCenter.default.post(name: .achievementUnlocked, object: payload)
    }
}
