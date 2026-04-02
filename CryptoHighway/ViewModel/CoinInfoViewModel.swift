import Foundation

@MainActor
final class CoinInfoViewModel: ObservableObject {
    @Published var description: String? = nil
    @Published var isLoading: Bool = false

    private let service = CoinGeckoService()

    func load(symbol: String) {
        guard description == nil else { return }
        isLoading = true
        service.fetchCoinId(symbol: symbol) { [weak self] coinId in
            guard let coinId else {
                Task { @MainActor in self?.isLoading = false }
                return
            }
            self?.service.fetchDescription(coinId: coinId) { desc in
                Task { @MainActor [weak self] in
                    self?.description = desc
                    self?.isLoading = false
                }
            }
        }
    }
}
