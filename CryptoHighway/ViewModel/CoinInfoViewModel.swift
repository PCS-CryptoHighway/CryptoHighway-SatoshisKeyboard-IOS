import Foundation
import Combine

@MainActor
final class CoinInfoViewModel: ObservableObject {
    @Published var description: String? = nil
    @Published var isLoading: Bool = false

    private var cancellables = Set<AnyCancellable>()

    func load(symbol: String) {
        guard description == nil else { return }
        isLoading = true

        let cleanSymbol = symbol
            .replacingOccurrences(of: "USDT", with: "")
            .replacingOccurrences(of: "USD", with: "")

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                MarketService.shared.getCoinInfo(symbol: cleanSymbol, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
            } receiveValue: { [weak self] response in
                self?.description = response.data.description
            }
            .store(in: &cancellables)
    }
}
