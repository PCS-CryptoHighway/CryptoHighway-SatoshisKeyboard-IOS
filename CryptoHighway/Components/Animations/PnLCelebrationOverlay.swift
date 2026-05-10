//
//  PnLCelebrationOverlay.swift
//  CryptoHighway
//
//  Position close PnL feedback — minimalist refined (Apple/Stripe/Linear
//  language). Profit = green flash + rising text. Loss = red flash only.
//  Total overlay duration ~1.2s profit, ~0.4s loss. No blocking UI.
//

import SwiftUI

extension Notification.Name {
    static let positionClosed = Notification.Name("positionClosed")
}

struct PnLClosePayload {
    let pnlUsd: Double
    let pnlPercent: Double
    let symbol: String
    let side: String
}

// MARK: - Host

struct PnLCelebrationHost: View {
    @EnvironmentObject var lfaStore: LFAStore
    @State private var payload: PnLClosePayload? = nil
    /// Omegatsu modal aktifken gelen PnL close payload'ları burada bekler.
    /// Modal dismiss'inden sonra (omegatsuResult nil) onChange'de present.
    /// Maximinimalist: tek seferde tek sinyal.
    @State private var pendingPayload: PnLClosePayload? = nil

    var body: some View {
        ZStack {
            if let p = payload {
                PnLCelebrationOverlay(payload: p)
            }
        }
        .allowsHitTesting(false)
        .onReceive(NotificationCenter.default.publisher(for: .positionClosed)) { note in
            guard let p = note.object as? PnLClosePayload else { return }
            present(p)
        }
        .onChange(of: lfaStore.omegatsuResult) { _, newValue in
            if newValue == nil, let queued = pendingPayload {
                pendingPayload = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                    present(queued)
                }
            }
        }
    }

    private func present(_ p: PnLClosePayload) {
        // RDL §overlay exclusion — Omegatsu açıkken PnL flash (green/red)
        // chain complete'in tier renkleriyle çakışır. Pending'e at.
        guard lfaStore.omegatsuResult == nil else {
            pendingPayload = p
            return
        }
        payload = p
        let duration: TimeInterval = p.pnlUsd >= 0 ? 1.4 : 1.2
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            payload = nil
        }
    }
}

// MARK: - Overlay

private struct PnLCelebrationOverlay: View {
    let payload: PnLClosePayload

    @State private var flashOpacity: Double = 0
    @State private var textScale: CGFloat = 0.5
    @State private var textOpacity: Double = 0
    @State private var textOffsetY: CGFloat = 0
    @State private var shakeOffset: CGFloat = 0

    private var isProfit: Bool { payload.pnlUsd >= 0 }
    private var accentColor: Color {
        isProfit ? Color.brandCyan : Color.brandRed
    }

    private var pnlText: String {
        let sign = isProfit ? "+" : ""
        return "\(sign)$\(formatToShortNumber(String(format: "%.2f", payload.pnlUsd)))"
    }

    private var percentText: String {
        let sign = isProfit ? "+" : ""
        return "\(sign)\(String(format: "%.1f", payload.pnlPercent))%"
    }

    private var intensity: PnLIntensity {
        let absPct = abs(payload.pnlPercent)
        if absPct < 5 { return .subtle }
        if absPct < 50 { return .medium }
        if absPct < 200 { return .strong }
        return .massive
    }

    var body: some View {
        ZStack {
            accentColor
                .opacity(flashOpacity)
                .ignoresSafeArea()
                .blendMode(.softLight)

            if isProfit {
                profitContent
            } else {
                lossContent
            }
        }
        .offset(x: shakeOffset)
        .onAppear { startAnimation() }
    }

