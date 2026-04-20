//
//  ToastMessageView.swift
//  CryptoHighway
//

import SwiftUI

struct ToastMessageView: View {
    let title: String
    let message: String
    var icon: String = "info.circle.fill"
    var accentColor: Color = .brand

    var body: some View {
        HStack(spacing: normalizeWidth(12)) {
            Image(systemName: icon)
                .font(.system(size: normalize(24), weight: .semibold))
                .foregroundStyle(accentColor)

            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(title)
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)

                Text(message)
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
            }

            Spacer()
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(14))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.colorTabBar.opacity(0.95))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(accentColor.opacity(0.3), lineWidth: 1)
                )
                .shadow(color: accentColor.opacity(0.15), radius: 12)
        )
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(8))
    }
}

#Preview {
    ZStack {
        Color.colorTabBar.ignoresSafeArea()

        VStack(spacing: 12) {
            ToastMessageView(
                title: "Position Opened",
                message: "SOLUSD Attack position opened",
                icon: "checkmark.circle.fill",
                accentColor: .brand
            )
            ToastMessageView(
                title: "Streak Executed",
                message: "3 positions opened from streak",
                icon: "bolt.fill",
                accentColor: Color(hex: "2DD4A8")
            )
            ToastMessageView(
                title: "Action Rejected",
                message: "Not enough P1X for Onegetsu",
                icon: "exclamationmark.triangle.fill",
                accentColor: .colorError
            )
            Spacer()
        }
    }
}
