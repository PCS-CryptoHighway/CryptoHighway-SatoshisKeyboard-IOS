//
//  FounderPeakViewModel.swift
//  CryptoHighway
//
//  MONEY IN peak-end hunisi — ilk kârlı kapanışın zirvesinde alttan kayan
//  Founder kartının sunum durumu. Kart içeriği packSnapshot'tan çizilir:
//  satın alma sonrası refetch available:false döndürse bile success sahnesi
//  ortasında içerik boşalmaz.
//

import Foundation
import SwiftUI

@MainActor
final class FounderPeakViewModel: ObservableObject {
    static let shared = FounderPeakViewModel()

    @Published private(set) var isPresented = false {
        didSet { CelebrationExclusion.founderPeakActive = isPresented }
    }
    private(set) var packSnapshot: FounderPackDTO?

    func present(pack: FounderPackDTO) {
        packSnapshot = pack
        isPresented = true
        AnalyticsManager.shared.track("founder_peak_view", props: ["pack": pack.key])
        SFXManager.shared.playEnhanced(ActionSound.login, haptic: .light)
    }

    /// reason: later | backdrop | swipe | expired | purchased
    /// (purchased'ta dismiss eventi atlanır — purchase_success zaten atılıyor).
    func dismiss(reason: String) {
        guard isPresented else { return }
        isPresented = false
        packSnapshot = nil
        if reason != "purchased" {
            AnalyticsManager.shared.track("founder_peak_dismiss", props: ["method": reason])
        }
        SFXManager.shared.haptic(.light)
    }
}
