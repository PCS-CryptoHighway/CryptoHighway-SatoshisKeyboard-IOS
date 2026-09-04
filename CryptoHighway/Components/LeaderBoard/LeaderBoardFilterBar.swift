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

    // 2026-05-04 — modüller dropdown'da; `LBModule.allCases` tek kaynak.
    // 2026-09-04 İÇ-A3 — ölü üçlü (dailyChallenge / achievements / wallet)
    // enum'dan söküldü; burada seçilebilen her tahta sunucuda DOLAR
    // (lfa · market · streak · mindLeague).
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
