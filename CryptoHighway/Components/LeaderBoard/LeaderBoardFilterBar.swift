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

    // 2026-05-04 — 6 leaderboard modülü dropdown'da. market + lfa backend'de
    // gerçek score logic ile çalışır; streak / dailyChallenge / achievements /
    // wallet stub (boş response, "No rankings yet" empty state). Gerçek score
    // logic post-launch eklenir.
    private var moduleOptions: [PickerOption] {
        LBModule.allCases.map { mod in
            PickerOption(title: mod.rawValue, action: {
                module = mod
                silkroadIconVisibility = false
                cryptoIconVisibility = false
                onChanged()
            })
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: normalizeWidth(12)) {
            ExpandablePicker(
                title: period.rawValue,
                options: periodOptions
            )

            ExpandablePicker(
                title: module.rawValue,
                options: moduleOptions
            )
        }
        .padding(.top, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(16))
    }
}
