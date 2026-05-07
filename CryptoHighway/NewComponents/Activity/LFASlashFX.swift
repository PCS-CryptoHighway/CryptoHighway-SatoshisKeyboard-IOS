//
//  LFASlashFX.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 19.03.2026.
//

import SwiftUI

// MARK: - Slash Theme

enum LFASlashTheme: Equatable {
    case defaultTheme
    case mugetsu  // White line + dark bg flash (Karanlık Usta)

    static let defaultLine: Color = .brand
    static let defaultGlow: Color = Color.brand.opacity(0.55)

    var hasDarkFlash: Bool {
        switch self {
        case .mugetsu: return false  // Laser-Focus-AGAIN: white flash, not dark
        case .defaultTheme: return false
        }
    }

    var hasWhiteFlash: Bool {
        switch self {
        case .mugetsu: return true
        case .defaultTheme: return false
        }
    }
}

// MARK: - Particle Model

private struct SlashParticle: Identifiable {
    let id = UUID()
    let xRatio: CGFloat
    let yRatio: CGFloat
    let lengthRatio: CGFloat  // Bir kez hesaplanır; re-layout tetiklemez.
    let isForwardSlash: Bool  // true = /, false = \
    let lineColor: Color
    let glowColor: Color
    let hasDarkFlash: Bool
}

/// Maksimum aynı anda görünen slash partikülü.
/// Sınır üstünde en eskisi düşürülür — O(1) FIFO + FPS koruması.
private let MAX_SLASH_PARTICLES = 6

// MARK: - Overlay View

struct LFASlashOverlay: View {
    @EnvironmentObject var lfaStore: LFAStore
    @State private var particles: [SlashParticle] = []
    @State private var darkFlashOpacity: Double = 0

    private var theme: LFASlashTheme {
        let hasMugetsu = lfaStore.items.contains { $0.name.lowercased().contains("mugetsu") }
        return hasMugetsu ? .mugetsu : .defaultTheme
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if darkFlashOpacity > 0 {
                    // 2026-05-07 — Glass dilinde flash %32 saldırgandı; %15'e
                    // düşürüldü. Tap'in vurma hissini hala verir, ama Liquid
                    // Glass card'ın subtle dokusunu bozmaz.
                    (theme.hasWhiteFlash ? Color.white : Color.black)
                        .opacity(darkFlashOpacity * 0.15)
                        .ignoresSafeArea()
                }

                ForEach(particles) { p in
                    SlashLineView(particle: p, containerSize: geo.size)
                }
            }
            .onChange(of: lfaStore.slashTrigger) { _, _ in
                spawnSlash(in: geo.size)
            }
        }
        .allowsHitTesting(false)
    }

    private func spawnSlash(in size: CGSize) {
        let t = theme
        let colors: (line: Color, glow: Color)
        if t == .mugetsu {
            colors = (.black, .white.opacity(0.3))
        } else {
            colors = (LFASlashTheme.defaultLine, LFASlashTheme.defaultGlow)
        }

        let particle = SlashParticle(
            xRatio: CGFloat.random(in: 0.15...0.85),
            yRatio: CGFloat.random(in: 0.22...0.75),
            lengthRatio: CGFloat.random(in: 0.10...0.30),
            isForwardSlash: lfaStore.slashTrigger % 2 == 0,
            lineColor: colors.line,
            glowColor: colors.glow,
            hasDarkFlash: t.hasDarkFlash
        )

        // Cap: en eski partikülü FIFO düşür (hızlı tap burst'ünde GPU yükünü sabit tutar).
        if particles.count >= MAX_SLASH_PARTICLES {
            particles.removeFirst()
        }
        particles.append(particle)

        if t.hasDarkFlash || t.hasWhiteFlash {
            withAnimation(.easeOut(duration: 0.05)) { darkFlashOpacity = 1 }
            withAnimation(.easeIn(duration: 0.25).delay(0.06)) { darkFlashOpacity = 0 }
        }

        // Ömür sonu temizliği — cap erken düşürmediyse 0.55s sonra kaldır.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
            if let idx = particles.firstIndex(where: { $0.id == particle.id }) {
                particles.remove(at: idx)
            }
        }
    }
}

// MARK: - Single Slash Line

private struct SlashLineView: View {
    let particle: SlashParticle
    let containerSize: CGSize

    @State private var appear = false

    private var angle: Double { particle.isForwardSlash ? -50 : 50 }
    // Stored ratio ile tek seferlik hesap — re-render'da random yok, re-layout tetiklenmiyor.
    private var length: CGFloat { containerSize.height * particle.lengthRatio }
    private var x: CGFloat { containerSize.width * particle.xRatio }
    private var y: CGFloat { containerSize.height * particle.yRatio }

    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [
                        .clear,
                        particle.lineColor,
                        particle.lineColor,
                        .clear,
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: 1.5, height: length)
            // Tek shadow — GPU yükü yarıya iner; görsel fark minimum.
            .shadow(color: particle.glowColor, radius: 10)
            .rotationEffect(.degrees(angle))
            .scaleEffect(x: 1, y: appear ? 1 : 0)
            .opacity(appear ? 1 : 0)
            .position(x: x, y: y)
            .onAppear {
                withAnimation(.easeOut(duration: 0.07)) { appear = true }
                withAnimation(.easeIn(duration: 0.3).delay(0.18)) { appear = false }
            }
    }
}
