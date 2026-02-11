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
    
    // Animasyon için state (Skeleton efekti için)
    @State private var isLoadingAnimation: Bool = false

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

            // MARK: - 24h Section
            Text("24h")
                .foregroundStyle(.colorTextMutedDark2)
                .font(.inter(normalize(12), weight: .medium))
                .padding(.leading, normalizeWidth(24))

            // Yardımcı view kullanımı
            PnlValueView(value: projectedUsd, color: pnlColor, isNegative: unrealizedPnl < 0)

            Circle()
                .frame(width: normalizeWidth(4), height: normalizeWidth(4))
                .foregroundStyle(.colorTextDark.opacity(0.2))

            // MARK: - 7d Section
            Text("7d")
                .foregroundStyle(.colorTextMutedDark2)
                .font(.inter(normalize(12), weight: .medium))

            // Yardımcı view kullanımı (Burada 7d için ayrı bir değeriniz varsa onu göndermelisiniz, şu an aynı datayı kullanıyorsunuz)
            PnlValueView(value: projectedUsd, color: pnlColor, isNegative: unrealizedPnl < 0)

            Spacer()

            Button {
                // Action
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
        .onAppear {
            // Skeleton animasyonunu başlat
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                isLoadingAnimation = true
            }
        }
    }

    // MARK: - Helper View (Değer veya Loading Gösterir)
    @ViewBuilder
    func PnlValueView(value: String, color: Color, isNegative: Bool) -> some View {
        if value == "0" || value.isEmpty {
            // Loading State (Skeleton)
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.3))
                .frame(width: normalizeWidth(40), height: normalizeHeight(12))
                // Yanıp sönme efekti
                .opacity(isLoadingAnimation ? 0.3 : 0.7)
        } else {
            // Data State
            Text(formatToShortNumber(value))
                .foregroundStyle(color)
                .font(.inter(normalize(12), weight: .medium))
                .monospacedDigit()
                .contentTransition(
                    .numericText(countsDown: isNegative)
                )
                .animation(.default, value: value)
        }
    }
}
