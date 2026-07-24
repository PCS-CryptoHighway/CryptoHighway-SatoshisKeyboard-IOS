//
//  Inventory.swift
//  CryptoHighway
//
//  Inventory hub with tier filtering + actionable empty state +
//  tap-to-detail. The previous version showed plain text "No Items Yet"
//  with no path forward — Plan §29 onboarding gap fix.
//

import SwiftUI

struct Inventory: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel

    @State private var selectedFilter: TierFilter = .all
    @State private var detailItem: UserItem? = nil

    // 2026-07-21 — Koleksiyon presence (MLBB koleksiyon bağı): kuşanılan
    // doktrin envanteri "aydınlatır". Kuşanılmamışsa nötr/sessiz — mevcut
    // görsel birebir korunur. One-shot giriş; repeatForever yok.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @State private var entered = false

    /// Takılı doktrin (main). Kuşanılmamışsa nil → tüm presence sessiz.
    private var wornSet: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    /// Header/başlık aksanı — kuşanılmamışsa nötr (brandCyan birebir korunur).
    private var wornAccent: Color? { wornSet?.accent }

    /// Bir item kodunun ait olduğu kimlik hattı imza rengi — hiçbir hatta
    /// değilse nil. MLBB: sahip olunan parça kendi imza renginde parlar.
    private func lineAccent(for code: String) -> Color? {
        IdentitySet.allCases.first { $0.codes.contains(code) }?.accent
    }

    enum TierFilter: String, CaseIterable, Identifiable {
        case all = "All"
        case standard = "Standard"
        case paragon = "Paragon"
        case ancient = "Ancient"
        case primal = "Primal"
        case master = "Masters"

        var id: String { rawValue }

        var color: String {
            switch self {
            case .all:      return "94A3B8"
            case .standard: return "94A3B8"
            case .paragon:  return "60A5FA"
            case .ancient:  return "FB923C"
            case .primal:   return "F87171"
            case .master:   return "FFD700"
            }
        }
    }

    private var filteredItems: [UserItem] {
        let items = userVM.userItems.filter { $0.quantity > 0 }
        switch selectedFilter {
        case .all:
            return items
        case .standard:
            return items.filter { $0.tierInfo.tier == .standard }
        case .paragon:
            return items.filter { $0.tierInfo.tier == .paragon }
        case .ancient:
            return items.filter { $0.tierInfo.tier == .ancient }
        case .primal:
            return items.filter { $0.tierInfo.tier == .primalAncient }
        case .master:
            return items.filter { $0.itemCode.hasSuffix("_MASTER") }
        }
    }

    private var totalCount: Int {
        userVM.userItems.reduce(0) { $0 + $1.quantity }
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            // 2026-05-02 — LFALaser scaffolding.
            VStack(spacing: 0) {
                Spacer().frame(height: normalizeHeight(60))
                StarfieldBackdrop(
                    starCount: 36,
                    height: normalizeHeight(220),
                    accent: Color.brandCyan
                )
                .allowsHitTesting(false)
                Spacer()
            }
            .ignoresSafeArea(edges: .horizontal)

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                // HUD title strip
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "shippingbox.fill")
                        .font(.system(size: normalize(13), weight: .bold))
                        .foregroundStyle(Color.brandCyan)
                        .shadow(color: Color.brandCyan.glowShadow(), radius: normalize(3))
                    Text("INVENTORY")
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.brandCyan)
                        .tracking(2.5)
                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))
                .padding(.bottom, normalizeHeight(4))
                // Koleksiyon presence — kuşanılıysa başlık hafifçe belirir
                // (one-shot); kuşanılmamışsa sabit/nötr (mevcut davranış).
                .opacity(wornSet == nil ? 1 : (entered ? 1 : 0))
                .offset(y: wornSet == nil ? 0 : (entered ? 0 : normalizeHeight(-4)))

                if userVM.isLoading && userVM.userItems.isEmpty {
                    Spacer()
                    ProgressView().tint(.colorPrimary2)
                    Spacer()
                } else if userVM.userItems.isEmpty {
                    inventoryEmptyState
                } else {
                    summaryHeader
                    filterChips
                    itemList
                }
            }
        }
        .listenToLiveEquity(using: userVM)
        .onAppear {
            DispatchQueue.main.async { userVM.getUserItems() }
            if !entered {
                withAnimation(.easeOut(duration: 0.5)) { entered = true }
            }
        }
        .sheet(item: $detailItem) { item in
            InventoryItemDetail(item: item)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        }
        .pageTitle("Inventory")
    }

    // MARK: - Summary Header

    private var summaryHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("INVENTORY")
                    .font(.inter(normalize(10), weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.45))
                    .tracking(1.5)
                Text("\(filteredItems.count) shown · \(totalCount) total")
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
            }
            Spacer()
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(8))
    }

    // MARK: - Filter Chips

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: normalizeWidth(8)) {
                ForEach(TierFilter.allCases) { filter in
                    Button {
                        SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                        withAnimation(.easeOut(duration: 0.18)) {
                            selectedFilter = filter
                        }
                    } label: {
                        let isSelected = selectedFilter == filter
                        Text(filter.rawValue)
                            .font(.inter(normalize(12), weight: isSelected ? .black : .semibold))
                            .foregroundStyle(isSelected ? .colorBackgroundDark : Color(hex: filter.color))
                            .padding(.horizontal, normalizeWidth(14))
                            .padding(.vertical, normalizeHeight(8))
                            .background(
                                Capsule()
                                    .fill(isSelected ? Color(hex: filter.color) : Color(hex: filter.color).opacity(0.12))
                            )
                    }
                    .buttonStyle(LFAPressStyle())
                }
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .padding(.bottom, normalizeHeight(12))
    }

    // MARK: - Item List

    private var itemList: some View {
        Group {
            if filteredItems.isEmpty {
                VStack(spacing: normalizeHeight(8)) {
                    Spacer()
                    Image(systemName: "tray")
                        .font(.system(size: normalize(32), weight: .light))
                        .foregroundStyle(.colorTextDark.opacity(0.35))
                    Text("No \(selectedFilter.rawValue) items yet")
                        .font(.inter(normalize(14), weight: .semibold))
                        .foregroundStyle(.colorTextDark.opacity(0.55))
                    Text("Switch filter or earn items via Omegatsu drops + Forge.")
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, normalizeWidth(28))
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: normalizeHeight(8)) {
                        ForEach(filteredItems) { item in
                            Button {
                                hapticFeedback()
                                detailItem = item
                            } label: {
                                InventoryPageItem(
                                    imageName: item.imageUrl,
                                    quantity: item.quantity,
                                    title: item.displayName,
                                    description: item.description,
                                    tierInfo: item.tierInfo,
                                    itemCode: item.itemCode,
                                    gilded: item.isGilded
                                )
                            }
                            .buttonStyle(LFAPressStyle())
                            // Koleksiyon imza vurgusu — doktrin kuşanılıyken
                            // sahip olunan kimlik parçası kendi imza renginde
                            // hafifçe parlar (MLBB). Kuşanılmamışsa/kimlik-dışı
                            // item'da .clear → sessiz. Salt katman.
                            .shadow(
                                color: wornSet != nil
                                    ? (lineAccent(for: item.itemCode)?.glowShadow() ?? .clear)
                                    : .clear,
                                radius: normalize(4)
                            )
                        }

                        // Dalga 4 P6 — CODEX: koleksiyonun bütünü (Diablo
                        // set sayfası gestalt'ı). Sahip olunmayan yalnız
                        // silüettir — dürüst eksiklik, sahte kıtlık değil.
                        codexSection
                    }
                    .padding(.top, normalizeHeight(4))
                    .padding(.bottom, normalizeHeight(60))
                }
            }
        }
    }

    // MARK: - CODEX (Dalga 4 P6 — kimlik hattı koleksiyon gestalt'ı)

    private var codexSection: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Text("CODEX")
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(.white.opacity(0.55))
                .tracking(2)
                .padding(.top, normalizeHeight(20))

            ForEach(IdentitySet.allCases, id: \.rawValue) { set in
                codexRow(set)
            }
        }
        .padding(.horizontal, normalizeWidth(4))
    }

    @ViewBuilder
    private func codexRow(_ set: IdentitySet) -> some View {
        let ownedItems = userVM.userItems.filter { $0.quantity > 0 }
        let ownedCodes = Set(ownedItems.map(\.itemCode))
        let complete = set.isComplete(in: userVM.userItems)

        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(set.rawValue.uppercased())
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .foregroundStyle(set.accent)
                    .tracking(1.5)
                if complete {
                    // Kazanılan unvan — brandGold kanon.
                    Text(set.title)
                        .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                        .tracking(0.8)
                        .foregroundStyle(Color(hex: "020E14"))
                        .padding(.horizontal, normalizeWidth(5))
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color.brandGold))
                }
                Spacer()
                Text("\(set.codes.filter { ownedCodes.contains($0) }.count)/\(set.codes.count)")
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.4))
            }

            HStack(alignment: .top, spacing: normalizeWidth(8)) {
                ForEach(set.codes, id: \.self) { code in
                    if let owned = ownedItems.first(where: { $0.itemCode == code }) {
                        ItemIcon(
                            itemCode: code,
                            imageUrl: nil,
                            size: normalize(40),
                            tier: owned.tierInfo.tier,
                            gilded: owned.isGilded
                        )
                    } else {
                        // UNFORGED silüet → TAP: parçanın GERÇEK kaynağına
                        // götürür. Kimlik relic'leri DROP-ONLY (LFA Omegatsu —
                        // doğrulanmış tek kaynak: Caravan Items "Coming Soon",
                        // hiçbir pack bunları grant etmez) → pushLFA. Sahte
                        // satın-alma yolu YOK. Album'ın "tutkalı": görünür
                        // boşluk artık onu doldurma yolunun kendisi.
                        Button {
                            hapticFeedback()
                            SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                            router.pushLFA()
                        } label: {
                            VStack(spacing: 3) {
                                ItemIcon(itemCode: code, imageUrl: nil, size: normalize(40))
                                    .opacity(0.12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: normalize(8))
                                            .stroke(
                                                set.accent.opacity(0.25),
                                                style: StrokeStyle(lineWidth: 1, dash: [3, 3])
                                            )
                                    )
                                Text("UNFORGED")
                                    .font(.system(size: normalize(6), weight: .bold, design: .monospaced))
                                    .foregroundStyle(.white.opacity(0.25))
                                    .tracking(0.5)
                            }
                        }
                        .buttonStyle(LFAPressStyle())
                    }
                }
                Spacer(minLength: 0)
            }

            // Devre durumu — tam set kesintisiz, eksikte kesikli (P6 dili).
            IdentityCircuitLine()
                .stroke(
                    complete ? set.accent.opacity(0.25) : Color.white.opacity(0.12),
                    style: StrokeStyle(lineWidth: 1, dash: complete ? [] : [2, 3])
                )
                .frame(height: 1)

            // Edinme köprüsü — DÜRÜST kaynak + yakınlık. Eksik sette silüetler
            // LFA drop'undan gelir (doğrulanmış tek gerçek kaynak; sahte
            // satın-alma yolu YOK). 3-4/5'te CharacterHeroCard köprü diliyle
            // birebir tutarlı eşik-yakınlığı; <3/5'te nötr keşif. accent
            // (kazanılmamış → brandGold DEĞİL). Tek-atış, statik, repeatForever
            // yok. Silüet dolduğunda mevcut SetCompletionHost töreni ateşlenir.
            if !complete {
                let remaining = set.codes.filter { !ownedCodes.contains($0) }.count
                let nearing = (set.codes.count - remaining) >= 3
                Button {
                    hapticFeedback()
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    router.pushLFA()
                } label: {
                    HStack(spacing: normalizeWidth(5)) {
                        Text(nearing
                             ? "◇  \(remaining) RELIC\(remaining == 1 ? "" : "S") FROM \(set.title)  ◇"
                             : "WON IN LFA · OMEGATSU DROPS")
                            .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                            .foregroundStyle(set.accent.opacity(nearing ? 0.9 : 0.55))
                            .tracking(1)
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.system(size: normalize(7), weight: .bold))
                            .foregroundStyle(set.accent.opacity(0.5))
                    }
                    .padding(.top, normalizeHeight(2))
                }
                .buttonStyle(LFAPressStyle())
            }
        }
        .padding(.vertical, normalizeHeight(4))
    }

    // MARK: - Empty State (no items at all)

    private var inventoryEmptyState: some View {
        VStack(spacing: normalizeHeight(14)) {
            Spacer()
            Image(systemName: "shippingbox.fill")
                .font(.system(size: normalize(56), weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.brandBlue, Color.brandMuted],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            Text("Inventory Empty")
                .font(.inter(normalize(17), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text("Complete an Omegatsu in LFA for your first drop. Higher combo = better odds.")
                .font(.inter(normalize(13), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.55))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(36))

            Button {
                // Plan §51 — Plan §44 defect fix. BottomTab.lfa tab bar'dan
                // kaldırıldı; LFAPlayView push destination olarak kayıtlı.
                router.pushLFA()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "scope")
                    Text("Open Laser Focus Again")
                }
                .font(.inter(normalize(13), weight: .black))
                .foregroundStyle(.colorBackgroundDark)
                .padding(.horizontal, normalizeWidth(18))
                .padding(.vertical, normalizeHeight(12))
                .background(
                    Capsule().fill(Color.brandCyan)
                )
            }
            .buttonStyle(LFAPressStyle())
            .padding(.top, normalizeHeight(8))

            Spacer()
        }
    }
}

