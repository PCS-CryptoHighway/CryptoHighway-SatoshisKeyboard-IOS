//
//  DailyChallengeViewModel.swift
//  CryptoHighway
//
//  Plan §16.3 — Daily LFA Challenge state holder.
//

import Foundation
import Combine
import SwiftUI  // 13.2 hex göçü: `Color.<token>Hex` sabitleri için

@MainActor
final class DailyChallengeViewModel: ObservableObject {
    /// SİNYAL AĞI adım 1 (2026-08-08): iki bağımsız @StateObject kopyası vardı
    /// (Activity kartı + ekran) — aynı veriye iki istek, ve PulseLedger'ın
    /// bağlanabileceği TEK gerçek yoktu. Diğer defter kaynaklarıyla aynı desen:
    /// throttled singleton (DailyReturn/QuestHome/HighwayPass emsali).
    static let shared = DailyChallengeViewModel()
    private init() {}

    @Published var challenge: DailyChallengeData? = nil
    @Published var status: DailyChallengeStatus? = nil
    @Published var isLoading: Bool = false
    @Published var isClaiming: Bool = false
    @Published var errorMessage: String? = nil
    @Published var claimResult: DailyChallengeClaimResult? = nil

    private var lastFetchAt: Date?

    /// PULSE kaynağı — sunucu alanlarından saf türetme: hedef karşılandı ve
    /// henüz claim edilmedi. Kural uydurma yok; iki alan da backend'in.
    // KARAR 53 (d): reddedilecek toplama nabız çağırmaz (sunucu yüklemi).
    var pulseClaimable: Bool { status?.toplanabilir == true }

    /// Defter tazelemesi için tek kapı — 60 sn pencere; PulseLedger.refresh()
    /// foreground/claim/gün-dönümünde çağırır, fırtına üretmez.
    func fetchIfStale() {
        if let last = lastFetchAt, Date().timeIntervalSince(last) < 60 { return }
        lastFetchAt = Date()
        fetchToday()
        fetchStatus()
    }

    private var cancellables = Set<AnyCancellable>()
    /// X162: talep/olay sonrası `fetch()` uçuştaki `fetchIfStale` okumasıyla üst üste biner;
    /// yalnız EN SON çıkan okumanın yanıtı yazar (eski yanıt talep öncesi hâli geri getirmez).
    private var sira = SKYanitSirasi()

    func fetchToday() {
        let n = sira.basla("today")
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
                guard let self, self.sira.yazar("today", n) else { return }
                self.isLoading = false
                if case .failure(let error) = completion {
                    self.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { [weak self] data in
                guard let self, self.sira.yazar("today", n) else { return }
                self.challenge = data
            }
            .store(in: &cancellables)
    }

    /// Fetches user's status (current chain count + claim eligibility).
    /// Defensively non-blocking — failure stays silent so the view still
    /// shows the modifier card even if status endpoint glitches.
    func fetchStatus() {
        let n = sira.basla("status")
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
                guard let self, self.sira.yazar("status", n) else { return }
                self.status = s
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
                        title: AppLocale.t(isFirstEverClaim ? "daily.claim.title.first" : "daily.claim.title"),
                        description: String(
                            format: AppLocale.t(isFirstEverClaim
                                ? "daily.claim.body.first" : "daily.claim.body"),
                            // dalga-8 (h.34): P1X → sanal $ (÷100).
                            P1XSymbol.dolar(Double(result.rewardP1x), dil: AppLocale.paraDili)),
                        categoryColor: isFirstEverClaim ? Color.brandPurpleHex : Color.brandGoldHex,
                        icon: isFirstEverClaim ? "flame.fill" : "calendar.badge.clock",
                        headerLabel: AppLocale.t(isFirstEverClaim
                            ? "daily.cer.header.first" : "daily.cer.header"),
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

    /// Time until next UTC midnight. Drives the countdown label in
    /// DailyChallengeView. Returns nil if no challenge fetched. X341: the text
    /// prints the cadence's resolution (`TimeWindow.sayac`) — `HH:mm:ss` only in
    /// the last 5 minutes, minute-resolution `.ledger` before that.
    var resetCountdown: String? {
        guard let challenge = challenge else { return nil }
        guard let secs = TimeWindow.secondsRemaining(iso: challenge.resetsAt) else { return nil }
        return TimeWindow.sayac(secs)
    }

    /// VoiceOver text of `resetCountdown` (X347): same seconds, no abbreviations.
    var resetCountdownSesli: String? {
        guard let challenge = challenge else { return nil }
        guard let secs = TimeWindow.secondsRemaining(iso: challenge.resetsAt) else { return nil }
        return TimeWindow.sesli(secs)
    }
}
