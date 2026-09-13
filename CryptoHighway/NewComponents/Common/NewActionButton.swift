//
//  NewActionButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

struct NewActionButton: View {
    var name: String
    var backgroundColor: Color = Color(hex: "0E7471")
    var isLoading: Bool = false
    /// Default `.medium` haptic'i kapatmak için. Çağıran tarafın kendi
    /// haptic mantığı varsa false geçer (örn. TerminalActionPanel heavy + success).
    var emitDefaultHaptic: Bool = true
    var action: () -> Void = {}

    var body: some View {
        Button(action: {
            if !isLoading {
                if emitDefaultHaptic, SFXManager.shared.hapticEnabled {
                    let generator = UIImpactFeedbackGenerator(style: .medium)
                    generator.impactOccurred()
                }
                action()
            }
        }) {
            ZStack {
                if isLoading {
                    ProgressView()
                        .tint(Color.inkOnAccent)
                }

                Text(name)
                    .font(.inter(16, weight: .semibold))
                    .foregroundStyle(Color.inkOnAccent)
                    .opacity(isLoading ? 0 : 1)
            }
            .padding(.vertical, normalizeHeight(12))
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .foregroundStyle(
                        backgroundColor.opacity(isLoading ? 0.6 : 1.0)
                    )
            )
        }
        .buttonStyle(LFAPressStyle())
        .disabled(isLoading)
    }
}
