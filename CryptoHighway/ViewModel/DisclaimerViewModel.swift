//
//  DisclaimerViewModel.swift
//  CryptoHighway
//

import Combine
import Foundation

final class DisclaimerViewModel: ObservableObject {
    @Published var disclaimerData: DisclaimerData?
    @Published var showFirstLaunchModal: Bool = false

    private var cancellables = Set<AnyCancellable>()
    private let hasSeenKey = "hasSeenFirstLaunchDisclaimer"

    var firstLaunchText: String {
        disclaimerData?.firstLaunch ?? ""
    }

    var tradingFooterText: String {
        disclaimerData?.tradingFooter ?? ""
    }

    var currencySymbol: String {
        disclaimerData?.currencySymbol ?? "$"
    }

    func checkFirstLaunch() {
        let hasSeen = UserDefaults.standard.bool(forKey: hasSeenKey)
        if !hasSeen {
            showFirstLaunchModal = true
        }
    }

    func fetchDisclaimer() {
        // Show the welcome modal immediately if first launch (no backend dependency)
        checkFirstLaunch()

        DisclaimerService.shared.getDisclaimer()
            .receive(on: DispatchQueue.main)
            .sink { _ in }
            receiveValue: { [weak self] response in
                guard let self else { return }
                self.disclaimerData = response.data
            }
            .store(in: &cancellables)
    }

    func dismissFirstLaunch() {
        UserDefaults.standard.set(true, forKey: hasSeenKey)
        showFirstLaunchModal = false
    }
}
