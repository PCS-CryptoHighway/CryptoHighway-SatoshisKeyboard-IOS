import Foundation
import Combine

@MainActor
final class AdminSignalViewModel: ObservableObject {
    @Published var currentSignal: AdminSignal?
    @Published var signalHistory: [AdminSignal] = []
    @Published var isLoading = false
    @Published var isSaving = false
    @Published var errorMessage: String?
    @Published var historyCursor: String?

    // Form fields
    @Published var truePositionLabel = ""
    @Published var currentMarket = ""
    @Published var marketTrend = ""
    @Published var trendValue = ""
    @Published var mediumTermProbability = ""
    @Published var mtpiValue = ""
    @Published var longTermProbability = ""
    @Published var ltpiValue = ""
    @Published var descriptionText = ""
    @Published var assets: [AdminSignalAssetInput] = []

    private var cancellables = Set<AnyCancellable>()

    func loadCurrentSignal() {
        isLoading = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminSignalService.shared.getCurrentSignal(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { [weak self] response in
                self?.currentSignal = response.data
            }
            .store(in: &cancellables)
    }

    func loadHistory() {
        isLoading = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminSignalService.shared.getSignalHistory(cursor: self.historyCursor, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { [weak self] response in
                if self?.historyCursor == nil {
                    self?.signalHistory = response.data
                } else {
                    self?.signalHistory.append(contentsOf: response.data)
                }
                self?.historyCursor = response.cursor
            }
            .store(in: &cancellables)
    }

    func populateFormFromCurrent() {
        guard let s = currentSignal else { return }
        truePositionLabel = s.truePositionLabel ?? ""
        currentMarket = s.currentMarket ?? ""
        marketTrend = s.marketTrend ?? ""
        trendValue = s.trendValue.map { String($0) } ?? ""
        mediumTermProbability = s.mediumTermProbability ?? ""
        mtpiValue = s.mtpiValue.map { String($0) } ?? ""
        longTermProbability = s.longTermProbability ?? ""
        ltpiValue = s.ltpiValue.map { String($0) } ?? ""
        descriptionText = s.description ?? ""
        assets = s.assets?.map { AdminSignalAssetInput(symbol: $0.symbol, percentage: $0.percentage) } ?? []
    }

    func createSignal(onSuccess: @escaping () -> Void) {
        isSaving = true
        errorMessage = nil
        let body = AdminCreateSignalRequest(
            truePositionLabel: truePositionLabel.isEmpty ? nil : truePositionLabel,
            currentMarket: currentMarket,
            marketTrend: marketTrend,
            trendValue: Double(trendValue) ?? 0,
            mediumTermProbability: mediumTermProbability,
            mtpiValue: Double(mtpiValue) ?? 0,
            longTermProbability: longTermProbability,
            ltpiValue: Double(ltpiValue) ?? 0,
            description: descriptionText,
            assets: assets
        )
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminSignalService.shared.createSignal(body: body, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { _ in
                onSuccess()
            }
            .store(in: &cancellables)
    }

    func updateSignal(onSuccess: @escaping () -> Void) {
        isSaving = true
        errorMessage = nil
        let body = AdminUpdateSignalRequest(
            truePositionLabel: truePositionLabel.isEmpty ? nil : truePositionLabel,
            currentMarket: currentMarket.isEmpty ? nil : currentMarket,
            marketTrend: marketTrend.isEmpty ? nil : marketTrend,
            trendValue: Double(trendValue),
            mediumTermProbability: mediumTermProbability.isEmpty ? nil : mediumTermProbability,
            mtpiValue: Double(mtpiValue),
            longTermProbability: longTermProbability.isEmpty ? nil : longTermProbability,
            ltpiValue: Double(ltpiValue),
            description: descriptionText.isEmpty ? nil : descriptionText,
            assets: assets.isEmpty ? nil : assets
        )
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminSignalService.shared.updateCurrentSignal(body: body, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isSaving = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { _ in
                onSuccess()
            }
            .store(in: &cancellables)
    }

    func clearForm() {
        truePositionLabel = ""
        currentMarket = ""
        marketTrend = ""
        trendValue = ""
        mediumTermProbability = ""
        mtpiValue = ""
        longTermProbability = ""
        ltpiValue = ""
        descriptionText = ""
        assets = []
    }
}
