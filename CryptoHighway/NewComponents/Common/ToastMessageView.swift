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
    var accentColor: Color = Color.rdlVurgu

    // Kuşanılan doktrin = ince kimlik imzası; kuşanma yoksa NÖTR (strip yok,
    // sıfır ek iz). Kanonik okuma deseni (IdentityTitleNameplate emsali).
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            // Compact icon — 16pt regular, sits inline
            Image(systemName: icon)
                .font(.system(size: normalize(16), weight: .regular))
                .foregroundStyle(accentColor)
                .frame(width: normalize(20), height: normalize(20))

            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                    .lineLimit(1)

                Text(message)
                    .font(.system(size: normalize(11), weight: .medium, design: .monospaced))
                    .foregroundStyle(Color.rdlSoluk)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(8))
        .background(
            Capsule(style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule(style: .continuous)
                        .fill(Color.rdlDerinlik.opacity(0.45))
                )
                .overlay(
                    Capsule(style: .continuous)
                        .strokeBorder(accentColor.opacity(0.20), lineWidth: 0.5)
                )
                .shadow(color: accentColor.opacity(0.10), radius: 16, y: 4)
                .shadow(color: Color.rdlGolge(0.30), radius: 8, y: 2)
        )
        // Kuşanılan doktrin imzası: ince sol accent şeridi (statik, inset hairline).
        // İçerik layout'unu kaydırmaz, semantik accentColor'ı (hata rengi vb.) ezmez.
        // worn == nil ise render YOK → NÖTR, ek iz sıfır.
        .overlay(alignment: .leading) {
            if let worn {
                Capsule(style: .continuous)
                    .fill(worn.accent.opacity(0.5))
                    .frame(width: normalize(2.5))
                    .padding(.vertical, normalizeHeight(6))
                    .padding(.leading, normalizeWidth(4))
                    .allowsHitTesting(false)
            }
        }
        .padding(.horizontal, normalizeWidth(20))
        .padding(.top, normalizeHeight(6))
    }
}

#Preview {
    ZStack {
        LinearGradient(
            colors: [Color.rdlDerinlik, Color.rdlZemin],
            startPoint: .top,
            endPoint: .bottom
        ).ignoresSafeArea()

        VStack(spacing: 8) {
            ToastMessageView(
                title: "Drop Multiplier Locked",
                message: "15.0Kx stacked  •  streak 3x",
                icon: "scope",
                accentColor: Color.brandCyan
            )
            ToastMessageView(
                title: "Daily Streak Bonus",
                message: "+$10 claimed",
                icon: "sparkle",
                accentColor: Color.brandCyan
            )
            ToastMessageView(
                title: "Action Rejected",
                message: "Not enough Virtual $ for Onegetsu",
                icon: "exclamationmark.triangle",
                accentColor: Color.rdlZararCH
            )
            Spacer()
        }
    }
}
