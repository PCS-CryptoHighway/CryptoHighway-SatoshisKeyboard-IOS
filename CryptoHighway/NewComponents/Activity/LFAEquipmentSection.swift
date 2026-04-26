//
//  LFAEquipmentSection.swift → Activity Badge Slots
//  CryptoHighway
//
//  Activity sayfasındaki 3 rozet slot'u:
//  Slot 1 (LFA) → tıkla → LFA hub sayfasına git
//  Slot 2 (Prompt) → henüz aktif değil
//  Slot 3 (CryptoHighway) → henüz aktif değil
//

import SwiftUI

struct LFAEquipmentSection: View {
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var router: MainFlowRouter

    @State private var showCryptoEquipSheet: Bool = false

    var body: some View {
        HStack(spacing: normalizeWidth(12)) {
            // Slot 1: LFA — tıklanabilir
            badgeSlotCard(
                slot: 1,
                name: "Laser Focus Again",
                icon: "scope",
                badgeSlot: lfaVM.badgeSlot(forSlot: 1),
                onTap: { router.pushLFACoreSettings() }
            )

            // Slot 2: Prompt — henüz aktif değil
            badgeSlotCard(
                slot: 2,
                name: "Prompt",
                icon: "keyboard",
                badgeSlot: lfaVM.badgeSlot(forSlot: 2),
                onTap: nil
            )

            // Slot 3: CryptoHighway — tıkla → equip sheet
            badgeSlotCard(
                slot: 3,
                name: "CryptoHighway",
                icon: "road.lanes",
                badgeSlot: lfaVM.badgeSlot(forSlot: 3),
                onTap: {
                    showCryptoEquipSheet = true
                }
            )
        }
        .padding(.horizontal, normalizeWidth(16))
        .onAppear {
            lfaVM.fetchAllBadgeSlots()
        }
        .sheet(isPresented: $showCryptoEquipSheet) {
            CryptoMarketEquipSection()
                .environmentObject(lfaVM)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(Color.colorTabBar)
        }
    }

    // MARK: - Badge Slot Card

    @ViewBuilder
    private func badgeSlotCard(
        slot: Int,
        name: String,
        icon: String,
        badgeSlot: BadgeSlot?,
        onTap: (() -> Void)?
    ) -> some View {
        let isComplete = badgeSlot?.setComplete ?? false
        let paragon = badgeSlot?.paragon ?? 0
        let equippedCount = badgeSlot?.equippedItems.count ?? 0
        let frameColor = badgeSlot?.frameColor ?? "808080"

        Button {
            if let onTap {
                hapticFeedback()
                onTap()
            }
        } label: {
            VStack(spacing: normalizeHeight(6)) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: normalize(8))
                        .fill(isComplete ? Color(hex: frameColor).opacity(0.12) : .white.opacity(0.05))
                        .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .stroke(
                                    isComplete ? Color(hex: frameColor).opacity(0.5) : .clear,
                                    lineWidth: 1.5
                                )
                        )

                    Image(systemName: icon)
                        .font(.system(size: normalize(18), weight: .semibold))
                        .foregroundStyle(
                            isComplete ? Color(hex: frameColor) : .colorTextDark.opacity(0.3)
                        )

                    // Soon badge for disabled (post-launch) slots so users
                    // understand why the slot isn't tappable instead of
                    // facing a silent dead-end.
                    if onTap == nil {
                        Text("Soon")
                            .font(.dmSans(normalize(7), weight: .black))
                            .foregroundStyle(.colorBackgroundDark)
                            .padding(.horizontal, normalizeWidth(4))
                            .padding(.vertical, 1)
                            .background(
                                Capsule()
                                    .fill(Color(hex: "2DD4A8").opacity(0.85))
                            )
                            .tracking(0.5)
                            .offset(x: normalizeWidth(14), y: -normalizeHeight(14))
                    }
                }

                // Name
                Text(name)
                    .font(.inter(normalize(10), weight: .semibold))
                    .foregroundStyle(isComplete ? .colorTextDark : .colorTextDark.opacity(0.4))

                // Paragon or count
                if isComplete {
                    Text("P.\(paragon)")
                        .font(.dmSans(normalize(9), weight: .bold))
                        .foregroundStyle(Color(hex: frameColor))
                } else {
                    Text("\(equippedCount)/3")
                        .font(.dmSans(normalize(9), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.3))
                }
            }
            .frame(width: normalizeWidth(80))
            .padding(.vertical, normalizeHeight(10))
            .background {
                TransparentBlurView(removeAllFilters: true)
                    .blur(radius: 4, opaque: true)
                    .background(.white.opacity(0.05))
            }
            .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
            .overlay(
                RoundedRectangle(cornerRadius: normalize(12))
                    .stroke(
                        isComplete ? Color(hex: frameColor).opacity(0.3) : .white.opacity(0.1),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .disabled(onTap == nil)
        .opacity(onTap == nil ? 0.5 : 1)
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
