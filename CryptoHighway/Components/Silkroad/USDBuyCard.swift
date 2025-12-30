//
//  USDBuyCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 11.09.2025.
//

import SwiftUI

struct USDBuyCard: View {
    var usdCount: String
    var ucsPrice: String
    var ucsCurrency: String
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: normalize(4))
                .frame(width: normalizeWidth(86), height: normalizeHeight(105))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "#464646"), Color(hex: "#343232")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            Image("dolarLayer")
                .resizable()
                .frame(width: normalizeWidth(57), height: normalizeHeight(94))

            VStack {
                ZStack {
                    RoundedRectangle(cornerRadius: normalize(4))
                        .frame(
                            width: normalizeWidth(54),
                            height: normalizeHeight(36)
                        )
                        .foregroundStyle(.colorBackgroundDark)

                    Text(usdCount)
                        .font(.dmSans(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                }
                .offset(y: normalizeHeight(1))

                Text("\(ucsPrice) \(ucsCurrency)")
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .offset(y: normalizeHeight(2))

                Button {
                    //
                } label: {
                    ZStack {
                        RoundedRectangle(cornerRadius: normalize(4))
                            .frame(
                                width: normalizeWidth(40),
                                height: normalizeHeight(16)
                            )
                            .foregroundStyle(.colorSurfaceDark)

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
                    }
                }
            }
        }
    }
}
