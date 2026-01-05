//
//  CaravanCardBase.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.01.2026.
//

import SwiftUI

struct CaravanCardBase<Content: View, BackgroundLayer: View>: View {
    let price: String
    let currency: String
    let height: CGFloat
    let action: () -> Void

    @ViewBuilder let backgroundLayer: BackgroundLayer
    @ViewBuilder let content: Content

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: normalize(4))
                .frame(width: normalizeWidth(86), height: height)
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "#464646"), Color(hex: "#343232")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            backgroundLayer

            VStack(spacing: 0) {
                content
                    .padding(.top, normalizeHeight(14))

                Text("\(price) \(currency)")
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(11))

                Button(action: action) {
                    Text("BUY")
                        .font(.dmSans(normalize(10), weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color(hex: "#1A7142"), .colorPrimary1,
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .padding(.horizontal, normalizeWidth(10))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(4))
                                .foregroundStyle(.colorSurfaceDark)
                        )
                }
                .padding(.bottom, normalizeHeight(9))
            }
        }
        .frame(width: normalizeWidth(86), height: height)
    }
}

#Preview {
    CaravanBuyCard(type: .gold, amount: "12", price: "10", currency: "$")
}
