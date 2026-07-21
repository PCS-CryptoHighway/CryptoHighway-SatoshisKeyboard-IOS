//
//  LFABadgeSection.swift
//  CryptoHighway
//

import SwiftUI

struct LFABadgeSection: View {
    @EnvironmentObject var lfaVM: LFAViewModel

    @State private var glowPhase: Bool = false

    // Kuşandığın doktrin aksanı — set bonus'u da SENİN renginde (kimlik
    // aşağıya inince düşmesin). Set-complete altın kanon rengi korunur.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var wornAccent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? Color.brandCyan }

    var body: some View {
        Group {
            if let badge = lfaVM.badgeStatus {
                // Dalga 4 P5c — soğuk kart katlaması: yeni hesapta (0/3
                // equipped) tam kart yerine tek hairline satır; LFACore
                // bir kart boyu yukarı çıkar (ilk screenful ısınır).
                if badge.equippedCount == 0 {
                    coldFoldedRow
                } else {
                    badgeCard(badge)
                }
            } else if lfaVM.isBadgeLoading {
                ProgressView()
                    .tint(.colorTextDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(16))
            }
        }
        .onAppear {
            lfaVM.fetchBadgeStatus()
        }
    }

    /// 0/3 hâli — artık gri kilitli satır değil, doktrin renginde davetkâr
    /// yolculuk adımı ("his kayboluyor" düzeltmesi): 3 boş yuva + çağrı.
    private var coldFoldedRow: some View {
        HStack(spacing: normalizeWidth(10)) {
            HStack(spacing: normalizeWidth(5)) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: normalize(4))
                        .strokeBorder(wornAccent.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
                        .frame(width: normalize(18), height: normalize(18))
                }
            }
            VStack(alignment: .leading, spacing: 1) {
                Text("SET BONUS")
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .foregroundStyle(wornAccent.opacity(0.85))
                    .tracking(1.5)
                Text("Equip 3 to awaken your mastery")
                    .font(.inter(normalize(9), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: normalize(10), weight: .bold))
                .foregroundStyle(wornAccent.opacity(0.5))
        }
        .padding(.horizontal, normalizeWidth(14))
        .padding(.vertical, normalizeHeight(11))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.deepNavy.opacity(0.4))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(wornAccent.opacity(0.18), lineWidth: 1)
                )
        )
        .padding(.horizontal, normalizeWidth(16))
    }

    // MARK: - Badge Card
    private func badgeCard(_ badge: BadgeStatus) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            // Progress header
            HStack {
                Text("Set Bonus")
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)

                Spacer()

                Text("\(badge.equippedCount)/3")
                    .font(.inter(normalize(13), weight: .bold))
                    .foregroundStyle(badge.setComplete ? Color.brandGold : .colorTextDark.opacity(0.5))
            }

            // Progress bar
            progressBar(count: badge.equippedCount)

            // Set items checklist
            HStack(spacing: normalizeWidth(16)) {
                ForEach(badge.setItems) { item in
                    setItemChip(item)
                }
                Spacer()
            }

            // Badge result
            if badge.setComplete, let active = badge.activeBadge {
                activeBadgeView(active)
            } else {
                lockedBadgeView
            }
        }
        .padding(normalizeWidth(14))
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .fill(
                    LinearGradient(
                        colors: [Color.bgDeepEnd.opacity(0.55), Color.deepNavy.opacity(0.55)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                // Her zaman açık base hairline — 1-2/3 durumunda kart artık
                // çerçevesiz koyu leke değil; komşu kaplarla (Equipment
                // slotları, InstantCombo rim) aynı RDL kart reçetesi.
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(14))
                        .strokeBorder(wornAccent.opacity(0.2), lineWidth: 1)
                )
                // Set-complete altın glow AYRI üst katman (mekanik korunur).
                .overlay(
                    badge.setComplete
                        ? RoundedRectangle(cornerRadius: normalize(14))
                            .stroke(
                                Color.brandGold.opacity(glowPhase ? 0.5 : 0.15),
                                lineWidth: 1.5
                            )
                            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: glowPhase)
                        : nil
                )
        )
        .onAppear {
            if badge.setComplete { glowPhase = true }
        }
        // R1 — set-complete altın glow'u ekran dışında dönmeye devam etmesin.
        .onDisappear {
            var t = Transaction()
            t.disablesAnimations = true
            withTransaction(t) { glowPhase = false }
        }
    }

    // MARK: - Progress Bar
    private func progressBar(count: Int) -> some View {
        GeometryReader { geo in
            let totalWidth = geo.size.width
            let fillWidth = totalWidth * CGFloat(count) / 3.0

            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: normalize(4))
                    .fill(.colorTextDark.opacity(0.08))

                RoundedRectangle(cornerRadius: normalize(4))
                    .fill(
                        count == 3
                            ? LinearGradient(colors: [Color.brandGold, Color(hex: "FFA500")], startPoint: .leading, endPoint: .trailing)
                            : LinearGradient(colors: [wornAccent, wornAccent.opacity(0.7)], startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(width: fillWidth)
            }
        }
        .frame(height: normalizeHeight(6))
    }

    // MARK: - Set Item Chip
    private func setItemChip(_ item: BadgeStatus.SetItem) -> some View {
        HStack(spacing: normalizeWidth(4)) {
            Image(systemName: item.equipped ? "checkmark.circle.fill" : "xmark.circle")
                .font(.system(size: normalize(12)))
                .foregroundStyle(item.equipped ? wornAccent : .colorTextDark.opacity(0.3))

            Text(item.displayName)
                .font(.inter(normalize(10), weight: .semibold))
                .foregroundStyle(item.equipped ? .colorTextDark : .colorTextDark.opacity(0.4))
        }
    }

    // MARK: - Active Badge (Set Complete)
    private func activeBadgeView(_ active: BadgeStatus.ActiveBadge) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                // Kazanılmış unvan madalyası — ham 🏅 emoji yerine token'lı
                // SF Symbol (brandGold kanonu; kart zaten altın glow'da).
                Image(systemName: "rosette")
                    .font(.system(size: normalize(18), weight: .semibold))
                    .foregroundStyle(Color.brandGold)

                VStack(alignment: .leading, spacing: 2) {
                    Text(active.displayName)
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(Color.brandGold)

                    if let desc = active.description {
                        Text(desc)
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.5))
                    }
                }
            }

            // Passives
            if let passives = active.passives, !passives.isEmpty {
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    ForEach(passives) { passive in
                        HStack(spacing: normalizeWidth(6)) {
                            Circle()
                                .fill(Color.brandGold)
                                .frame(width: normalize(5), height: normalize(5))

                            Text(passive.displayLabel)
                                .font(.inter(normalize(11), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.6))

                            Spacer()

                            Text(formatPassiveValue(passive.value))
                                .font(.inter(normalize(12), weight: .bold))
                                .foregroundStyle(Color.brandGold)
                        }
                    }
                }
                .padding(normalizeWidth(10))
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(Color.brandGold.opacity(0.06))
                )
            }
        }
    }

    // MARK: - Locked Badge
    private var lockedBadgeView: some View {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: "lock.fill")
                .font(.system(size: normalize(16)))
                .foregroundStyle(.colorTextDark.opacity(0.25))

            Text("Complete set to unlock: Ultimate Master Badge")
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.35))
        }
        .padding(.top, normalizeHeight(4))
    }

    // MARK: - Helpers
    private func formatPassiveValue(_ value: Double) -> String {
        if value == value.rounded() {
            return String(format: "%.0fx", value)
        }
        return String(format: "%.1fx", value)
    }
}

#Preview {
    ZStack {
        Color.colorTabBar.ignoresSafeArea()
        LFABadgeSection()
            .environmentObject(LFAViewModel())
            .padding()
    }
}
