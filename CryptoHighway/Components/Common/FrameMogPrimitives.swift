//
//  FrameMogPrimitives.swift
//  CryptoHighway
//
//  Shared building blocks for "maxi-minimalist frame mogging" applied
//  across LFA pop-ups. The visual language is the same in every place:
//  tier-color stroke draw-in, top hairline scan-sweep, corner diamond
//  gems, and continuous numeric count-up. These primitives live here so
//  the LFA pop-ups stay coherent without duplicating the same 30 lines.
//

import SwiftUI

// MARK: - CountingText

/// Animatable text wrapper for continuous numeric count-up. SwiftUI
/// interpolates `value` frame-by-frame during a `withAnimation` block
/// (Double is Animatable; the explicit `animatableData` override drives
/// `body` re-evaluation each step). Without this wrapper a plain
/// `@State Double` would jump straight to its final value with no
/// visible counting.
struct CountingText: View, Animatable {
    var value: Double
    let formatter: (Double) -> String
    let font: Font
    let color: Color

    var animatableData: Double {
        get { value }
        set { value = newValue }
    }

    var body: some View {
        Text(formatter(value))
            .font(font)
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }
}

// MARK: - FrameMogCornerGem

/// Corner signature gem — same diamond geometry as TierFrameView.GemDiamond
/// (intentional duplicate; that one is private to TierFrameView and a
/// refactor would force a public surface for a 10-line shape). Used in
/// sets of four to stamp the corners of a "frame mogged" pop-up after
/// the stroke draws in.
struct FrameMogCornerGem: View {
    let color: Color
    let size: CGFloat

    var body: some View {
        Canvas { context, canvasSize in
            let cx = canvasSize.width / 2
            let cy = canvasSize.height / 2
            var path = Path()
            path.move(to: CGPoint(x: cx, y: 0))
            path.addLine(to: CGPoint(x: canvasSize.width, y: cy))
            path.addLine(to: CGPoint(x: cx, y: canvasSize.height))
            path.addLine(to: CGPoint(x: 0, y: cy))
            path.closeSubpath()

            context.fill(path, with: .color(color))

            var highlight = Path()
            highlight.move(to: CGPoint(x: cx, y: 0))
            highlight.addLine(to: CGPoint(x: canvasSize.width, y: cy))
            highlight.addLine(to: CGPoint(x: cx, y: cy))
            highlight.closeSubpath()
            context.fill(highlight, with: .color(.white.opacity(0.35)))
        }
        .frame(width: size, height: size)
    }
}
