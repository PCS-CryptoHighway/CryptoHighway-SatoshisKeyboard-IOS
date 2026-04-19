//
//  ItemDropPopup.swift
//  CryptoHighway
//
//  LFA item drop popup — tier-based animations (Basic → Primal Ancient)
//

import SwiftUI

struct ItemDropPopup: View {
    let dropType: DropType
    let itemName: String
    let tier: ItemTier
    let onDismiss: () -> Void

    @State private var showContent = false
    @State private var showParticles = false
    @State private var overlayOpacity: Double = 0
    @State private var itemScale: CGFloat = 0.3
    @State private var textOpacity: Double = 0

    var body: some View {
        ZStack {
            // Overlay
            Color.black.opacity(overlayOpacity)
                .ignoresSafeArea()
                .onTapGesture {
                    if dropType != .primalAncient {
                        onDismiss()
                    }
                }

            switch dropType {
            case .basic:
                basicDrop
            case .normal:
                normalDrop
            case .paragon:
                paragonDrop
            case .ancient:
                ancientDrop
            case .primalAncient:
                primalAncientDrop
            }
        }
        .onAppear { startAnimation() }
    }

    // MARK: - Basic Drop (toast)

    private var basicDrop: some View {
        VStack {
            if showContent {
                HStack(spacing: 8) {
                    Image(systemName: "gift.fill")
                        .foregroundStyle(Color(hex: "FFD700"))
                    Text("1x Gold earned!")
                        .font(.inter(normalize(14), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    Capsule().fill(Color(hex: "1F2937"))
                        .overlay(Capsule().stroke(Color(hex: "FFD700").opacity(0.3), lineWidth: 1))
                )
                .transition(.move(edge: .top).combined(with: .opacity))
            }
            Spacer()
        }
        .padding(.top, normalizeHeight(60))
    }

    // MARK: - Normal Drop (medium popup)

    private var normalDrop: some View {
        VStack(spacing: normalizeHeight(16)) {
            TierFrameView(tier: .standard, size: .large) {
                Image(systemName: "sparkles")
                    .font(.system(size: 28))
                    .foregroundStyle(.white)
            }
            .scaleEffect(itemScale)

            if textOpacity > 0 {
                VStack(spacing: 4) {
                    Text("Normal Drop")
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                    Text(itemName)
                        .font(.inter(normalize(18), weight: .bold))
                        .foregroundStyle(.white)
                }
                .opacity(textOpacity)
            }
        }
    }

    // MARK: - Paragon Drop

    private var paragonDrop: some View {
        ZStack {
            if showParticles {
                ForgeParticles(color: Color(hex: "60A5FA"), count: 20)
            }

            VStack(spacing: normalizeHeight(16)) {
                TierFrameView(tier: .paragon, size: .hero) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 40))
                        .foregroundStyle(Color(hex: "60A5FA"))
                }
                .scaleEffect(itemScale)

                if textOpacity > 0 {
                    VStack(spacing: 6) {
                        Text("PARAGON DROP!")
                            .font(.inter(normalize(22), weight: .black))
                            .foregroundStyle(Color(hex: "60A5FA"))
                        Text(itemName)
                            .font(.inter(normalize(16), weight: .bold))
                            .foregroundStyle(Color(hex: "60A5FA"))
                    }
                    .opacity(textOpacity)
                }
            }
        }
    }

    // MARK: - Ancient Drop

    private var ancientDrop: some View {
        ZStack {
            // Orange flame background
            if showParticles {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(hex: "F97316").opacity(0.4), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 200
                        )
                    )
                    .frame(width: 400, height: 400)

                ForgeParticles(color: Color(hex: "FB923C"), count: 25)
            }

            VStack(spacing: normalizeHeight(16)) {
                TierFrameView(tier: .ancient, size: .hero) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(Color(hex: "FB923C"))
                }
                .scaleEffect(itemScale)

                if textOpacity > 0 {
                    VStack(spacing: 6) {
                        Text("ANCIENT DROP!")
                            .font(.inter(normalize(24), weight: .black))
                            .foregroundStyle(Color(hex: "FB923C"))
                        Text(itemName)
                            .font(.inter(normalize(16), weight: .bold))
                            .foregroundStyle(Color(hex: "FB923C"))
                    }
                    .opacity(textOpacity)
                }
            }
        }
    }

    // MARK: - Primal Ancient Drop (CINEMATIC - unskippable)

    private var primalAncientDrop: some View {
        ZStack {
            if showParticles {
                // Fire glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(hex: "EF4444").opacity(0.6), Color(hex: "F97316").opacity(0.2), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 250
                        )
                    )
                    .frame(width: 500, height: 500)

                ForgeParticles(color: Color(hex: "EF4444"), count: 40)
                ForgeParticles(color: Color(hex: "FFD700"), count: 20)
            }

            VStack(spacing: normalizeHeight(20)) {
                // Crown
                if showContent {
                    Image(systemName: "crown.fill")
                        .font(.system(size: normalize(40)))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "FFD700"), Color(hex: "F97316")],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .transition(.scale)
                }

                TierFrameView(tier: .primalAncient, size: .hero) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: "F87171"), Color(hex: "FB923C")],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                }
                .scaleEffect(itemScale)

                if textOpacity > 0 {
                    VStack(spacing: 8) {
                        Text("PRIMAL ANCIENT!")
                            .font(.inter(normalize(30), weight: .black))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color(hex: "F87171"), Color(hex: "FB923C")],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )

                        Text(itemName)
                            .font(.inter(normalize(18), weight: .bold))
                            .foregroundStyle(.white)

                        Text("Only 1 in 11,010 players can obtain this")
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.5))
                            .padding(.top, 4)
                    }
                    .opacity(textOpacity)
                }
            }
        }
    }

    // MARK: - Animation

    private func startAnimation() {
        switch dropType {
        case .basic:
            withAnimation(.spring(response: 0.4)) {
                showContent = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeOut) { showContent = false }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { onDismiss() }
            }

        case .normal:
            withAnimation(.easeIn(duration: 0.2)) { overlayOpacity = 0.3 }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.2)) {
                itemScale = 1.0
            }
            withAnimation(.easeOut(duration: 0.3).delay(0.6)) { textOpacity = 1.0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { onDismiss() }

        case .paragon:
            withAnimation(.easeIn(duration: 0.3)) { overlayOpacity = 0.5 }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.5).delay(0.3)) {
                itemScale = 1.0
                showParticles = true
            }
            withAnimation(.easeOut(duration: 0.3).delay(0.8)) { textOpacity = 1.0 }
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()

        case .ancient:
            withAnimation(.easeIn(duration: 0.3)) { overlayOpacity = 0.6 }
            withAnimation(.spring(response: 0.6, dampingFraction: 0.5).delay(0.4)) {
                itemScale = 1.0
                showParticles = true
            }
            withAnimation(.easeOut(duration: 0.3).delay(1.0)) { textOpacity = 1.0 }
            // Continuous haptics
            for i in 0..<8 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4 + Double(i) * 0.2) {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                }
            }

        case .primalAncient:
            // Cinematic sequence
            withAnimation(.easeIn(duration: 0.5)) { overlayOpacity = 0.85 }

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.spring(response: 0.8, dampingFraction: 0.4)) {
                    itemScale = 1.0
                    showParticles = true
                }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                withAnimation(.spring) { showContent = true }
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                withAnimation(.easeOut(duration: 0.5)) { textOpacity = 1.0 }
            }
            // Heavy continuous haptics
            for i in 0..<15 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5 + Double(i) * 0.25) {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                }
            }
            // Auto dismiss after 10s
            DispatchQueue.main.asyncAfter(deadline: .now() + 10.0) { onDismiss() }
        }
    }
}

// MARK: - Drop Type

enum DropType {
    case basic
    case normal
    case paragon
    case ancient
    case primalAncient

    static func from(tier: ItemTier) -> DropType {
        switch tier {
        case .standard: return .normal
        case .paragon: return .paragon
        case .ancient: return .ancient
        case .primalAncient: return .primalAncient
        }
    }
}
