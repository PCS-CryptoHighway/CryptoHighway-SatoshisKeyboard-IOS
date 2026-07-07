//
//  LFAEquipmentSection.swift → Activity Equipment Slots
//  CryptoHighway
//
//  Activity sayfasındaki 3 equipment slot'u (premium görsel dil):
//  Slot 1 (LFA)      → tıkla → LFA core settings
//  Slot 2 (TERMINAL) → henüz aktif değil (Soon)
//  Slot 3 (PRO)      → tıkla → Crypto/Pro equipment sayfası
//

import SwiftUI

struct LFAEquipmentSection: View {
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var router: MainFlowRouter

    // 2026-05-02 — Premium pulse: cyan glow nefes-alır gibi sürekli; 1.8s
    // easeInOut autoreverses, GPU-only opacity. iPhone Air 120Hz bütçesinde
    // main thread maliyeti sıfır. 3 slot ortak driver kullanır.
    @State private var pulse: Bool = false

    var body: some View {
        HStack(spacing: normalizeWidth(12)) {
            // Slot 1: LFA equipment — LFA core settings'e gider.
            premiumSlotCard(
                name: "LFA",
                icon: "scope",
                badgeSlot: lfaVM.badgeSlot(forSlot: 1),
                onTap: { router.pushLFACoreSettings() }
            )

            // Slot 2: TERMINAL equipment — Item Terminal (swap) için.
            // Henüz aktif değil (Soon badge); fonksiyon korunur.
            premiumSlotCard(
                name: "TERMINAL",
                icon: "arrow.left.arrow.right",
                badgeSlot: lfaVM.badgeSlot(forSlot: 2),
                onTap: nil
            )

            // Slot 3: PRO equipment — Crypto Market loadout'una gider.
            premiumSlotCard(
                name: "PRO",
                icon: "chart.line.uptrend.xyaxis",
                badgeSlot: lfaVM.badgeSlot(forSlot: 3),
                onTap: { router.pushCryptoEquipment() }
            )
        }
        .padding(.horizontal, normalizeWidth(16))
        .onAppear {
            lfaVM.fetchAllBadgeSlots()
            withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
        // R1 — repeatForever ekran dışında yaşamaya devam etmesin (batarya/frame).
        .onDisappear {
            var t = Transaction()
            t.disablesAnimations = true
            withTransaction(t) { pulse = false }
        }
    }

    // MARK: - Premium Slot Card — LFALaser görsel dili

    /// Premium equipment slot — deep navy gradient bg + cyan laser stroke
    /// gradient + pulsing accent glow + concentric ring around icon. Frame
    /// 80×variable, 10pt vertical padding, icon→name→count akışı korunur.
    /// `onTap == nil` ise disabled state + Soon badge gösterilir (fonksiyon
    /// korunur, görsel premium kalır).
    @ViewBuilder
    private func premiumSlotCard(
        name: String,
        icon: String,
        badgeSlot: BadgeSlot?,
        onTap: (() -> Void)?
    ) -> some View {
        let isComplete = badgeSlot?.setComplete ?? false
        let paragon = badgeSlot?.paragon ?? 0
        let equippedCount = badgeSlot?.equippedItems.count ?? 0
        let frameColor = badgeSlot?.frameColor ?? "808080"
        let isDisabled = onTap == nil
        let accent = Color.brandCyan
        let bgStart = Color.deepNavy  // deep navy
        let bgEnd = Color(hex: "1A2345")    // lighter navy

        Button {
            if let onTap {
                hapticFeedback()
                onTap()
            }
        } label: {
            VStack(spacing: normalizeHeight(6)) {
                // Premium icon block — concentric ring + glow halo + icon.
                ZStack {
                    // Outer breathing ring (pulse driven by shared pulse state).
                    Circle()
                        .strokeBorder(accent.opacity(pulse ? 0.55 : 0.18), lineWidth: 1)
                        .frame(width: normalizeWidth(48), height: normalizeWidth(48))

                    // Inner steady ring (premium hairline).
                    Circle()
                        .strokeBorder(accent.opacity(0.35), lineWidth: 0.5)
                        .frame(width: normalizeWidth(42), height: normalizeWidth(42))

                    // Icon plate — accent gradient fill (laser-source feel).
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(
                            LinearGradient(
                                colors: [
                                    accent.opacity(0.22),
                                    accent.opacity(0.08),
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: normalizeWidth(36), height: normalizeWidth(36))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .stroke(accent.opacity(0.5), lineWidth: 0.8)
                        )

                    // Icon with cyan glow shadow.
                    Image(systemName: icon)
                        .font(.system(size: normalize(17), weight: .semibold))
                        .foregroundStyle(accent)
                        .shadow(color: accent.opacity(0.7), radius: 3)

                    // Soon badge for disabled slots (post-launch).
                    if isDisabled {
                        Text("Soon")
                            .font(.dmSans(normalize(7), weight: .black))
                            .foregroundStyle(.colorBackgroundDark)
                            .padding(.horizontal, normalizeWidth(4))
                            .padding(.vertical, 1)
                            .background(
                                Capsule().fill(accent.opacity(0.85))
                            )
                            .tracking(0.5)
                            .offset(x: normalizeWidth(18), y: -normalizeHeight(18))
                    }
                }

                // Name — bright (no muted fade for premium slot).
                Text(name)
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextDark)
                    .tracking(1.2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                // Paragon or count — completion uses gold (frameColor),
                // active uses accent cyan (premium hierarchy).
                if isComplete {
                    Text("P.\(paragon)")
                        .font(.dmSans(normalize(9), weight: .bold))
                        .foregroundStyle(Color(hex: frameColor))
                } else {
                    Text("\(equippedCount)/3")
                        .font(.dmSans(normalize(9), weight: .bold))
                        .foregroundStyle(accent.opacity(0.7))
                }
            }
            .frame(width: normalizeWidth(80))
            .padding(.vertical, normalizeHeight(10))
            .background {
                // Deep navy gradient — LFALaser bgDeep palette.
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(
                        LinearGradient(
                            colors: [bgStart, bgEnd],
                            startPoint: .bottomLeading,
                            endPoint: .topTrailing
                        )
                    )
            }
            .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
            .overlay(
                // Cyan laser stroke — pulsing opacity.
                RoundedRectangle(cornerRadius: normalize(12))
                    .stroke(
                        LinearGradient(
                            colors: [
                                accent.opacity(pulse ? 0.7 : 0.4),
                                accent.opacity(pulse ? 0.3 : 0.15),
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
            )
            // Outer cyan glow — subtle breathing depth.
            .shadow(color: accent.opacity(pulse ? 0.35 : 0.15), radius: 8)
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.55 : 1)
    }
}

#Preview {
    ZStack {
        Color.colorTabBar.ignoresSafeArea()
        LFAEquipmentSection()
            .environmentObject(LFAViewModel())
            .environmentObject(MainFlowRouter())
            .padding()
    }
}
