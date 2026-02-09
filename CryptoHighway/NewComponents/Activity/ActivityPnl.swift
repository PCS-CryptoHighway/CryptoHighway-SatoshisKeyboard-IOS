//
//  ActivityPnl.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.02.2026.
//

import SwiftUI

struct ActivityPnl: View, Equatable {

    let unrealizedPnl: Decimal
    let projectedUsd: String

    static func == (lhs: ActivityPnl, rhs: ActivityPnl) -> Bool {
        return lhs.unrealizedPnl == rhs.unrealizedPnl
            && lhs.projectedUsd == rhs.projectedUsd
    }

    private var pnlColor: Color {
        if unrealizedPnl < 0 {
            return .colorError
        } else if unrealizedPnl > 0 {
            return .colorPrimary1
        } else {
            return .colorTextMutedDark2
        }
    }

    var body: some View {
        HStack {
            Image("pnl_chart")
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(16), height: normalizeHeight(16))
                .foregroundStyle(Color(hex: "20FFEA"))
            Text("PNL")
                .foregroundStyle(Color(hex: "20FFEA"))
                .font(.inter(normalize(14), weight: .bold))

            Text("24h")
                .foregroundStyle(.colorTextMutedDark2)
                .font(.inter(normalize(12), weight: .medium))
                .padding(.leading, normalizeWidth(24))

            Text(
                projectedUsd == "0"
                    ? "?" : formatToShortNumber(projectedUsd)
            )
            .foregroundStyle(pnlColor)
            .font(.inter(normalize(12), weight: .medium))
            .monospacedDigit()
            .contentTransition(
                .numericText(countsDown: unrealizedPnl < 0)
            )
            .animation(.default, value: projectedUsd)

            Circle()
                .frame(width: normalizeWidth(4), height: normalizeWidth(4))
                .foregroundStyle(.colorTextDark.opacity(0.2))

            Text("7d")
                .foregroundStyle(.colorTextMutedDark2)
                .font(.inter(normalize(12), weight: .medium))

            Text(
                projectedUsd == "0"
                    ? "?" : formatToShortNumber(projectedUsd)
            )
            .foregroundStyle(pnlColor)
            .font(.inter(normalize(12), weight: .medium))
            .monospacedDigit()
            .contentTransition(
                .numericText(countsDown: unrealizedPnl < 0)
            )
            .animation(.default, value: projectedUsd)

            Spacer()

            Button {
                //
            } label: {
                Image("CaretRight")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )
                    .foregroundStyle(.colorTextDark.opacity(0.4))
            }

        }
        .padding(.vertical, normalizeHeight(14))
        .padding(.horizontal, normalizeHeight(16))
        .background(
            TransparentBlurView(removeAllFilters: true)
                .blur(radius: 4, opaque: true)
                .background(.white.opacity(0.05))
        )
        .clipShape(.rect(cornerRadius: normalize(16)))
    }
}
