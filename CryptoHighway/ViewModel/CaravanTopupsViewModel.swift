//
//  CaravanTopupsViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 07.11.2025.
//

import Foundation
import Combine

enum TopupsCurrencyFilter: Equatable {
    case all
    case usd
    case pcs

    var rawValue: String? {
        switch self {
        case .all: return nil
        case .usd: return "USD"
        case .pcs: return "PCS"
        }
    }
}

@MainActor
final class CaravanTopupsViewModel: ObservableObject {
    // Raw data
    @Published var all: [CaravanTopups] = []
    @Published var usd: [CaravanTopups] = []
    @Published var pcs: [CaravanTopups] = []

    // UI state
    @Published var displayed: [CaravanTopups] = []
    @Published var selectedFilter: TopupsCurrencyFilter = .all

    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Public

    func load(forceRefresh: Bool = false) {
        guard !isLoading else { return }
        errorMessage = nil
        isLoading = true

        CaravanTopupsRepository.shared.fetchAll(forceRefresh: forceRefresh, prefetchLimit: 100)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.errorMessage = appError.localizedMessage
                }
            } receiveValue: { [weak self] items in
                guard let self else { return }
                self.applyIncoming(items)
                self.applyFilter(self.selectedFilter)
            }
            .store(in: &cancellables)
    }

    func refresh() {
        CaravanTopupsRepository.shared.invalidate()
        load(forceRefresh: true)
    }

    func applyFilter(_ filter: TopupsCurrencyFilter) {
        selectedFilter = filter
        switch filter {
        case .all:
            displayed = all
        case .usd:
            displayed = usd
        case .pcs:
            displayed = pcs
        }
    }

    // (Opsiyonel) Server-side filtreli özel yükleme — normalde gerek yok.
    func loadCurrencyServerSide(_ currency: String) {
        guard !isLoading else { return }
        errorMessage = nil
        isLoading = true

        CaravanTopupsRepository.shared.fetchByCurrency(currency, forceServerFilter: true, prefetchLimit: 100)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoading = false
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.errorMessage = appError.localizedMessage
                }
            } receiveValue: { [weak self] list in
                guard let self else { return }
                // Server-side USD/PCS döndü; all’ı da güncellemek istersen burada birleştirip dedup edebilirsin.
                if currency.uppercased() == "USD" {
                    self.usd = list
                } else if currency.uppercased() == "PCS" {
                    self.pcs = list
                }
                self.displayed = list
            }
            .store(in: &cancellables)
    }

    // MARK: - Helpers

    private func applyIncoming(_ items: [CaravanTopups]) {
        all = items
        usd = items.filter { $0.currency.uppercased() == "USD" }
        pcs = items.filter { $0.currency.uppercased() == "PCS" }
    }
}
