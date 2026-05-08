//
//  ActivityPnl.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.02.2026.
//

import SwiftUI

struct ActivityPnl: View, Equatable {
    @EnvironmentObject var router: MainFlowRouter

    let pnl24h: Double
    let pnl7d: Double
    let isLoading: Bool

    // Animasyon için state (Skeleton efekti için)
    @State private var isLoadingAnimation: Bool = false

    static func == (lhs: ActivityPnl, rhs: ActivityPnl) -> Bool {
        return lhs.pnl24h == rhs.pnl24h
            && lhs.pnl7d == rhs.pnl7d
            && lhs.isLoading == rhs.isLoading
    }

    var body: some View {
        Button {
            hapticFeedback()
            router.pushPnlAnalysisView()
        } label: {
            HStack {
                Image("pnl_chart")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(16), height: normalizeHeight(16))
                    .foregroundStyle(.brand)

                Text("PNL")
                    .foregroundStyle(.brand)
                    .font(.inter(normalize(14), weight: .bold))

                // MARK: - 24h Section
                Text("24h")
                    .foregroundStyle(.colorTextMutedDark2)
                    .font(.inter(normalize(12), weight: .medium))
                    .padding(.leading, normalizeWidth(24))

                // Yardımcı view kullanımı
                PnlValueView(value: pnl24h)

                Circle()
                    .frame(width: normalizeWidth(4), height: normalizeWidth(4))
                    .foregroundStyle(.colorTextDark.opacity(0.2))

                // MARK: - 7d Section
                Text("7d")
                    .foregroundStyle(.colorTextMutedDark2)
                    .font(.inter(normalize(12), weight: .medium))

                // Yardımcı view kullanımı (Burada 7d için ayrı bir değeriniz varsa onu göndermelisiniz, şu an aynı datayı kullanıyorsunuz)
                PnlValueView(value: pnl7d)

                Spacer()

                Image("CaretRight")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )
                    .foregroundStyle(.colorTextDark.opacity(0.4))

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
                withAnimation(
                    .easeInOut(duration: 1.0).repeatForever(autoreverses: true)
                ) {
                    isLoadingAnimation = true
                }
            }
            .onDisappear {
                isLoadingAnimation = false
            }
            .onChange(of: isLoading) { _, loading in
                if !loading {
                    withAnimation(.default) {
                        isLoadingAnimation = false
                    }
                }
            }
        }

    }

    // MARK: - PnL Short Format
    private func formatPnlShort(_ v: Double) -> String {
        let abs = Swift.abs(v)
        let sign = v < 0 ? "-" : ""
        if abs >= 1_000_000_000 {
            return "\(sign)\(String(format: "%.1fB", abs / 1_000_000_000))"
        }
        if abs >= 1_000_000 {
            return "\(sign)\(String(format: "%.1fM", abs / 1_000_000))"
        }
        if abs >= 1_000 {
            return "\(sign)\(String(format: "%.1fK", abs / 1_000))"
        }
        return String(format: "%.2f", v)
    }

    // MARK: - Helper View (Değer veya Loading Gösterir)
    @ViewBuilder
    func PnlValueView(value: Double) -> some View {
        if isLoading {
            // Loading State (Skeleton)
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.3))
                .frame(width: normalizeWidth(40), height: normalizeHeight(12))
                .opacity(isLoadingAnimation ? 0.3 : 0.7)
        } else {
            let color: Color =
                value < 0
                ? .colorError
                : (value > 0 ? .colorPrimary1 : .colorTextMutedDark2)
            // 2026-05-02 — Number short format (1128421.27 → 1.1M).
            // Eski %.2f format taşan büyük sayıları olduğu gibi gösteriyordu.
            Text(formatPnlShort(value))
                .foregroundStyle(color)
                .font(.system(size: normalize(12), weight: .semibold, design: .monospaced))
                .monospacedDigit()
                .contentTransition(
                    .numericText(countsDown: value < 0)
                )
                .animation(.default, value: value)
        }
    }
}
