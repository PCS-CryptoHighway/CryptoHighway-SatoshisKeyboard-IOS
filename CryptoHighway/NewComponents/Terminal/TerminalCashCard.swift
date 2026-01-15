//
//  TerminalCashCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

struct TerminalCashCard: View {
    var body: some View {
        Button(action: {}) {

            HStack {

                Circle()
                    .foregroundStyle(Color(hex: "0E7471"))
                    .frame(
                        width: normalizeWidth(32),
                        height: normalizeWidth(32)
                    )
                VStack(alignment: .leading) {
                    HStack(spacing: 0) {
                        Text("$CASH")
                            .font(
                                .inter(normalize(13), weight: .semibold)
                            )
                            .foregroundStyle(Color(hex: "FFFFFF"))
                    }
                    HStack {
                        Image("Wallet")
                            .resizable()
                            .renderingMode(.template)
                            .foregroundStyle(.colorTextMutedDark)
                            .frame(
                                width: normalizeWidth(10),
                                height: normalizeWidth(10)
                            )
                        Text("12")
                            .font(
                                .inter(normalize(11), weight: .regular)
                            )
                            .foregroundStyle(Color(hex: "FFFFFF"))
                    }
                }

                Spacer()

                VStack {
                    Text("4")
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(Color(hex: "FFFFFF"))

                    Text("~34000 (-%0,03)")
                        .font(
                            .inter(normalize(11), weight: .regular)
                        )
                        .foregroundStyle(Color(hex: "787D8F"))
                }
            }
            .padding(.vertical, normalizeHeight(12))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                ZStack {
                    UnevenRoundedRectangle(
                        topLeadingRadius: normalize(12),
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: normalize(12)
                    )
                    .fill(Color(hex: "020E14"))
                    UnevenRoundedRectangle(
                        topLeadingRadius: normalize(12),
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: normalize(12)
                    )
                    .stroke(
                        Color(hex: "FFFFFF").opacity(0.05),
                        lineWidth: 0.5
                    )
                }
            )
            .overlay(alignment: .top) {
                Button(action: {}) {
                    ZStack {
                        Image("swapButtonActive")
                            .resizable()
                            .frame(
                                width: normalizeWidth(20),
                                height: normalizeWidth(20)
                            )
                        Image("ArrowsDownUp2")
                            .resizable()
                            .renderingMode(.template)
                            .frame(
                                width: normalizeWidth(20),
                                height: normalizeWidth(20)
                            )
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "00E6CF"),
                                        Color(hex: "FFFFFF"),
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    }
                    .offset(y: -normalizeHeight(10))
                }
            }
        }
    }
}
