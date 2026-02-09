//
//  ActivityActionButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.02.2026.
//

import SwiftUI

struct ActivityItemButton: View {
    let icon: String
    let text: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: normalizeHeight(8)) {
                Image(icon)
                    .resizable()
                    .frame(
                        width: normalizeHeight(24),
                        height: normalizeHeight(24)
                    )

                Text(text)
                    .foregroundStyle(.colorTextDark.opacity(0.8))
                    .font(.inter(normalize(12), weight: .medium))
            }
            .frame(width: normalizeWidth(72))
            .padding(.vertical, normalizeHeight(8))
            .background {
                TransparentBlurView(removeAllFilters: true)
                    .blur(radius: 4, opaque: true)
                    .background(.white.opacity(0.05))
            }
            .clipShape(RoundedRectangle(cornerRadius: normalize(10)))
            .overlay(
                RoundedRectangle(cornerRadius: normalize(10))
                    .stroke(.white.opacity(0.1), lineWidth: 1)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}
