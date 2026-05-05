//
//  StreakHeroCard.swift
//  CryptoHighway
//
//  Streak pride display — Activity page hero component.
//  Focus chamber aesthetic × meditation ring × Omegatsu restraint.
//

import SwiftUI

struct StreakHeroCard: View {
    @EnvironmentObject var signalVM: SignalViewModel

    @State private var ringBreath: Double = 0.35
    @State private var glowBreath: Double = 0.12
    @State private var appeared = false

    private var p: SignalProgress? { signalVM.signalProgress }
    private var streak: Int { p?.currentStreak ?? 0 }
    private var longest: Int { p?.longestStreak ?? 0 }
    private var level: Int { p?.signalLevel ?? 1 }
    private var xp: Int { p?.signalXp ?? 0 }
    private var chains: Int { p?.currentChainCount ?? 0 }
    private var bestAps: Double { p?.bestPeakAps ?? 0 }
    private var executions: Int { p?.totalExecutions ?? 0 }

    // MARK: - Level Palette
    //
    // 2026-05-05 — Ultimate (Lv.4) eklendi. Streak ≠ Tier prensibi:
    // Lv.4 = paidTier=4 (Ultimate sub) → backend signalLevel=4 döner.
    // Streak günü organik kalır, tier badge T1-T7 ayrıca görselleşir.

    private var levelName: String {
        switch level {
        case 4: return "ULTIMATE"
        case 3: return "GOLD"
        case 2: return "SILVER"
        default: return "BRONZE"
        }
    }

    private var levelColor: Color {
        switch level {
        case 4: return Color(hex: "F59E0B")  // amber — Ultimate signature
        case 3: return Color(hex: "FFD700")
        case 2: return Color(hex: "C0C0C0")
        default: return Color(hex: "CD7F32")
        }
    }

