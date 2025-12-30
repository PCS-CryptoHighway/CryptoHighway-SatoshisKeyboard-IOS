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

    private var silkroadModuleOptions: [PickerOption] {
        [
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
            .init(
                title: LBModule.wallet.rawValue,
                action: {
                    module = .wallet
                    silkroadIconVisibility = false
                    onChanged()
                }
            ),
            .init(title: LBModule.lfa.rawValue, action: {
                module = .lfa
                silkroadIconVisibility = false
                onChanged()
            })
        ]
    }

    var body: some View {
        HStack(alignment: .top) {
            ExpandablePicker(
                title: module == .wallet ? "All Times" : period.rawValue,
                iconName: "Calendar",
                iconVisibility: $silkroadIconVisibility,
                options: periodOptions
            )
            .disabled(module == .wallet)

            ExpandablePicker(
                title: module.rawValue,
                iconName: "DiamondsFour",
                iconVisibility: $cryptoIconVisibility,
                options: sourceIsCrypto
                    ? cryptoModuleOptions : silkroadModuleOptions
            )

            Spacer()

            Image(sourceIsCrypto ? "cryptohighway" : "CaretDownFill")
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                .foregroundStyle(.colorTextMutedDark2)
                .padding(.vertical, normalizeHeight(7))
                .padding(.horizontal, normalizeWidth(12))
                .overlay(alignment: .bottom) {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(
                            sourceIsCrypto ? .colorPrimary2 : .colorPrimary1
                        )
                }
        }
        .padding(.top, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(16))
    }
}
