//
//  DailyChallengeViewModel.swift
//  CryptoHighway
//
//  Plan §16.3 — Daily LFA Challenge state holder.
//

import Foundation
import Combine

@MainActor
final class DailyChallengeViewModel: ObservableObject {
    @Published var challenge: DailyChallengeData? = nil
    @Published var status: DailyChallengeStatus? = nil
    @Published var isLoading: Bool = false
    @Published var isClaiming: Bool = false
    @Published var errorMessage: String? = nil
    @Published var claimResult: DailyChallengeClaimResult? = nil

    private var cancellables = Set<AnyCancellable>()

    func fetchToday() {
        isLoading = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                DailyChallengeService.shared.getToday(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let error) = completion {
                    self.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { [weak self] data in
                self?.challenge = data
            }
            .store(in: &cancellables)
    }

    /// Fetches user's status (current chain count + claim eligibility).
    /// Defensively non-blocking — failure stays silent so the view still
    /// shows the modifier card even if status endpoint glitches.
    func fetchStatus() {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                DailyChallengeService.shared.getStatus(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Silent on failure — modifier card still works without status.
            } receiveValue: { [weak self] s in
                self?.status = s
            }
            .store(in: &cancellables)
    }

    /// Claims today's reward — server verifies threshold + idempotent.
    /// On success refresh wallet so balance + balance toast fire.
    func claim(onSuccess: ((DailyChallengeClaimResult) -> Void)? = nil) {
        isClaiming = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                DailyChallengeService.shared.claim(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isClaiming = false
                if case .failure(let error) = completion {
                    self.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                    SFXManager.shared.play(.error, haptic: .warning)
                }
            } receiveValue: { [weak self] result in
                guard let self else { return }
                self.claimResult = result
                if result.success {
                    // Sci-fi celebration — AchievementCelebrationHost host'u
                    // dinliyor, present() içinde SFX(.rare) + successPop haptic
                    // çalıyor. Burada SFX duplicate ETMİYORUZ.
                    //
                    // İlk claim lifetime moment — purple flame + farklı header.
                    // Sonraki claim'ler standart gold celebration. Tek overlay,
                    // tek SFX, achievement spam yok. UserDefaults flag bir kez
                    // true olur ve cihazda kalıcı kalır.
                    let firstClaimKey = "dailyChallengeFirstClaimEver"
                    let isFirstEverClaim = !UserDefaults.standard.bool(forKey: firstClaimKey)
                    if isFirstEverClaim {
                        UserDefaults.standard.set(true, forKey: firstClaimKey)
                    }

                    let payload = AchievementUnlockPayload(
                        id: "daily-claim-\(self.challenge?.date ?? UUID().uuidString)",
                        title: isFirstEverClaim ? "Daily Champion" : "Daily Operation Complete",
                        description: isFirstEverClaim
                            ? "First daily challenge claimed — +\(result.rewardP1x) P1X. The streak is yours."
                            : "+\(result.rewardP1x) P1X added to your wallet",
                        categoryColor: isFirstEverClaim ? "8B5CF6" : "FFD700",
                        icon: isFirstEverClaim ? "flame.fill" : "calendar.badge.clock",
                        headerLabel: isFirstEverClaim
                            ? "◇  FIRST DAILY CLAIM  ◇"
                            : "◇  DAILY OPERATION COMPLETE  ◇",
                    )
                    NotificationCenter.default.post(
                        name: .achievementUnlocked,
                        object: payload,
                    )
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    self.fetchStatus()
                    onSuccess?(result)
                } else {
                    // alreadyClaimed or threshold not met — soft chime
                    SFXManager.shared.play(.dismiss, haptic: .light)
                }
            }
            .store(in: &cancellables)
    }

    /// Time until next UTC midnight as `HH:mm:ss`. Drives the countdown
    /// label in DailyChallengeView. Returns nil if no challenge fetched.
    var resetCountdown: String? {
        guard let challenge = challenge else { return nil }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let resetDate = formatter.date(from: challenge.resetsAt)
            ?? ISO8601DateFormatter().date(from: challenge.resetsAt)
        else { return nil }
        let interval = max(0, resetDate.timeIntervalSince(Date()))
        let h = Int(interval) / 3600
        let m = (Int(interval) % 3600) / 60
        let s = Int(interval) % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
}
