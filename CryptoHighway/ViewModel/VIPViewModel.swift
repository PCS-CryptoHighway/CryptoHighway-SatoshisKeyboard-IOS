//
//  VIPViewModel.swift
//  CryptoHighway
//
//  FAZ-5 — VIP durumu VM'i (.shared). Server-authoritative; istemci tier/puan
//  üretmez. Rank-up (tier artışı) tespit edilirse "QUANTUM VIP UNLOCKED"
//  celebration'ı tetiklenir (AchievementCelebrationHost). Karanlık: VIP_ENABLED
//  kapalı → available:false → ekran + SideMenu girişi görünmez.
//

import Combine
import Foundation
import SwiftUI  // 13.2 hex göçü: `Color.<token>Hex` sabitleri için

@MainActor
final class VIPViewModel: ObservableObject {
    static let shared = VIPViewModel()

    @Published private(set) var status: VipStatusData?
    @Published private(set) var isLoading = false

    private var lastFetch: Date?
    private var cancellables = Set<AnyCancellable>()
    /// X162: talep/olay sonrası `fetch()` uçuştaki `fetchIfStale` okumasıyla üst üste biner;
    /// yalnız EN SON çıkan okumanın yanıtı yazar (eski yanıt talep öncesi hâli geri getirmez).
    private var sira = SKYanitSirasi()
    private static let lastTierKey = "vip.lastKnownTier"

    private init() {}

    var available: Bool { status?.available == true }

    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 30 { return }
        fetch()
    }

    func fetch() {
        let n = sira.basla("status")
        lastFetch = Date()
        isLoading = true
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<VipStatusResponse, Error> in
                VipService.shared.getStatus(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self, self.sira.yazar("status", n) else { return }
                self.isLoading = false
            } receiveValue: { [weak self] response in
                guard let self, self.sira.yazar("status", n) else { return }
                self.status = response.data
                self.isLoading = false
                self.detectRankUp(response.data)
            }
            .store(in: &cancellables)
    }

    /// Tier arttıysa rank-up celebration (yalnız gerçek artışta; ilk okuma sessiz).
    private func detectRankUp(_ data: VipStatusData) {
        guard data.available, let tier = data.tier, tier > 0 else { return }
        let stored = UserDefaults.standard.object(forKey: Self.lastTierKey) as? Int
        UserDefaults.standard.set(tier, forKey: Self.lastTierKey)
        guard let previous = stored, tier > previous else { return }

        // Sesi tek kaynağa bırak: milestone achievement host'u zaten worn.sting
        // (doktrin leitmotif) + win cascade'ini çalıyor. Buradaki ayrı equipPrimal
        // üçüncü katmandı → üst üste binme. Zirve senin doktrininin sesiyle
        // mühürlenir (tier-up / order-win / set-completion ile aynı karakter).
        let payload = AchievementUnlockPayload(
            id: "vip-rankup-\(tier)",
            title: AppLocale.t("vip.rankUp.title", data.tierName ?? "VIP"),
            description: AppLocale.t("vip.rankUp.desc"),
            categoryColor: data.color ?? Color.brandPurpleHex,
            icon: "crown.fill",
            headerLabel: AppLocale.t("vip.rankUp.header"),
            isMilestone: true
        )
        NotificationCenter.default.post(name: .achievementUnlocked, object: payload)
    }
}
