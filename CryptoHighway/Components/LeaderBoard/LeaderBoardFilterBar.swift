import SwiftUI

struct LeaderBoardFilterBar: View {
    let sourceIsCrypto: Bool
    @Binding var period: LBPeriod
    @Binding var module: LBModule
    @Binding var silkroadIconVisibility: Bool
    @Binding var cryptoIconVisibility: Bool
    let onChanged: () -> Void

    // ExpandablePicker hâlâ senin component’in
    private var periodOptions: [PickerOption] {
        [
            .init(
                title: LBPeriod.daily.rawValue,
                action: {
                    period = .daily
                    silkroadIconVisibility = false
                    cryptoIconVisibility = false
                    onChanged()
                }
            ),
            .init(
                title: LBPeriod.weekly.rawValue,
                action: {
                    period = .weekly
                    silkroadIconVisibility = false
                    cryptoIconVisibility = false
                    onChanged()
                }
            ),
            .init(
                title: LBPeriod.monthly.rawValue,
                action: {
                    period = .monthly
                    silkroadIconVisibility = false
                    cryptoIconVisibility = false
                    onChanged()
                }
            ),
        ]
    }

    private var cryptoModuleOptions: [PickerOption] {
        [
            .init(
                title: LBModule.cryptoMarket.rawValue,
                action: {
                    module = .cryptoMarket
                    cryptoIconVisibility = false
                    onChanged()
                }
            )
        ]
    }

    /// LFA-only launch'ta sadece doluyu olan leaderboard modülleri gösterilir.
    /// Post-launch açılan trading-pair (market) ve fun-games (mineRift /
    /// fightArena / mergeFall) modülleri plan §16 dönüşümünde geri döner.
    private static let showLaunchOnlyModules = true

    private var silkroadModuleOptions: [PickerOption] {
        var options: [PickerOption] = []

        if !Self.showLaunchOnlyModules {
            options.append(contentsOf: [
                .init(
                    title: LBModule.mineRift.rawValue,
                    action: {
                        module = .mineRift
                        silkroadIconVisibility = false
                        onChanged()
                    }
                ),
                .init(
                    title: LBModule.fightArena.rawValue,
                    action: {
                        module = .fightArena
                        silkroadIconVisibility = false
                        onChanged()
                    }
                ),
                .init(
                    title: LBModule.mergeFall.rawValue,
                    action: {
                        module = .mergeFall
                        silkroadIconVisibility = false
                        onChanged()
                    }
                ),
                .init(
                    title: LBModule.market.rawValue,
                    action: {
                        module = .market
                        silkroadIconVisibility = false
                        onChanged()
                    }
                ),
            ])
        }

        // Launch-active modules: LFA leaderboard (canlı combo + chain rankings)
        // + Wallet (P1X balance leaderboard).
        options.append(contentsOf: [
            .init(title: LBModule.lfa.rawValue, action: {
                module = .lfa
                silkroadIconVisibility = false
                onChanged()
            }),
            .init(
                title: LBModule.wallet.rawValue,
                action: {
                    module = .wallet
                    silkroadIconVisibility = false
                    onChanged()
                }
            ),
        ])

        return options
    }

    var body: some View {
        HStack(alignment: .top, spacing: normalizeWidth(12)) {
            ExpandablePicker(
                title: module == .wallet ? "All Times" : period.rawValue,
                options: periodOptions
            )
            .disabled(module == .wallet)

            ExpandablePicker(
                title: module.rawValue,
                options: sourceIsCrypto
                    ? cryptoModuleOptions : silkroadModuleOptions
            )
        }
        .padding(.top, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(16))
    }
}
