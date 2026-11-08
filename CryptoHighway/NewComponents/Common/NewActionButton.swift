//
//  NewActionButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

struct NewActionButton: View {
    var name: String
    /// X60 · ikon yuvası (549 · Streak PLAY elle çiziliyordu). `nil` = bugünkü tuş.
    var ikon: String? = nil
    var backgroundColor: Color = Color.aksiyonZemini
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

                // X60 (549 bulgusu B2) · yazı ve köşe ölçekli: komşu öğeler `normalize()`
                // ile küçülürken ham 16 pt SE'de orantısız büyük kalıyordu.
                HStack(spacing: normalizeWidth(6)) {
                    if let ikon {
                        Image(systemName: ikon)
                            .font(.system(size: normalize(14), weight: .semibold))
                    }
                    Text(name)
                        .font(.inter(normalize(16), weight: .semibold))
                }
                .foregroundStyle(Color.inkOnAccent)
                .opacity(isLoading ? 0 : 1)
            }
            .padding(.vertical, normalizeHeight(12))
            // X60 · birincil eylem 44 pt (SE'de ölçekli payla 30 pt'ye düşüyordu).
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .foregroundStyle(
                        backgroundColor.opacity(isLoading ? 0.6 : 1.0)
                    )
            )
        }
        .buttonStyle(LFAPressStyle())
        .disabled(isLoading)
    }
}
