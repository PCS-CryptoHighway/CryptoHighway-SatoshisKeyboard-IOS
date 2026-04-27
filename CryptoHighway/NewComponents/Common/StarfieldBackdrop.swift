//
//  StarfieldBackdrop.swift
//  CryptoHighway
//
//  Static starfield + radial cyan/blue glow for hero sections. Gives
//  page tops the deep-space "operations from the bridge" feel.
//
//  Earlier version used TimelineView + Canvas at 30fps to twinkle
//  stars. With 8+ surfaces using StarfieldBackdrop simultaneously,
//  the per-frame redraws stacked up and froze the UI on simulator.
//
//  Stripped to pure static geometry — visual identity preserved,
//  zero animation cost.
//

import SwiftUI

struct StarfieldBackdrop: View {
    var starCount: Int = 60
    var height: CGFloat = 180
    /// Cosmic accent — cyan for default ops, orange for daily challenge,
    /// purple for forge, etc. Drives the radial glow tint.
    var accent: Color = Color(hex: "2DD4A8")

    /// Pre-computed star geometry — stable across renders, no per-frame
    /// state. Seeded once via `init`, never mutates.
    private let stars: [Star]

    init(
        starCount: Int = 60,
        height: CGFloat = 180,
        accent: Color = Color(hex: "2DD4A8"),
    ) {
        self.starCount = starCount
        self.height = height
        self.accent = accent
        var seeded: [Star] = []
        seeded.reserveCapacity(starCount)
        for _ in 0..<starCount { seeded.append(Star()) }
        self.stars = seeded
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Deep-space gradient
                LinearGradient(
                    colors: [
                        Color(hex: "020617"),
                        Color(hex: "0A1128"),
                        Color(hex: "020617"),
                    ],
                    startPoint: .top,
                    endPoint: .bottom,
                )

                // Radial accent glow (subtle, sets the page mood)
                RadialGradient(
                    colors: [accent.opacity(0.18), .clear],
                    center: .center,
                    startRadius: 0,
                    endRadius: max(geo.size.width, geo.size.height) * 0.55,
                )

                // Static stars — placed once, no animation
                ForEach(0..<stars.count, id: \.self) { i in
                    let star = stars[i]
                    Circle()
                        .fill(.white.opacity(star.alpha))
                        .frame(width: star.size, height: star.size)
                        .position(
                            x: star.x * geo.size.width,
                            y: star.y * geo.size.height,
                        )
                }

                // Bottom edge fade — soft transition to page content below
                LinearGradient(
                    colors: [.clear, Color.colorTabBar],
                    startPoint: .top,
                    endPoint: .bottom,
                )
                .frame(height: 60)
                .frame(maxHeight: .infinity, alignment: .bottom)
            }
        }
        .frame(height: height)
        .allowsHitTesting(false)
    }

    private struct Star {
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let alpha: Double

        init() {
            x = .random(in: 0...1)
            y = .random(in: 0...1)
            size = .random(in: 0.6...2.4)
            alpha = .random(in: 0.4...0.9)
        }
    }
}
