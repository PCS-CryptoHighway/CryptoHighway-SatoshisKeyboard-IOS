//
//  PurchaseSuccessBadge.swift
//  CryptoHighway
//
//  Dalga 4 P2 — satın alma tamamlama töreni ÜÇLEMESİNİN paylaşılan kalıbı
//  (eleştirmen sentezi): abonelik/pack grant-reveal, Founder rail başarı
//  sahnesi, Gold onayı hep aynı dilden konuşur. FounderPeakCardHost
//  successContent'inden parametrik çıkarım.
//
//  Kural: one-shot spring/opacity — repeatForever yok; kutlama exclusion
//  zincirine kayıt GEREKMEZ (window-level host değil, kart-içi state swap;
//  kullanıcı zaten ekranda). Transient @State — ekran kapanırsa düşer.
//

import SwiftUI

struct PurchaseSuccessBadge: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let accent: Color
    let title: String
    var subtitle: String? = nil
    var lines: [String] = []

    var body: some View {
        VStack(spacing: normalizeHeight(8)) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: normalize(40), weight: .black))
                .foregroundStyle(accent)
                .transition(.scale(scale: 0.6).combined(with: .opacity))

            Text(title)
                .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .black))
                .tracking(1.5)
                .foregroundStyle(Color.rdlMetin)
                .multilineTextAlignment(.center)

            if let subtitle {
                Text(subtitle)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .multilineTextAlignment(.center)
            }

            if !lines.isEmpty {
                VStack(spacing: 2) {
                    ForEach(lines, id: \.self) { line in
                        Text(line)
                            .font(.system(size: normalize(10), weight: .semibold, design: .monospaced))
                            .foregroundStyle(Color.rdlMetin.opacity(0.65))
                    }
                }
                .padding(.top, 2)
            }
        }
        .padding(.vertical, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(16))
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Kart-içi başarı overlay'i (tier kartları / starter pack)

struct PurchaseSuccessOverlay: ViewModifier {
    let active: Bool
    let accent: Color
    let title: String
    var subtitle: String? = nil
    var lines: [String] = []
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        content.overlay {
            if active {
                RoundedRectangle(cornerRadius: normalize(cornerRadius))
                    .fill(Color.rdlDerinlik.opacity(0.96))
                    .overlay(
                        PurchaseSuccessBadge(
                            accent: accent,
                            title: title,
                            subtitle: subtitle,
                            lines: lines
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(cornerRadius))
                            .strokeBorder(accent.opacity(0.45), lineWidth: 1)
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))
            }
        }
    }
}

extension View {
    /// Satın alma başarısında kartın üstüne 2.2s'lik grant-reveal sahnesi.
    func purchaseSuccessOverlay(
        active: Bool,
        accent: Color,
        title: String,
        subtitle: String? = nil,
        lines: [String] = [],
        cornerRadius: CGFloat = 16
    ) -> some View {
        modifier(PurchaseSuccessOverlay(
            active: active,
            accent: accent,
            title: title,
            subtitle: subtitle,
            lines: lines,
            cornerRadius: cornerRadius
        ))
    }
}
