//
//  DropMultiplierLockedOverlayHost.swift
//  CryptoHighway
//
//  Ultimate basıldığı an consumed_combo backend'de lock'landığında dedicated
//  görsel feedback. Toast'tan daha bilgi-dolu: stacked multiplier + Primal/Ancient/Paragon
//  tier rates preview. 1.8s'de auto-dismiss; refined minimalist (mono digits, hairline border).
//
//  LFAOnegetsuOverlayHost pattern — MainTabView leaf, scoped observer.
//

import SwiftUI

struct DropMultiplierLockedOverlayHost: View {
    @EnvironmentObject var lfaStore: LFAStore
    @EnvironmentObject var signalVM: SignalViewModel

    @State private var snapshot: LockedSnapshot? = nil

    var body: some View {
        ZStack(alignment: .top) {
            if let snap = snapshot {
                bannerView(snap)
                    .transition(
                        .move(edge: .top)
                            .combined(with: .opacity)
                    )
                    .padding(.top, normalizeHeight(72))
                    .padding(.horizontal, normalizeWidth(16))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .allowsHitTesting(false)
        .onChange(of: lfaStore.lastP1xEarned) { _, earned in
            guard earned != "0" else { return }
            let combo = Double(earned) ?? 0
            let comboMul = computeComboMul(combo)
            let streakMul = Double(max(1, signalVM.signalProgress?.currentStreak ?? 0))
            let stacked = comboMul * streakMul

            let snap = LockedSnapshot(
                comboMul: comboMul,
                streakMul: streakMul,
                stacked: stacked,
                primal:  min(0.00009 * stacked, 1_000_000),
                ancient: min(0.0009  * stacked, 1_000_000),
                paragon: min(0.0099  * stacked, 1_000_000),
                normal:  min(0.0999  * stacked, 1_000_000),
                basic:   min(1.00    * stacked, 1_000_000)
            )

            SFXManager.shared.play(.combo, haptic: .selectionChange)

            withAnimation(.spring(response: 0.5, dampingFraction: 0.78)) {
                snapshot = snap
            }
            // tükettik — toast trigger'ı kapat
            lfaStore.lastP1xEarned = "0"

            // 1.8s sonra auto-dismiss
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                withAnimation(.easeOut(duration: 0.28)) {
                    snapshot = nil
                }
            }
        }
    }

    // MARK: - Banner

    private func bannerView(_ snap: LockedSnapshot) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            // Header strip
            HStack(spacing: normalizeWidth(8)) {
                Circle()
                    .fill(Color(hex: "2DD4A8"))
                    .frame(width: normalize(5), height: normalize(5))
                Text("DROP LOCKED")
                    .font(.inter(normalize(10), weight: .black))
                    .foregroundStyle(Color(hex: "2DD4A8"))
                    .tracking(2.5)

                Spacer()

                Text("×\(formatMul(snap.stacked))")
                    .font(.system(size: normalize(20), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextDark)
                    .contentTransition(.numericText())

                Text("stacked")
                    .font(.system(size: normalize(10), weight: .medium, design: .monospaced))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
                    .tracking(1)
            }

            // Hairline divider
            Rectangle()
                .fill(.colorTextDark.opacity(0.08))
                .frame(height: 0.5)

            // Per-tier preview (top 3 — Primal/Ancient/Paragon)
            HStack(spacing: 0) {
                tierCol(label: "PRIMAL",  value: snap.primal,  color: Color(hex: "EF4444"))
                tierDivider
                tierCol(label: "ANCIENT", value: snap.ancient, color: Color(hex: "F97316"))
                tierDivider
                tierCol(label: "PARAGON", value: snap.paragon, color: Color(hex: "FBBF24"))
            }
        }
        .padding(.horizontal, normalizeWidth(14))
        .padding(.vertical, normalizeHeight(10))
        .background(
            RoundedRectangle(cornerRadius: normalize(14), style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(14), style: .continuous)
                        .fill(Color(hex: "0A1128").opacity(0.65))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(14), style: .continuous)
                        .strokeBorder(Color(hex: "2DD4A8").opacity(0.18), lineWidth: 0.5)
                )
                .shadow(color: Color(hex: "2DD4A8").opacity(0.15), radius: 18, y: 4)
                .shadow(color: .black.opacity(0.4), radius: 10, y: 2)
        )
    }

    private func tierCol(label: String, value: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Circle()
                    .fill(color)
                    .frame(width: normalize(4), height: normalize(4))
                Text(label)
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    .foregroundStyle(color)
                    .tracking(1)
            }
            Text(formatRate(value))
                .font(.system(size: normalize(13), weight: .bold, design: .monospaced))
                .foregroundStyle(.colorTextDark)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var tierDivider: some View {
        Rectangle()
            .fill(.colorTextDark.opacity(0.08))
            .frame(width: 0.5, height: normalize(22))
    }

    // MARK: - Helpers (backend formula mirrors)

    private func computeComboMul(_ combo: Double) -> Double {
        guard combo.isFinite, combo >= 0 else { return 1 }
        if combo > 1_000_000_000 { return 1_000_000 }
        if combo == 0 { return 1 }
        return max(1, combo * 0.0001)
    }

    private func formatMul(_ value: Double) -> String {
        if value >= 1_000_000_000 { return String(format: "%.1fB", value / 1_000_000_000) }
        if value >= 1_000_000     { return String(format: "%.1fM", value / 1_000_000) }
        if value >= 1_000         { return String(format: "%.1fK", value / 1_000) }
        return "\(Int(value))"
    }

    private func formatRate(_ v: Double) -> String {
        if v >= 1_000_000 { return "1M%" }
        if v >= 1_000     { return String(format: "%.1fK%%", v / 1_000) }
        if v >= 100       { return String(format: "%.0f%%", v) }
        if v >= 1         { return String(format: "%.1f%%", v) }
        if v >= 0.01      { return String(format: "%.2f%%", v) }
        if v >= 0.0001    { return String(format: "%.4f%%", v) }
        return "<0.0001%"
    }

    // MARK: - Snapshot

    private struct LockedSnapshot: Equatable {
        let comboMul: Double
        let streakMul: Double
        let stacked: Double
        let primal: Double
        let ancient: Double
        let paragon: Double
        let normal: Double
        let basic: Double
    }
}
