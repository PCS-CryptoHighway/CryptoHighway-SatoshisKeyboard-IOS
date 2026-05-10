//
//  DisclaimerViewModel.swift
//  CryptoHighway
//
//  Apple review + Türkiye KVKK + EU GDPR uyumlu disclaimer metnini
//  backend'den çeker, first-launch modal'ını UserDefaults flag ile
//  bir kez gösterir. Backend fetch fail olursa aynı metnin hard-coded
//  fallback'i devreye girer — reviewer hiçbir senaryoda boş modal görmez.
//

import Combine
import Foundation

final class DisclaimerViewModel: ObservableObject {
    @Published var disclaimerData: DisclaimerData?
    @Published var showFirstLaunchModal: Bool = false

    private var cancellables = Set<AnyCancellable>()
    private let hasSeenKey = "hasSeenFirstLaunchDisclaimer"

    // MARK: - First-launch fields (backend > fallback)

    var firstLaunchTitle: String {
        disclaimerData?.firstLaunch.title ?? Self.fallback.firstLaunch.title
    }

    var firstLaunchBody: String {
        disclaimerData?.firstLaunch.body ?? Self.fallback.firstLaunch.body
    }

    var firstLaunchAcceptLabel: String {
        disclaimerData?.firstLaunch.acceptLabel ?? Self.fallback.firstLaunch.acceptLabel
    }

    // MARK: - Inline footer fields (every "simulated price" surface uses this)

    var tradingFooterText: String {
        disclaimerData?.tradingFooter.text ?? Self.fallback.tradingFooter.text
    }

    var priceTag: String {
        disclaimerData?.priceTag ?? Self.fallback.priceTag
    }

    var currencySymbol: String {
        disclaimerData?.currencySymbol ?? Self.fallback.currencySymbol
    }

    var currencyName: String {
        disclaimerData?.currencyName ?? Self.fallback.currencyName
    }

    // MARK: - Lifecycle

    func checkFirstLaunch() {
        let hasSeen = UserDefaults.standard.bool(forKey: hasSeenKey)
        if !hasSeen {
            showFirstLaunchModal = true
        }
    }

    func fetchDisclaimer() {
        // First-launch modal fetch tamamlanmasını beklemez — fallback metinle açılır,
        // backend veri ulaşınca transparan olarak güncellenir.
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

    /// Re-present the disclaimer at any time (Profile → Disclaimer entry,
    /// QuantumForge "See disclaimer" footer link, etc.). Does NOT clear
    /// the hasSeen flag — accepting this view does not re-prompt later.
    func presentDisclaimerAgain() {
        showFirstLaunchModal = true
    }

    // MARK: - Fallback (backend unreachable / legal-grade metin aynı)
    //
    // Mirrors backend `src/features/app/disclaimer.config.ts`
    // DEFAULT_DISCLAIMERS body. Update both in lock-step when polishing
    // the compliance language so the fallback never drifts.

    private static let fallback = DisclaimerData(
        firstLaunch: DisclaimerData.FirstLaunch(
            title: "Welcome to Laser Focus Again",
            body: [
                "Laser Focus Again (LFA) is a simulated sci-fi focus-training game. Before you continue, please review these important notices:",
                "• All in-game currencies (P1X, Gold, virtual USD used in simulated trade pairs) and items are entirely virtual. They have no real-world monetary value, cannot be exchanged for real money, cryptocurrency, or any real-world asset, and cannot be transferred outside this app.",
                "• P1X is the primary in-game reward currency and is earned ONLY through gameplay (LFA combo loops, Omegatsu rewards). P1X is NEVER sold and is NOT included in any subscription or in-app purchase.",
                "• Gold is a secondary in-game currency that can be earned through gameplay or purchased as virtual content. It is used inside the game for the Quantum Forge upgrade system and the player marketplace.",
                "• Cryptocurrency names and price data (such as BTC, ETH, SOL) are sourced from the Binance public WebSocket API and shown only as aesthetic context for simulated gameplay. Price data is \"Powered by Binance\" — no real trading, transfer, custody, or mining takes place in this app.",
                "• The Quantum Forge upgrade system shows the exact success probability before every attempt. Committing maximum resources (equal-level sacrifice + 5 Boost Scrolls) yields a deterministic 100% guaranteed upgrade — there is always a non-random path forward.",
                "• Subscriptions unlock in-game items that carry cosmetic passive effects. Subscriptions auto-renew at the price and interval shown in the App Store unless cancelled at least 24 hours before the end of the current period. You can cancel anytime in Settings → Apple ID → Subscriptions.",
                "• This app is intended for entertainment and focus-training purposes only. Nothing shown here constitutes financial advice, an investment recommendation, or a guarantee of real-world trading performance.",
                "• By continuing, you confirm that you understand this is a game with no real-world monetary value and accept these terms.",
            ].joined(separator: "\n\n"),
            acceptLabel: "I Understand"
        ),
        tradingFooter: DisclaimerData.TradingFooter(
            text: "Simulated prices for gameplay only. No real transactions are executed. Price data powered by Binance."
        ),
        priceTag: "Simulated",
        currencySymbol: "P1X",
        currencyName: "P1X"
    )
}