// MARK: - Detail Sheet

private struct InventoryItemDetail: View {
    let item: UserItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: normalizeHeight(16)) {
                // Tier-styled header
                ZStack {
                    RoundedRectangle(cornerRadius: normalize(16))
                        .fill(item.tierInfo.tier.backgroundColor.opacity(0.6))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(16))
                                .stroke(item.tierInfo.tier.frameBorderColor, lineWidth: 2)
                        )
                        .frame(height: normalizeHeight(140))

                    VStack(spacing: normalizeHeight(8)) {
                        Text(item.tierInfo.tier.rawValue.replacingOccurrences(of: "_", with: " ").capitalized)
                            .font(.inter(normalize(11), weight: .black))
                            .foregroundStyle(item.tierInfo.tier.nameColor)
                            .tracking(1.5)
                        Text(item.displayName)
                            .font(.dmSans(normalize(20), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.horizontal, normalizeWidth(20))
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))

                // Quantity card
                HStack {
                    statBlock(label: "QUANTITY", value: "\(item.availableQuantity)")
                    statBlock(label: "LEVEL", value: levelLabel(item.level))
                    statBlock(label: "CODE", value: item.itemCode)
                }
                .padding(.horizontal, normalizeWidth(16))

                // Description
                if !item.description.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("DESCRIPTION")
                            .font(.inter(normalize(10), weight: .bold))
                            .foregroundStyle(.colorTextDark.opacity(0.45))
                            .tracking(1.5)
                        Text(item.description)
                            .font(.inter(normalize(13), weight: .regular))
                            .foregroundStyle(.colorTextDark.opacity(0.75))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(normalize(14))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Color.colorBackgroundDark.opacity(0.4))
                    )
                    .padding(.horizontal, normalizeWidth(16))
                }

                Spacer().frame(height: normalizeHeight(20))
            }
        }
    }

    private func statBlock(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.inter(normalize(9), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.45))
                .tracking(1.2)
            Text(value)
                .font(.inter(normalize(13), weight: .black))
                .foregroundStyle(.colorTextDark)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(10))
        .background(
            RoundedRectangle(cornerRadius: normalize(10))
                .fill(Color.colorBackgroundDark.opacity(0.4))
        )
    }

    private func levelLabel(_ level: Int) -> String {
        let info = TierDisplayInfo.from(internalLevel: level)
        if info.isPrimalAncient { return "MAX" }
        let dl = info.displayLevel ?? 0
        return "+\(dl)"
    }
}

#Preview {
    Inventory()
        .environmentObject(UserViewModel())
        .environmentObject(MainFlowRouter())
}
