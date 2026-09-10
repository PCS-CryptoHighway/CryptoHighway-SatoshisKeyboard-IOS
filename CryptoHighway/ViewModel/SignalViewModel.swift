//
//  SignalViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.11.2025.
//

import Combine
import Foundation
import SwiftUI  // 13.2 hex göçü: Color.<token> sabitleri için

final class SignalViewModel: ObservableObject {
    @Published var signalData: SignalData?
    @Published var signalError: String?
    @Published var isSignalLoading: Bool = false

    // Signal Positions
    @Published var signalPositions: [Position] = []
    @Published var isPositionsLoading: Bool = false
    @Published var positionsError: String?

    // Pagination
    private var nextCursor: String? = nil
    private let limit: Int = 20

    init() {
        NotificationCenter.default.publisher(for: .gameActionPerformed)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.fetchSignalPositions(forceRefresh: true)
                self?.checkCanExecute()
            }
            .store(in: &cancellables)
    }

    // Execute Button States
    @Published var isExecuteLoading: Bool = false
    @Published var executeError: String?
    @Published var lastExecuteResult: ExecuteSignalData?

    // Can Execute
    @Published var canExecuteData: CanExecuteData?
    @Published var isCanExecuteLoading: Bool = false

    // Signal Progress (Streak, XP, Level)
    @Published var signalProgress: SignalProgress?
    @Published var isProgressLoading: Bool = false

    // Reactions
    @Published var reactions: [ReactionCount] = []

    // Leaderboard
    @Published var streakLeaderboard: SignalLeaderboardData?
    @Published var executionsLeaderboard: SignalLeaderboardData?
    @Published var isLeaderboardLoading: Bool = false

    // Signal History Cards
    @Published var signalCards: [SignalCard] = []
    @Published var isCardsLoading: Bool = false
    /// 🔴 YALANCI BOŞ DURUM KAPANDI (2026-08-17). `fetchSignalCards`
    /// başarısızlıkta YALNIZ `hasMoreCards = false` yapıyordu — hata
    /// hiçbir yere KAYDEDİLMİYORDU bile. Sonuç: liste boş kalıyor ve ekran
    /// *"No signal history yet"* diyor. Yani uygulama, oyuncunun VERİSİ
    /// HAKKINDA OLGUSAL BİR İDDİADA bulunuyor ve o iddiayı destekleyemiyor.
    /// "Hiçbir şeyin yok" ile "yükleyemedik" AYNI ŞEY DEĞİLDİR.
    @Published var cardsError: String? = nil
    private var cardsCursor: String? = nil
    private var hasMoreCards: Bool = true

    // Legacy
    @Published var isApplyLoading: Bool = false
    @Published var applyError: String?

    private var cancellables = Set<AnyCancellable>()

    func getCurrentSignal(
        forceRefresh: Bool = false,
        onSuccess: (() -> Void)? = nil
    ) {
        signalError = nil
        isSignalLoading = true

        SignalRepository.shared.fetchCurrentSignal(forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isSignalLoading = false
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.signalError = appError.localizedMessage
                }
            } receiveValue: { [weak self] resp in
                self?.signalData = resp
            }
            .store(in: &cancellables)
    }

    // MARK: - Signal Positions
    func fetchSignalPositions(forceRefresh: Bool = false) {
        guard !isPositionsLoading else { return }
        isPositionsLoading = true
        positionsError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.getSignalPositions(
                    bearerToken: token,
                    limit: 50,
                    status: "OPEN"
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isPositionsLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.positionsError = appError.localizedMessage
                }
            } receiveValue: { [weak self] response in
                self?.signalPositions = response.data
            }
            .store(in: &cancellables)
    }

    func applyPnL(update: PnlUpdate) {
        if let i = signalPositions.firstIndex(where: { $0.id == update.positionId }) {
            var p = signalPositions[i]
            p.pnlUsd = NSDecimalNumber(decimal: update.pnl).stringValue
            signalPositions[i] = p
        }
    }

    // MARK: - Execute Signal (V3)
    /// ⚠ `onFailure` ZORUNLU DEĞİL ama SESSİZLİK YASAK (2026-08-17).
    ///
    /// Denetim şunu buldu: başarısızlıkta YALNIZ `executeError` set ediliyordu
    /// ve o alan **hiçbir view'da okunmuyordu**. `ApplySignalSheet` yalnız
    /// `isExecuteLoading` spinner'ını okuyor — yani istek düşünce spinner
    /// durur ve oyuncuya **HİÇBİR ŞEY söylenmez**. Sinyal uygulamak pozisyon
    /// AÇAR (para eylemi); sessiz başarısızlık burada bir çıkmazdır
    /// (alert sözleşmesi: ne oldu · ne yapılacak · ilerleten aksiyon).
    ///
    /// Çözüm ev deseni: VM `onFailure` çağırır, YÜZEY üç-duyu toast'ını atar
    /// (`cancelBid` emsali). Ek olarak çağıran `onFailure` geçmese bile
    /// sessizlik kalmasın diye VM'in kendisi üç-duyu sinyalini verir.
    /// `allocations`: OYUNCU DAĞITIMI (2026-09-10) — `ApplySignalSheet`in kaydırıcıları
    /// (sembol → yüzde). nil = sinyal varsayılanı (eski davranış). Yüzeyden servise
    /// DEĞİŞTİRİLMEDEN geçer; toplam/sembol kapısı sunucudadır.
    func executeSignal(
        allocations: [String: Double]? = nil,
        onSuccess: (() -> Void)? = nil,
        onFailure: ((String) -> Void)? = nil
    ) {
        isExecuteLoading = true
        executeError = nil
        lastExecuteResult = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.executeSignal(bearerToken: token, allocations: allocations)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isExecuteLoading = false
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.executeError = appError.localizedMessage
                    // SESSİZLİK YASAK — üç duyu + çağırana haber.
                    SFXManager.shared.playEnhanced(ActionSound.error)
                    HapticManager.fire(.error)
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: [
                            "title": AppLocale.t("signal.execute.failTitle"),
                            "message": appError.localizedMessage,
                            "icon": "exclamationmark.triangle.fill",
                            "color": "FF6467",
                        ]
                    )
                    onFailure?(appError.localizedMessage)
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.lastExecuteResult = response.data
                self.showExecuteToast(for: response.data)
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    // MARK: - Can Execute Check
    func checkCanExecute() {
        isCanExecuteLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.canExecute(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isCanExecuteLoading = false
                if case .failure = completion {
                    self?.canExecuteData = nil
                }
            } receiveValue: { [weak self] response in
                self?.canExecuteData = response.data
            }
            .store(in: &cancellables)
    }

    // MARK: - Signal Progress (Streak, XP, Level)
    func fetchSignalProgress(onSuccess: (() -> Void)? = nil) {
        isProgressLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.getSignalProgress(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isProgressLoading = false
                if case .failure = completion {
                    // Silent fail — progress is non-critical
                }
            } receiveValue: { [weak self] response in
                self?.signalProgress = response.data
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    // MARK: - Execute Feedback (kanonik $+5 dili)
    /// Görsel execute feedback'inin TEK yetkili kaynağı (aksiyon-farkında).
    /// Pozitif aksiyon → merkez $+5 pop (.realizePop); no-op/bilgi → sade pill.
    /// Ses Signal.swift execute yolunda .win ile çalınır → pop sound=.silent.
    private func showExecuteToast(for result: ExecuteSignalData) {
        // Pozitif aksiyon varyantları — merkez pop (punchy hero/sub).
        let celebration: (hero: String, sub: String?)?
        switch result.action {
        case "APPLIED_FIRST_TIME":          celebration = ("STREAK EXECUTED", "POSITIONS OPENED")
        case "SCALED_WITH_NEW_BALANCE":     celebration = ("BALANCE ADDED", "MARGIN SCALED")
        case "ROTATED_TO_NEW_SIGNAL":       celebration = ("STREAK ROTATED", "NEW SIGNAL")
        case "REOPENED_AFTER_MANUAL_CLOSE": celebration = ("POSITIONS REOPENED", nil)
        default:                            celebration = nil
        }

        if let c = celebration {
            NotificationCenter.default.post(
                name: .realizePop,
                object: RealizePayload(
                    heroText: c.hero,
                    subtitle: c.sub,
                    magnitude: .medium,
                    tone: .gain,
                    sound: .silent
                )
            )
            return
        }

        // No-op / bilgi — sade pill (eski kırmızı-uyarı ikonu → nötr info; başarı
        // olmayan durumlar hata gibi görünmesin).
        let title: String
        let message: String
        switch result.action {
        case "SOLD_ALL":
            title = "Positions Closed"
            message = result.message ?? "All signal positions have been closed."
        case "NOOP_ALREADY_APPLIED":
            title = "Already Following"
            message = result.message ?? "You are already following this signal."
        case "NOOP_FOLLOWING":
            title = "Following"
            message = result.message ?? "You are following the current signal."
        default:
            title = "Signal Execute"
            message = result.message ?? "Signal action completed."
        }
        NotificationCenter.default.post(
            name: .showInAppToast,
            object: nil,
            userInfo: ["title": title, "message": message, "icon": "info.circle", "color": Color.tierPremiumHex]
        )
    }

    // MARK: - Reactions
    func fetchReactions() {
        guard let signalId = signalData?.id else { return }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.getReactions(signalId: signalId, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] response in
                self?.reactions = response.data
            }
            .store(in: &cancellables)
    }

    func react(emoji: String) {
        guard let signalId = signalData?.id else { return }

        // Save snapshot before optimistic update
        let rollbackReactions = reactions

        // Optimistic update
        if let idx = reactions.firstIndex(where: { $0.emoji == emoji }) {
            let old = reactions[idx]
            reactions[idx] = ReactionCount(emoji: emoji, count: old.count + 1)
        } else {
            reactions.append(ReactionCount(emoji: emoji, count: 1))
        }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.sendReaction(signalId: signalId, emoji: emoji, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure = completion {
                    // Rollback on error
                    self?.reactions = rollbackReactions
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }

    // MARK: - Leaderboard
    func fetchStreakLeaderboard() {
        isLeaderboardLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.getStreakLeaderboard(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLeaderboardLoading = false
                if case .failure = completion {
                    self?.streakLeaderboard = nil
                }
            } receiveValue: { [weak self] response in
                self?.streakLeaderboard = response.data
            }
            .store(in: &cancellables)
    }

    func fetchExecutionsLeaderboard() {
        isLeaderboardLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.getExecutionsLeaderboard(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLeaderboardLoading = false
                if case .failure = completion {
                    self?.executionsLeaderboard = nil
                }
            } receiveValue: { [weak self] response in
                self?.executionsLeaderboard = response.data
            }
            .store(in: &cancellables)
    }

    // MARK: - Signal History Cards
    func fetchSignalCards(reset: Bool = false) {
        if reset {
            signalCards = []
            cardsCursor = nil
            hasMoreCards = true
        }
        guard !isCardsLoading, hasMoreCards else { return }
        isCardsLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { [weak self] token in
                SignalService.shared.getSignalCards(
                    limit: 20,
                    cursor: self?.cardsCursor,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isCardsLoading = false
                if case .failure(let error) = completion {
                    self?.hasMoreCards = false
                    self?.cardsError = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.cardsError = nil
                self.signalCards.append(contentsOf: response.data)
                self.cardsCursor = response.cursor
                self.hasMoreCards = response.cursor != nil
            }
            .store(in: &cancellables)
    }

    // MARK: - Legacy Apply (deprecated ama CANLI: TruePositionCard:38)
    func applySignal(onSuccess: (() -> Void)? = nil, onFailure: ((String) -> Void)? = nil) {
        executeSignal(onSuccess: onSuccess, onFailure: onFailure)
    }
}