    private var levelGlow: Color {
        switch level {
        case 4: return Color(hex: "FBBF24")
        case 3: return Color(hex: "FFD700")
        case 2: return Color(hex: "A0B4C8")
        default: return Color(hex: "CD7F32")
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Hero zone — streak number + meditation ring
            heroZone
                .padding(.top, normalizeHeight(28))
                .padding(.bottom, normalizeHeight(20))

            // Milestone strip
            milestoneStrip
                .padding(.horizontal, normalizeWidth(20))
                .padding(.bottom, normalizeHeight(20))

            // Stats row
            statsRow
                .padding(.horizontal, normalizeWidth(12))
                .padding(.bottom, normalizeHeight(20))
        }
        .frame(maxWidth: .infinity)
        .background(chamberBg)
        .onAppear {
            signalVM.fetchSignalProgress()
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                ringBreath = 0.65
            }
            withAnimation(.easeInOut(duration: 2.8).repeatForever(autoreverses: true)) {
                glowBreath = 0.25
            }
            withAnimation(.easeOut(duration: 0.8).delay(0.1)) {
                appeared = true
            }
        }
    }

    // MARK: - Hero Zone

    private var heroZone: some View {
        VStack(spacing: normalizeHeight(10)) {
            // Meditation ring + streak number
            ZStack {
                // Outer breathing ring
                Circle()
                    .stroke(
                        levelColor.opacity(ringBreath * 0.6),
                        lineWidth: 1.5
                    )
                    .frame(width: normalize(140), height: normalize(140))

                // Level progress arc
                Circle()
                    .trim(from: 0, to: appeared ? levelArcFraction : 0)
                    .stroke(
                        levelColor,
                        style: StrokeStyle(lineWidth: 3, lineCap: .round)
                    )
                    .frame(width: normalize(140), height: normalize(140))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 1.2).delay(0.3), value: appeared)

                // Inner glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [levelGlow.opacity(glowBreath), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: normalize(60)
                        )
                    )
                    .frame(width: normalize(120), height: normalize(120))

                // Inner ring
                Circle()
                    .stroke(levelColor.opacity(0.15), lineWidth: 0.5)
                    .frame(width: normalize(100), height: normalize(100))

                // Streak number
                VStack(spacing: 2) {
                    Text("\(streak)")
                        .font(.system(size: normalize(48), weight: .black, design: .monospaced))
                        .foregroundStyle(levelColor)
                        .contentTransition(.numericText())
                        .shadow(color: levelGlow.opacity(0.5), radius: 12)

                    Text("DAYS")
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                        .foregroundStyle(levelColor.opacity(0.6))
                        .tracking(3)
                }
            }

            // 2026-05-05 — Streak tier badge: streak günü yükseldikçe tier
            // badge yükselir (1d→T7 entry, 76d+→T1 legendary). Halo accent
            // tier rengiyle aynı; level badge'ın görsel ağırlığını taşır.
            StreakBadgeView(streak: streak, size: normalize(36), showHalo: true)

            // Level badge
            HStack(spacing: normalizeWidth(6)) {
                Circle()
                    .fill(levelColor)
                    .frame(width: normalize(6), height: normalize(6))
                Text(levelName)
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(levelColor)
                    .tracking(2)
                Text("Lv.\(level)")
                    .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                    .foregroundStyle(levelColor.opacity(0.6))
            }

            // Longest streak whisper
            if longest > streak && longest > 0 {
                Text("BEST \(longest)d")
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .foregroundStyle(.colorTextDark.opacity(0.3))
                    .tracking(1.5)
            }
        }
    }

    // MARK: - Level Arc

    private var levelArcFraction: CGFloat {
        let levels = [0, 7, 30, 90, 365]
        var base = 0
        var cap = 7
        for i in 0..<levels.count - 1 {
            if streak >= levels[i + 1] {
                base = levels[i + 1]
                cap = i + 2 < levels.count ? levels[i + 2] : levels[i + 1] * 2
            }
        }
        let range = max(cap - base, 1)
        return min(CGFloat(streak - base) / CGFloat(range), 1.0)
    }

    // MARK: - Milestone Strip

    private var milestoneStrip: some View {
        let milestones = [0, 7, 30, 90, 365]
        let maxVal = 365.0

        return VStack(spacing: normalizeHeight(6)) {
            // Progress bar
            GeometryReader { geo in
                let width = geo.size.width
                ZStack(alignment: .leading) {
                    // Track
                    Capsule()
                        .fill(Color.white.opacity(0.06))
                        .frame(height: normalize(4))

                    // Fill
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [levelColor.opacity(0.8), levelColor],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: appeared
                                ? max(2, width * min(Double(streak) / maxVal, 1.0))
                                : 2,
                            height: normalize(4)
                        )
                        .animation(.easeOut(duration: 1.0).delay(0.5), value: appeared)

                    // Milestone markers
                    ForEach(milestones, id: \.self) { m in
                        if m > 0 {
                            let x = width * Double(m) / maxVal
                            Circle()
                                .fill(streak >= m ? levelColor : Color.white.opacity(0.15))
                                .frame(width: normalize(6), height: normalize(6))
                                .overlay(
                                    Circle()
                                        .stroke(
                                            streak >= m ? levelColor.opacity(0.6) : .clear,
                                            lineWidth: 1
                                        )
                                        .frame(width: normalize(10), height: normalize(10))
                                )
                                .position(x: x, y: normalize(2))
                        }
                    }
                }
            }
            .frame(height: normalize(6))

            // Labels
            HStack {
                Text("0")
                    .font(.system(size: normalize(8), weight: .bold, design: .monospaced))
                    .foregroundStyle(.colorTextDark.opacity(0.25))
                Spacer()
                ForEach([7, 30, 90, 365], id: \.self) { m in
                    Text("\(m)d")
                        .font(.system(size: normalize(8), weight: streak >= m ? .black : .medium, design: .monospaced))
                        .foregroundStyle(streak >= m ? levelColor.opacity(0.8) : .colorTextDark.opacity(0.25))
                    if m != 365 { Spacer() }
                }
            }
        }
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        HStack(spacing: normalizeWidth(6)) {
            statPill(label: "XP", value: "\(xp)")
            statPill(label: "EXEC", value: "\(executions)")
            statPill(label: "CHAINS", value: "\(chains)")
            if bestAps > 0 {
                statPill(label: "APS MR", value: String(format: "%.0f", bestAps))
            }
        }
    }

    private func statPill(label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                .foregroundStyle(.colorTextDark)
                .contentTransition(.numericText())
            Text(label)
                .font(.system(size: normalize(7), weight: .bold, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.35))
                .tracking(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(8))
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(Color.white.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .strokeBorder(levelColor.opacity(0.08), lineWidth: 0.5)
                )
        )
    }

    // MARK: - Chamber Background

    private var chamberBg: some View {
        let cornerRad = normalize(16)
        return ZStack {
            // Deep navy gradient
            LinearGradient(
                colors: [
                    Color(hex: "020617"),
                    Color(hex: "081532").opacity(0.85),
                    Color(hex: "020617"),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Center radial glow
            RadialGradient(
                colors: [levelGlow.opacity(glowBreath * 0.5), .clear],
                center: .center,
                startRadius: 0,
                endRadius: normalize(200)
            )

            // Phase-reactive border
            RoundedRectangle(cornerRadius: cornerRad)
                .strokeBorder(
                    levelColor.opacity(ringBreath * 0.5),
                    lineWidth: 1
                )
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRad))
        .overlay(alignment: .topLeading)     { bracket(tl: true).offset(x: 12, y: 12) }
        .overlay(alignment: .topTrailing)    { bracket(tr: true).offset(x: -12, y: 12) }
        .overlay(alignment: .bottomLeading)  { bracket(bl: true).offset(x: 12, y: -12) }
        .overlay(alignment: .bottomTrailing) { bracket(br: true).offset(x: -12, y: -12) }
    }

    // MARK: - Corner Brackets

    private func bracket(
        tl: Bool = false, tr: Bool = false,
        bl: Bool = false, br: Bool = false
    ) -> some View {
        let arm: CGFloat = 12
        return Path { p in
            if tl {
                p.move(to: CGPoint(x: 0, y: arm))
                p.addLine(to: .zero)
                p.addLine(to: CGPoint(x: arm, y: 0))
            } else if tr {
                p.move(to: CGPoint(x: 0, y: 0))
                p.addLine(to: CGPoint(x: arm, y: 0))
                p.addLine(to: CGPoint(x: arm, y: arm))
            } else if bl {
                p.move(to: CGPoint(x: 0, y: 0))
                p.addLine(to: CGPoint(x: 0, y: arm))
                p.addLine(to: CGPoint(x: arm, y: arm))
            } else if br {
                p.move(to: CGPoint(x: 0, y: arm))
                p.addLine(to: CGPoint(x: arm, y: arm))
                p.addLine(to: CGPoint(x: arm, y: 0))
            }
        }
        .stroke(levelColor.opacity(0.45), lineWidth: 1.2)
        .frame(width: arm, height: arm)
    }
}

#Preview {
    ZStack {
        Color.colorTabBar.ignoresSafeArea()
        StreakHeroCard()
            .environmentObject(SignalViewModel())
            .padding(.horizontal, 16)
    }
}
