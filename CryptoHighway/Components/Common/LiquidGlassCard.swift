//
//  LiquidGlassCard.swift
//  CryptoHighway
//
//  Apple Liquid Glass card surface — system-wide reusable modifier.
//  iOS 26 native bottom tab bar / Settings card / Music tab item dilini
//  iOS 17.6 deployment target üzerinde fallback ile yeniden üretir.
//
//  Formül:
//    • RoundedRectangle(cornerRadius:..., style: .continuous) — yumuşak oval
//    • .ultraThinMaterial — system blur backdrop (Metal-optimized)
//    • Tier-aware tint overlay (subtle %5-10)
//    • Wet-glass top-edge highlight (white 0.18→0 gradient stroke)
//    • İnce rim hairline (white 0.06-0.10)
//
//  Tek satırla 12+ card surface'ını standardize eder; her component aynı
//  dili konuşur. iOS 26'da `.glassEffect()` modifier'ına single-line geçiş.
//

import SwiftUI

extension View {
    /// Apple Liquid Glass card surface — continuous corner radius +
    /// system material + tier tint + wet-glass highlight + rim hairline.
    ///
    /// - Parameters:
    ///   - cornerRadius: Yumuşak oval radius (default 14pt — Apple iOS card standardı)
    ///   - tint: Brand/tier color overlay (default clear — neutral glass)
    ///   - tintOpacity: Tint katman alpha (default 0.06 — fısıltı seviye)
    ///   - rimOpacity: Hairline rim alpha (default 0.08 — çok ince edge)
    ///   - showHighlight: Wet-glass top-edge gradient (default true)
    func liquidGlassCard(
        cornerRadius: CGFloat = 14,
        tint: Color = .clear,
        tintOpacity: Double = 0.06,
        rimOpacity: Double = 0.08,
        showHighlight: Bool = true
    ) -> some View {
        self.modifier(
            LiquidGlassCardModifier(
                cornerRadius: cornerRadius,
                tint: tint,
                tintOpacity: tintOpacity,
                rimOpacity: rimOpacity,
                showHighlight: showHighlight
            )
        )
    }
}

private struct LiquidGlassCardModifier: ViewModifier {
    let cornerRadius: CGFloat
    let tint: Color
    let tintOpacity: Double
    let rimOpacity: Double
    let showHighlight: Bool

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return content
            .background(
                shape
                    .fill(.ultraThinMaterial)
                    .overlay(shape.fill(tint.opacity(tintOpacity)))
                    .overlay(
                        Group {
                            if showHighlight {
                                shape.stroke(
                                    LinearGradient(
                                        colors: [
                                            .white.opacity(0.18),
                                            .white.opacity(0.04),
                                            .clear
                                        ],
                                        startPoint: .top,
                                        endPoint: .center
                                    ),
                                    lineWidth: 0.8
                                )
                            }
                        }
                    )
                    .overlay(shape.stroke(.white.opacity(rimOpacity), lineWidth: 0.5))
            )
            .clipShape(shape)
    }
}
