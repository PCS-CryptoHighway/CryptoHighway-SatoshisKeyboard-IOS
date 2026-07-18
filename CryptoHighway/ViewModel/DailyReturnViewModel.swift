//
//  DailyReturnViewModel.swift
//  CryptoHighway
//
//  FAZ-2 — Daily Return istemci durumu (paylaşımlı: sahne host'u +
//  Activity kartı aynı state'i okur, çift fetch yok).
//
//  Kurallar:
//  - Tek otorite server: `home.available` — istemcide flag gate YOK.
//  - Countdown yalnız KOZMETİK (serverOffset ile); claimability her zaman
//    server alanından okunur, cihaz saati oynatmak davranışı değiştirmez.
//  - dismissScene() `.gameActionPerformed` post eder (cüzdan/envanter
//    server-gerçeğine tazelenir).
//

import Combine
import Foundation
import SwiftUI

@MainActor
final class DailyReturnViewModel: ObservableObject {
    static let shared = DailyReturnViewModel()

    @Published private(set) var home: DailyReturnHomeData?
    @Published var isScenePresented = false
    @Published var isClaiming = false
    @Published var errorMessage: String?
    /// Claim anında sahne-içi one-shot kutlama hedefi (hücre flip + count-up).
    @Published private(set) var justClaimedDay: Int?

    /// Server saati − cihaz saati (fetch anında) — countdown server-authoritative.
    private var serverOffset: TimeInterval = 0

    private var cancellables = Set<AnyCancellable>()
    private var lastFetch: Date?

    private static let iso: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    // MARK: - Fetch

    /// Ekran görünümlerinde/foreground dönüşünde çağrılır — 60sn throttle.
    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 60 { return }
        fetch()
    }

    func fetch() {
        lastFetch = Date()
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<DailyReturnHomeResponse, Error> in
                DailyReturnService.shared.getHome(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Sessiz düş — daily return kritik yol değil; yüzeyler görünmez kalır.
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.home = response.data
                if let serverNow = Self.iso.date(from: response.data.serverNow) {
                    self.serverOffset = serverNow.timeIntervalSinceNow
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Presentation

    /// Sahneyi açma isteği — available guard'lı; auto/manuel/deep-link hepsi buraya düşer.
    func requestPresentation(source: String) {
        guard home?.available == true else { return }
        guard !isScenePresented else { return }
        isScenePresented = true
        errorMessage = nil
        AnalyticsManager.shared.track("daily_return_scene_open", props: ["source": source])
        SFXManager.shared.playEnhanced(ActionSound.login, haptic: .light)
    }

    func dismissScene() {
        guard isScenePresented else { return }
        isScenePresented = false
        justClaimedDay = nil
        SFXManager.shared.haptic(.light)
        // Cüzdan/envanter server-gerçeğine tazelensin (claim olduysa toast burada patlar).
        NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
    }

    // MARK: - Claim

    func claim() {
        guard !isClaiming, home?.today?.claimable == true else { return }
        isClaiming = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<DailyReturnClaimResponse, Error> in
                DailyReturnService.shared.claim(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isClaiming = false
                if case .failure(let error) = completion {
                    self.errorMessage = ErrorMapper.toAppError(error).localizedDescription
                    SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning)
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.apply(claimResult: response.data)
            }
            .store(in: &cancellables)
    }

    /// Claim cevabı otoritedir — home in-place güncellenir (yeniden fetch yok).
    private func apply(claimResult r: DailyReturnClaimResult) {
        if let serverNow = Self.iso.date(from: r.serverNow) {
            serverOffset = serverNow.timeIntervalSinceNow
        }

        if r.claimed {
            justClaimedDay = r.day
            AnalyticsManager.shared.track(
                "daily_return_claim",
                props: ["day": String(r.day), "streak": String(r.streak.current)]
            )
            SFXManager.shared.playEnhanced(ActionSound.win, haptic: .successPop)
        } else {
            // alreadyClaimed — retry/yarış; hata değil, sessiz nötr onay.
            SFXManager.shared.playEnhanced(ActionSound.step, haptic: .light)
        }

        guard let current = home else { return }
        let newTrack: [DailyReturnTrackEntry]? = current.track.map { track in
            track.map { entry in
                guard entry.day == r.day else { return entry }
                return DailyReturnTrackEntry(
                    day: entry.day, gold: entry.gold, items: entry.items,
                    milestone: entry.milestone, state: "claimed"
                )
            }
        }
        home = DailyReturnHomeData(
            available: current.available,
            serverNow: r.serverNow,
            today: DailyReturnToday(
                dateKey: current.today?.dateKey ?? "",
                cycleDay: r.day,
                claimable: false,
                claimed: true,
                nextClaimAt: r.nextClaimAt
            ),
            streak: r.streak,
            track: newTrack
        )
    }

    // MARK: - Countdown (yalnız kozmetik)

    /// "Yarın 00:00 UTC"ye kalan — server saatine göre; sahne countdown pill'i için.
    func secondsUntilNextClaim(now: Date = Date()) -> TimeInterval? {
        guard let iso = home?.today?.nextClaimAt, let target = Self.iso.date(from: iso) else {
            return nil
        }
        return max(0, target.timeIntervalSince(now.addingTimeInterval(serverOffset)))
    }

    func countdownText(now: Date = Date()) -> String {
        guard let s = secondsUntilNextClaim(now: now) else { return "" }
        let total = Int(s)
        return String(format: "%02d:%02d:%02d", total / 3600, (total % 3600) / 60, total % 60)
    }
}
