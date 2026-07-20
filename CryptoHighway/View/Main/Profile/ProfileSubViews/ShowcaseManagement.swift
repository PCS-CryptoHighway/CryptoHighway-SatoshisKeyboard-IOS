//
//  ShowcaseManagement.swift
//  CryptoHighway
//

import SwiftUI

struct ShowcaseManagement: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel
    @StateObject private var showcaseVM = ShowcaseViewModel()

    var body: some View {
        ZStack {
            Color.colorTabBar
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                ZStack(alignment: .top) {
                    StarfieldBackdrop(
                        starCount: 50,
                        height: normalizeHeight(180),
                        accent: Color.brandGold
                    )

                    VStack(spacing: normalizeHeight(16)) {
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                            .font(.system(size: normalize(13), weight: .bold))
                            .foregroundStyle(Color.brandGold)
                        Text("SHOWCASE")
                            .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.brandGold)
                            .tracking(2.5)
                    }
                    .padding(.top, normalizeHeight(12))

                    // Title + slot counter
                    HStack {
                        Text("3-Slot Display")
                            .font(.dmSans(normalize(20), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                        Spacer()
                        Text("\(showcaseVM.selectedItemIds.count) / 3")
                            .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.brandGold)
                            .padding(.horizontal, normalizeWidth(10))
                            .padding(.vertical, normalizeHeight(4))
                            .background(
                                Capsule()
                                    .fill(Color.brandGold.opacity(0.12))
                                    .overlay(Capsule().strokeBorder(Color.brandGold.opacity(0.4), lineWidth: 0.5))
                            )
                    }
                    .padding(.horizontal, normalizeWidth(16))

                    // Current showcase preview
                    currentShowcasePreview
                        .padding(.horizontal, normalizeWidth(16))

                    // Inventory picker
                    Text("Select items from your inventory")
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.5))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, normalizeWidth(16))

                    if showcaseVM.isLoading {
                        ProgressView()
                            .tint(.brand)
                            .padding(.top, normalizeHeight(20))
                    } else {
                        inventoryPicker
                    }

                    // Save button
                    Button {
                        showcaseVM.saveShowcase {
                            // Kimlik-kürasyon anı — dünyaya hangi yüzünü
                            // göstereceğini seçtin; sessiz toast değil, imza.
                            SFXManager.shared.playEnhanced(.win, haptic: .successPop)
                            let accentHex: String
                            switch IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "") {
                            case .bushido: accentHex = "D9A441"
                            case .tempest: accentHex = "35E0FF"
                            case .tetsu:   accentHex = "E0562B"
                            case nil:      accentHex = "2DD4A8"
                            }
                            NotificationCenter.default.post(
                                name: .showInAppToast,
                                object: nil,
                                userInfo: ["title": "Showcase Set", "message": "This is the face you show.", "icon": "checkmark.circle.fill", "color": accentHex]
                            )
                        }
                    } label: {
                        if showcaseVM.isSaving {
                            ProgressView()
                                .tint(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, normalizeHeight(14))
                                .background(
                                    RoundedRectangle(cornerRadius: normalize(12))
                                        .fill(Color.brand.opacity(0.6))
                                )
                        } else {
                            Text("Save Showcase")
                                .font(.inter(normalize(14), weight: .bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, normalizeHeight(14))
                                .background(
                                    RoundedRectangle(cornerRadius: normalize(12))
                                        .fill(Color.brand)
                                )
                        }
                    }
                    .disabled(showcaseVM.isSaving)
                    .padding(.horizontal, normalizeWidth(16))

                    if let error = showcaseVM.errorMessage {
                        Text(error)
                            .font(.inter(normalize(12), weight: .medium))
                            .foregroundStyle(.colorError)
                            .padding(.horizontal, normalizeWidth(16))
                    }

                        Spacer()
                            .frame(height: normalizeHeight(32))
                    }
                }
            }
        }
        .onAppear {
            showcaseVM.fetchShowcase()
            userVM.getUserItems(forceRefresh: true)
        }
        .pageTitle("Showcase")
    }

    // MARK: - Current Showcase Preview

    private var currentShowcasePreview: some View {
        HStack(spacing: normalizeWidth(12)) {
            ForEach(0..<3, id: \.self) { index in
                if index < showcaseVM.showcaseItems.count {
                    let item = showcaseVM.showcaseItems[index]
                    VStack(spacing: normalizeHeight(4)) {
                        ItemIcon(itemCode: nil, imageUrl: item.imageUrl, size: normalizeWidth(48))
                        .clipShape(RoundedRectangle(cornerRadius: normalize(8)))

                        Text(item.name)
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(.colorTextDark)
                            .lineLimit(1)
                    }
                    .frame(width: normalizeWidth(80))
                } else {
                    VStack(spacing: normalizeHeight(4)) {
                        RoundedRectangle(cornerRadius: normalize(8))
                            .fill(Color.colorTextDark.opacity(0.05))
                            .frame(width: normalizeWidth(48), height: normalizeWidth(48))
                            .overlay(
                                Image(systemName: "plus")
                                    .font(.system(size: normalize(16)))
                                    .foregroundStyle(.colorTextDark.opacity(0.2))
                            )

                        Text("Empty")
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.3))
                    }
                    .frame(width: normalizeWidth(80))
                }
            }
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.colorTextDark.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color.brand.opacity(0.15), lineWidth: 1)
                )
        )
    }

    // MARK: - Inventory Picker

    private var inventoryPicker: some View {
        LazyVStack(spacing: normalizeHeight(8)) {
            ForEach(userVM.userItems) { item in
                let isSelected = showcaseVM.selectedItemIds.contains(item.id)
                let isFull = showcaseVM.selectedItemIds.count >= 3

                Button {
                    // Vitrin kürasyonu — seçim fısıltısı (feeling).
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    showcaseVM.toggleItem(item.id)
                } label: {
                    HStack(spacing: normalizeWidth(12)) {
                        // Sergi picker'ında kazanılmış tier çerçevesi (sergilenecek
                        // item'lar çıplak değil — tam da sergi anında statü görünür).
                        TierFrameView(
                            tier: item.tierInfo.tier,
                            size: .small,
                            motif: TierFrameMotif.forItemCode(item.itemCode)
                        ) {
                            ItemIcon(
                                itemCode: item.itemCode,
                                imageUrl: item.imageUrl,
                                tier: item.tierInfo.tier,
                                gilded: item.isGilded
                            )
                        }

                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.displayName)
                                .font(.inter(normalize(14), weight: .medium))
                                .foregroundStyle(.colorTextDark)
                            Text("x\(item.quantity)")
                                .font(.dmSans(normalize(11), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.5))
                        }

                        Spacer()

                        Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: normalize(20)))
                            .foregroundStyle(isSelected ? .brand : .colorTextDark.opacity(0.3))
                    }
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(10))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .fill(isSelected ? Color.brand.opacity(0.08) : Color.colorTextDark.opacity(0.03))
                    )
                }
                .disabled(!isSelected && isFull)
                .opacity(!isSelected && isFull ? 0.4 : 1)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    ShowcaseManagement()
        .environmentObject(AuthViewModel())
        .environmentObject(MainFlowRouter())
        .environmentObject(UserViewModel())
}
