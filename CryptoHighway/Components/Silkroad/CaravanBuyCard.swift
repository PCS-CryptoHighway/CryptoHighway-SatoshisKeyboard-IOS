//
//  CaravanBuyCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.01.2026.
//

import SwiftUI

struct CaravanBuyCard: View {
    let type: CurrencyType
    let amount: String
    let price: String
    let currency: String

    enum CurrencyType {
        case gold, usd

        var icon: String {
            switch self {
            case .gold: return "gold-icon"
            case .usd: return "dolarLayer"
            }
        }
    }
    var body: some View {
        CaravanCardBase(
            price: price,
            currency: currency,
            height: normalizeHeight(105),
            backgroundLayer: {
                Image(type.icon)
                    .resizable()
                    .frame(
                        width: normalizeWidth(type == .gold ? 79 : 57),
                        height: normalizeHeight(type == .gold ? 93 : 94)
                    )
                    .opacity(type == .gold ? 0.2 : 1.0)
            },
            content: {
                ZStack {
                    RoundedRectangle(cornerRadius: normalize(4))
                        .frame(
                            width: normalizeWidth(54),
                            height: normalizeHeight(36)
                        )
                        .foregroundStyle(.colorBackgroundDark)

                    Text(amount)
                        .font(.dmSans(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }
            }
        )
    }
}
