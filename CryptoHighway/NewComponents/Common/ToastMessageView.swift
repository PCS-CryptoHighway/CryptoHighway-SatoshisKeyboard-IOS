//
//  ToastMessageView.swift
//  CryptoHighway
//
//  Refined toast — minimalist (Apple/Stripe/Linear language):
//   • Hairline 0.5pt border instead of 1pt
//   • Capsule (32pt corner) — pill geometry, less "card-on-screen"
//   • Compact icon (16pt, regular weight) — no big bold ornament
//   • Monospaced numerics (digits don't shift)
//   • Multi-layer subtle shadow — depth without visual noise
//   • Background blur via .thinMaterial — content peeks through
//

import SwiftUI

struct ToastMessageView: View {
    let title: String
    let message: String
    var icon: String = "info.circle"
    var accentColor: Color = .brand

    var body: some View {
        HStack(spacing: normalizeWidth(10)) {
            // Compact icon — 16pt regular, sits inline
            Image(systemName: icon)
                .font(.system(size: normalize(16), weight: .regular))
                .foregroundStyle(accentColor)
                .frame(width: normalize(20), height: normalize(20))

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                    .lineLimit(1)

                Text(message)
                    .font(.system(size: normalize(11), weight: .medium, design: .monospaced))
                    .foregroundStyle(.colorTextDark.opacity(0.55))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, normalizeWidth(14))
        .padding(.vertical, normalizeHeight(10))
        .background(
            Capsule(style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule(style: .continuous)
                        .fill(Color(hex: "0A1128").opacity(0.55))
                )
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(accentColor.opacity(0.20), lineWidth: 0.5)
                )
                .shadow(color: accentColor.opacity(0.10), radius: 16, y: 4)
                .shadow(color: .black.opacity(0.30), radius: 8, y: 2)
        )
        .padding(.horizontal, normalizeWidth(20))
        .padding(.top, normalizeHeight(6))
    }
}

#Preview {
    ZStack {
        LinearGradient(
            colors: [Color(hex: "0A1128"), Color(hex: "1A2345")],
            startPoint: .top,
            endPoint: .bottom
        ).ignoresSafeArea()

        VStack(spacing: 8) {
            ToastMessageView(
                title: "Drop Multiplier Locked",
                message: "×15.0K stacked  •  streak ×3",
                icon: "scope",
                accentColor: Color(hex: "2DD4A8")
            )
            ToastMessageView(
                title: "Daily Streak Bonus",
                message: "+1K P1X claimed",
                icon: "sparkle",
                accentColor: Color(hex: "2DD4A8")
            )
            ToastMessageView(
                title: "Action Rejected",
                message: "Insufficient P1X for Onegetsu",
                icon: "exclamationmark.triangle",
                accentColor: .colorError
            )
            Spacer()
        }
    }
}