    private var profitContent: some View {
        VStack(spacing: normalizeHeight(4)) {
            Text(pnlText)
                .font(.system(size: normalize(intensity.fontSize), weight: .black, design: .monospaced))
                .foregroundStyle(accentColor)
                .shadow(color: accentColor.opacity(0.6), radius: intensity.glowRadius)

            Text(percentText)
                .font(.system(size: normalize(14), weight: .bold, design: .monospaced))
                .foregroundStyle(accentColor.opacity(0.75))
        }
        .scaleEffect(textScale)
        .opacity(textOpacity)
        .offset(y: textOffsetY)
    }

    private var lossContent: some View {
        VStack(spacing: normalizeHeight(4)) {
            Text(pnlText)
                .font(.system(size: normalize(intensity.fontSize), weight: .black, design: .monospaced))
                .foregroundStyle(accentColor)
                .shadow(color: accentColor.opacity(0.5), radius: intensity.glowRadius)

            Text(percentText)
                .font(.system(size: normalize(14), weight: .bold, design: .monospaced))
                .foregroundStyle(accentColor.opacity(0.75))
        }
        .scaleEffect(textScale)
        .opacity(textOpacity)
        .offset(x: shakeOffset)
    }

    // MARK: - Animation

    private func startAnimation() {
        if isProfit {
            profitAnimation()
        } else {
            lossAnimation()
        }
    }

    private func profitAnimation() {
        let flashPeak: Double = intensity.flashPeak

        withAnimation(.easeOut(duration: 0.08)) {
            flashOpacity = flashPeak
        }
        withAnimation(.easeOut(duration: 0.35).delay(0.08)) {
            flashOpacity = 0
        }

        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            textScale = intensity.textMaxScale
            textOpacity = 1
        }
        withAnimation(.spring(response: 0.25, dampingFraction: 0.7).delay(0.15)) {
            textScale = 1.0
        }

        withAnimation(.easeIn(duration: 0.4).delay(0.8)) {
            textOpacity = 0
            textOffsetY = -30
        }

        switch intensity {
        case .subtle:
            SFXManager.shared.haptic(.light)
        case .medium:
            SFXManager.shared.play(.combo, haptic: .medium)
        case .strong:
            SFXManager.shared.play(.success, haptic: .successPop)
        case .massive:
            SFXManager.shared.play(.rare, haptic: .heavy)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                SFXManager.shared.haptic(.successPop)
            }
        }
    }

    private func lossAnimation() {
        withAnimation(.easeOut(duration: 0.08)) {
            flashOpacity = 0.35
        }
        withAnimation(.easeOut(duration: 0.4).delay(0.08)) {
            flashOpacity = 0
        }

        withAnimation(.spring(response: 0.25, dampingFraction: 0.65)) {
            textScale = 1.0
            textOpacity = 1
        }

        let shakes: [CGFloat] = [6, -6, 4, -4, 2, -2, 0]
        for (i, offset) in shakes.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.04) {
                withAnimation(.linear(duration: 0.04)) {
                    shakeOffset = offset
                }
            }
        }

        withAnimation(.easeIn(duration: 0.3).delay(0.7)) {
            textOpacity = 0
        }

        SFXManager.shared.haptic(.warning)
    }
}

// MARK: - Intensity Levels

private enum PnLIntensity {
    case subtle   // <5%
    case medium   // 5-50%
    case strong   // 50-200%
    case massive  // 200%+

    var fontSize: CGFloat {
        switch self {
        case .subtle:  return 28
        case .medium:  return 34
        case .strong:  return 40
        case .massive: return 46
        }
    }

    var textMaxScale: CGFloat {
        switch self {
        case .subtle:  return 1.1
        case .medium:  return 1.3
        case .strong:  return 1.5
        case .massive: return 1.8
        }
    }

    var flashPeak: Double {
        switch self {
        case .subtle:  return 0.08
        case .medium:  return 0.15
        case .strong:  return 0.22
        case .massive: return 0.35
        }
    }

    var glowRadius: CGFloat {
        switch self {
        case .subtle:  return 4
        case .medium:  return 8
        case .strong:  return 14
        case .massive: return 22
        }
    }
}
