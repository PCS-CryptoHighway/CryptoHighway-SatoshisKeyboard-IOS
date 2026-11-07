//
//  HoloFrame.swift
//  CryptoHighway
//
//  Sci-fi holo frame — corner brackets + subtle accent glow + optional
//  HUD label. Wraps content cards to give them an Operations Console
//  feel. Brand: laser cyan + laser blue, monospaced HUD aesthetic.
//
//  Earlier version included repeatForever scan-line + pulse animations
//  that caused SwiftUI AttributeGraph cycle warnings when the modifier
//  was applied to many cards simultaneously (Daily Challenge, Rewards,
//  UserStats, etc). Animations stripped — visual identity preserved
//  via corner brackets + accent stroke.
//
//  Usage:
//    YourCard()
//      .holoFrame(accent: .cyan, label: "DAILY OP")
//

import SwiftUI

enum HoloAccent {
    case cyan       // brand laser teal
    case orange     // focus heat
    case purple     // ultimate flow
    case red        // primal warning

    var color: Color {
        switch self {
        case .cyan:   return Color.brandCyan
        case .orange: return Color.brandAmber
        case .purple: return Color.brandPurple
        case .red:    return Color.brandRed
        }
    }
}

struct HoloFrame<Content: View>: View {
    let accent: HoloAccent
    let label: String?
    let cornerLength: CGFloat
    @ViewBuilder let content: () -> Content

    init(
        accent: HoloAccent = .cyan,
        label: String? = nil,
        cornerLength: CGFloat = 14,
        @ViewBuilder content: @escaping () -> Content,
    ) {
        self.accent = accent
        self.label = label
        self.cornerLength = cornerLength
        self.content = content
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Inner background — subtle accent glow
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(accent.color.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(accent.color.opacity(0.18), lineWidth: 0.5)
                )

            // Content
            content()

            // Corner brackets — 4 corners, sci-fi HUD style
            cornerBrackets

            // Optional HUD label — top-left "DAILY OP" type tag
            if let label = label {
                Text(label)
                    .font(.system(size: 9, weight: .black, design: .monospaced))
                    .foregroundStyle(accent.color)
                    .skHarfAraligi(2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        Capsule().fill(Color.rdlZemin)
                    )
                    .overlay(
                        Capsule().stroke(accent.color.opacity(0.5), lineWidth: 0.5)
                    )
                    .offset(x: 12, y: -6)
                    .skTekSatir()
            }
        }
    }

    // MARK: - Corner Brackets (static, no animations)

    private var cornerBrackets: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let len = cornerLength
            let lw: CGFloat = 1.5
            let opacity: Double = 0.85

            ZStack {
                Path { p in
                    p.move(to: CGPoint(x: 0, y: len))
                    p.addLine(to: CGPoint(x: 0, y: 0))
                    p.addLine(to: CGPoint(x: len, y: 0))
                }
                .stroke(accent.color.opacity(opacity), lineWidth: lw)

                Path { p in
                    p.move(to: CGPoint(x: w - len, y: 0))
                    p.addLine(to: CGPoint(x: w, y: 0))
                    p.addLine(to: CGPoint(x: w, y: len))
                }
                .stroke(accent.color.opacity(opacity), lineWidth: lw)

                Path { p in
                    p.move(to: CGPoint(x: 0, y: h - len))
                    p.addLine(to: CGPoint(x: 0, y: h))
                    p.addLine(to: CGPoint(x: len, y: h))
                }
                .stroke(accent.color.opacity(opacity), lineWidth: lw)

                Path { p in
                    p.move(to: CGPoint(x: w - len, y: h))
                    p.addLine(to: CGPoint(x: w, y: h))
                    p.addLine(to: CGPoint(x: w, y: h - len))
                }
                .stroke(accent.color.opacity(opacity), lineWidth: lw)
            }
        }
        .allowsHitTesting(false)
    }
}

extension View {
    /// Wraps the view in a sci-fi `HoloFrame` — corner brackets + accent
    /// glow. Optional `label` shows a HUD tag above the top-left corner.
    func holoFrame(accent: HoloAccent = .cyan, label: String? = nil) -> some View {
        HoloFrame(accent: accent, label: label) { self }
    }
}
