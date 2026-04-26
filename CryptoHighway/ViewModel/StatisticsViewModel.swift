//
//  StatisticsViewModel.swift
//  CryptoHighway
//

import Combine
import Foundation

final class StatisticsViewModel: ObservableObject {
    @Published var statistics: UserLeaderboardStatistics? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var selectedTitle: String = "lfa"

    /// LFA-only launch'ta sadece dolu olan oyun-stat title'ları gösterilir.
    /// Plan §16 post-launch açılan trading-pair (market) ve fun-games
    /// (mergefall / minerift / fightarena) re-enable'da `false` yapılır.
    private static let showLaunchOnlyTitles = true

    /// Stored property initializer'da `Self.X` referans alamaz (covariant
    /// Self error); type name explicit verilir.
    let availableTitles: [String] = StatisticsViewModel.showLaunchOnlyTitles
        ? ["lfa"]
        : ["lfa", "mergefall", "minerift", "fightarena", "market"]

    private var cancellables = Set<AnyCancellable>()

    func fetchStatistics(title: String? = nil) {
        let gameTitle = title ?? selectedTitle
        selectedTitle = gameTitle
        isLoading = true
        errorMessage = nil

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.errorMessage = "User not logged in"
            self.isLoading = false
            return
        }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StatisticsService.shared.getStatistics(
                    userId: userId,
                    title: gameTitle,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.errorMessage = appError.localizedDescription
                }
            } receiveValue: { [weak self] response in
                self?.statistics = response.data
            }
            .store(in: &cancellables)
    }

    func displayName(for title: String) -> String {
        switch title {
        case "lfa": return "Laser Focus Again"
        case "mergefall": return "MergeFall"
        case "minerift": return "MineRift"
        case "fightarena": return "Fight Arena"
        case "market": return "Market"
        default: return title.capitalized
        }
    }
}
