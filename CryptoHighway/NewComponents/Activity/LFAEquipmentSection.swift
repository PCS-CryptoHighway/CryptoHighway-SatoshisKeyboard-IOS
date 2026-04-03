//
//  LFAEquipmentSection.swift
//  CryptoHighway
//

import SwiftUI
import Kingfisher

struct LFAEquipmentSection: View {
    @EnvironmentObject var lfaVM: LFAViewModel

    @State private var selectedSlot: Int? = nil
    @State private var showPickerSheet: Bool = false
    @State private var showActionSheet: Bool = false

    var body: some View {
        HStack(spacing: normalizeWidth(12)) {
            ForEach(1...3, id: \.self) { slot in
                EquipmentSlotView(
                    slot: slot,
                    item: lfaVM.equippedItem(forSlot: slot),
                    onEmptyTap: {
                        selectedSlot = slot
                        lfaVM.fetchAvailableItems()
                        showPickerSheet = true
                    },
                    onFilledTap: {
                        selectedSlot = slot
                        showActionSheet = true
                    }
                )
            }
        }
        .onAppear {
            lfaVM.fetchEquippedItems()
        }
        .sheet(isPresented: $showPickerSheet) {
            EquipmentPickerSheet(
                slot: selectedSlot ?? 1,
                items: lfaVM.availableItems,
                isLoading: lfaVM.isEquipActionLoading,
                onSelect: { item in
                    guard let slot = selectedSlot else { return }
                    lfaVM.equipItem(userItemId: item.id, slot: slot) {
                        showPickerSheet = false
                    }
                }
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
            .presentationBackground(Color.colorTabBar)
        }
        .confirmationDialog(
            "Slot \(selectedSlot ?? 1)",
            isPresented: $showActionSheet,
            titleVisibility: .visible
        ) {
            Button("Swap Item") {
                lfaVM.fetchAvailableItems()
                showPickerSheet = true
            }
            Button("Unequip", role: .destructive) {
                guard let slot = selectedSlot else { return }
                lfaVM.unequipItem(slot: slot)
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}

// MARK: - Single Slot View
struct EquipmentSlotView: View {
    let slot: Int
    let item: EquippedGameItem?
    let onEmptyTap: () -> Void
    let onFilledTap: () -> Void

    var body: some View {
        Button {
            if item != nil { onFilledTap() } else { onEmptyTap() }
        } label: {
            VStack(spacing: normalizeHeight(6)) {
                if let item {
                    // Filled slot
                    KFImage(URL(string: item.imageUrl))
                        .placeholder {
                            ProgressView()
                                .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                        }
                        .cacheMemoryOnly()
                        .resizable()
                        .scaledToFit()
                        .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                        .clipShape(RoundedRectangle(cornerRadius: normalize(8)))

                    Text(item.name)
                        .font(.inter(normalize(10), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                        .lineLimit(1)

                    // Stat label
                    if let blueprint = ItemBlueprint.from(itemCode: item.itemCode) {
                        let level = item.level ?? 1
                        let stat = blueprint.computeStat(level: level)
                        Text(String(format: "%.1f", stat))
                            .font(.inter(normalize(9), weight: .bold))
                            .foregroundStyle(Color(hex: "2DD4A8"))
                    }
                } else {
                    // Empty slot
                    RoundedRectangle(cornerRadius: normalize(8))
                        .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                        .foregroundStyle(.colorTextDark.opacity(0.2))
                        .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                        .overlay(
                            Image(systemName: "plus")
                                .font(.system(size: normalize(16), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.3))
                        )

                    Text("Slot \(slot)")
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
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
                        item != nil ? Color(hex: "2DD4A8").opacity(0.3) : .white.opacity(0.1),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// MARK: - Picker Sheet
struct EquipmentPickerSheet: View {
    let slot: Int
    let items: [UserGameItem]
    let isLoading: Bool
    let onSelect: (UserGameItem) -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text("Equip to Slot \(slot)")
                .font(.inter(normalize(18), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .padding(.top, normalizeHeight(20))
                .padding(.bottom, normalizeHeight(12))

            if items.isEmpty {
                Spacer()
                Text("No items available")
                    .font(.inter(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                Spacer()
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(8)) {
                        ForEach(items) { item in
                            pickerRow(item: item)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                }
            }
        }
    }

    private func pickerRow(item: UserGameItem) -> some View {
        Button {
            onSelect(item)
        } label: {
            HStack(spacing: normalizeWidth(12)) {
                KFImage(URL(string: item.imageUrl))
                    .placeholder {
                        ProgressView()
                            .frame(width: normalizeWidth(36), height: normalizeWidth(36))
                    }
                    .cacheMemoryOnly()
                    .resizable()
                    .scaledToFit()
                    .frame(width: normalizeWidth(36), height: normalizeWidth(36))
                    .clipShape(RoundedRectangle(cornerRadius: normalize(6)))

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name)
                        .font(.inter(normalize(14), weight: .semibold))
                        .foregroundStyle(.colorTextDark)

                    HStack(spacing: normalizeWidth(8)) {
                        if let level = item.level {
                            Text("Lv.\(level)")
                                .font(.inter(normalize(11), weight: .bold))
                                .foregroundStyle(Color(hex: "2DD4A8"))
                        }
                        Text("Qty: \(item.availableQuantity)")
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.4))
                    }
                }

                Spacer()

                // Stat preview
                if let blueprint = ItemBlueprint.from(itemCode: item.itemCode) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(blueprint.statName)
                            .font(.inter(normalize(9), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.4))
                        Text(String(format: "%.1f", blueprint.computeStat(level: item.level ?? 1)))
                            .font(.inter(normalize(13), weight: .bold))
                            .foregroundStyle(Color(hex: "2DD4A8"))
                    }
                }

                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(12)))
                    .foregroundStyle(.colorTextDark.opacity(0.3))
            }
            .padding(normalizeWidth(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(10))
                    .fill(.colorBlack.opacity(0.2))
            )
        }
        .buttonStyle(.plain)
        .disabled(isLoading)
    }
}

#Preview {
    ZStack {
        Color.colorTabBar.ignoresSafeArea()
        LFAEquipmentSection()
            .environmentObject(LFAViewModel())
            .padding()
    }
}
