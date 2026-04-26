//
//  QuantumForgeView.swift
//  CryptoHighway
//
//  Quantum Forge — Item refinement screen (LoL-inspired)
//

import SwiftUI
import Kingfisher

struct QuantumForgeView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var vm = RefinementViewModel()
    @State private var showItemPicker = false
    @State private var showSacrificePicker = false
    @State private var showForgeAnimation = false

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        // Item Selection / Preview
                        if let item = vm.selectedItem, let preview = vm.preview {
                            targetItemSection(item: item, preview: preview)
                            costAndChanceSection(preview: preview)
                            sacrificeSection(preview: preview)
                            boostScrollSection
                            refineFireSection(preview: preview)
                            forgeButton
                        } else {
                            emptyState
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.bottom, normalizeHeight(40))
                }
                .padding(.top, normalizeHeight(20))
            }

            // Forge animation overlay
            if showForgeAnimation, let result = vm.forgeResult {
                ForgeAnimationOverlay(
                    result: result,
                    itemName: vm.selectedItem?.name ?? "",
                    onDismiss: {
                        showForgeAnimation = false
                        vm.resetForgeState()
                    }
                )
                .transition(.opacity)
            }
        }
        .navigationBarBackButtonHidden()
        .onAppear {
            vm.loadRefinableItems()
        }
        .sheet(isPresented: $showItemPicker) {
            itemPickerSheet
                .presentationDetents([.medium, .large])
                .presentationContentInteraction(.scrolls)
                .presentationDragIndicator(.visible)
                .presentationBackground(Color.colorTabBar)
        }
        .sheet(isPresented: $showSacrificePicker) {
            sacrificePickerSheet
                .presentationDetents([.medium, .large])
                .presentationContentInteraction(.scrolls)
                .presentationDragIndicator(.visible)
                .presentationBackground(Color.colorTabBar)
        }
        .onChange(of: vm.forgeResult) { _, result in
            if result != nil {
                showForgeAnimation = true
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: normalizeHeight(20)) {
            Spacer().frame(height: normalizeHeight(60))

            Image(systemName: "flame.fill")
                .font(.system(size: normalize(60)))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: "F97316"), Color(hex: "EF4444")],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            Text("Select an Item to Forge")
                .font(.inter(normalize(18), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text("Enhance your items to unlock higher tiers")
                .font(.inter(normalize(13), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.5))

            Button {
                showItemPicker = true
            } label: {
                HStack(spacing: normalizeWidth(8)) {
                    Image(systemName: "plus.circle.fill")
                    Text("Choose Item")
                }
                .font(.inter(normalize(15), weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, normalizeWidth(28))
                .padding(.vertical, normalizeHeight(14))
                .background(
                    LinearGradient(
                        colors: [Color(hex: "F97316"), Color(hex: "EF4444")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
            }
        }
    }

    // MARK: - Target Item Section

    private func targetItemSection(item: UserItem, preview: RefinementPreviewResponse) -> some View {
        VStack(spacing: normalizeHeight(12)) {
            // Current item with tier frame
            Button {
                showItemPicker = true
            } label: {
                VStack(spacing: normalizeHeight(8)) {
                    TierFrameView(tier: item.tierInfo.tier, size: .hero) {
                        KFImage(URL(string: item.imageUrl))
                            .placeholder { ProgressView() }
                            .cacheMemoryOnly()
                            .resizable()
                            .scaledToFit()
                    }

                    Text(item.displayName)
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(item.tierInfo.tier.nameColor)
                }
            }

            // Arrow down
            Image(systemName: "arrow.down")
                .font(.system(size: normalize(20), weight: .bold))
                .foregroundStyle(Color(hex: "F97316").opacity(0.6))

            // Next level preview
            VStack(spacing: 4) {
                let nextInfo = TierDisplayInfo.from(internalLevel: preview.nextLevel)
                Text(formatItemName(item.name, level: preview.nextLevel))
                    .font(.inter(normalize(15), weight: .bold))
                    .foregroundStyle(nextInfo.tier.nameColor)

                if preview.isTierUpgrade {
                    Text("TIER UPGRADE!")
                        .font(.inter(normalize(11), weight: .black))
                        .foregroundStyle(.white)
                        .padding(.horizontal, normalizeWidth(12))
                        .padding(.vertical, normalizeHeight(4))
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "F97316"), Color(hex: "EF4444")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(Capsule())
                }
            }
            .padding(normalizeWidth(12))
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: normalize(10))
                    .fill(.colorBlack.opacity(0.3))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .stroke(Color(hex: "F97316").opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .padding(.top, normalizeHeight(8))
    }

    // MARK: - Cost & Chance Section

    private func costAndChanceSection(preview: RefinementPreviewResponse) -> some View {
        HStack(spacing: normalizeWidth(12)) {
            // Cost card
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                Text("COST")
                    .font(.inter(normalize(10), weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .tracking(1)

                HStack(spacing: 6) {
                    Text("$")
                        .font(.inter(normalize(12), weight: .bold))
                        .foregroundStyle(Color(hex: "2DD4A8"))
                    Text(preview.formattedP1xCost.replacingOccurrences(of: "$", with: ""))
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                }

                HStack(spacing: 6) {
                    Image(systemName: "circle.fill")
                        .font(.system(size: 8))
                        .foregroundStyle(Color(hex: "FFD700"))
                    Text(preview.formattedGoldCost)
                        .font(.inter(normalize(12), weight: .bold))
                        .foregroundStyle(Color(hex: "FFD700"))
                }
            }
            .padding(normalizeWidth(12))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: normalize(10))
                    .fill(.colorBlack.opacity(0.3))
            )

            // Chance card — compact 4-row layout (Plan §35.2 + §26):
            //   1) header label + bonus chips inline (right-aligned)
            //   2) big effective % (focal point) + GUARANTEED / base hint
            //   3) progress bar
            //   4) single contextual footer (reachability OR compliance)
            // Eski 7-row stacked layout küçük ekranlarda dağınık + GUARANTEED
            // capsule overflow oluşturuyordu (user: "olcekleri gorsel olarak
            // iyi degil"). Aynı bilgiyi daha net, daha kompakt veriyor.
            VStack(alignment: .leading, spacing: normalizeHeight(10)) {
                // Row 1 — SUCCESS RATE label (left) + bonus chips (right)
                HStack(spacing: normalizeWidth(6)) {
                    Text("SUCCESS RATE")
                        .font(.inter(normalize(10), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .tracking(1)

                    Spacer()

                    if vm.hasEqualLevelBonus {
                        bonusChip("+50% Equal", color: Color(hex: "FFD700"))
                    }
                    if vm.boostScrollsUsed > 0 {
                        bonusChip("+\(vm.boostScrollsUsed * 5)% Boost", color: Color(hex: "60A5FA"))
                    }
                }

                // Row 2 — big effective % + GUARANTEED inline (or "Base X%" hint)
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    Text(String(format: "%.0f%%", vm.effectiveChance))
                        .font(.inter(normalize(28), weight: .black))
                        .foregroundStyle(.colorTextDark)
                        .contentTransition(.numericText())

                    if vm.effectiveChance >= 100 {
                        HStack(spacing: 3) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.system(size: normalize(11), weight: .bold))
                            Text("GUARANTEED")
                                .font(.inter(normalize(10), weight: .black))
                                .tracking(1)
                        }
                        .foregroundStyle(Color(hex: "2DD4A8"))
                    } else {
                        Text(String(format: "Base %.0f%%", preview.baseChance))
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.45))
                    }

                    Spacer()
                }

                // Row 3 — progress bar
                chanceProgressBar

                // Row 4 — single contextual footer.
                // Not-yet-100% AND reachable: "add equal sac + 5 boost".
                // Otherwise: compliance footnote (gambling defense).
                if vm.effectiveChance < 100,
                   preview.baseChance + 75 >= 100 {
                    Text("Add equal-level sacrifice + 5 Boost Scrolls for 100% guaranteed.")
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color(hex: "2DD4A8").opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text("Outcome is deterministic when the 100% conditions are met.")
                        .font(.inter(normalize(9), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(normalizeWidth(12))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: normalize(10))
                    .fill(.colorBlack.opacity(0.3))
            )
        }
    }

    /// Inline rate-bonus chip — tracks the brand chip pattern used
    /// elsewhere (LFA chain hints, App Store metadata "Best value" etc.).
    private func bonusChip(_ text: String, color: Color) -> some View {
        Text(text)
            .font(.inter(normalize(9), weight: .black))
            .foregroundStyle(color)
            .padding(.horizontal, normalizeWidth(6))
            .padding(.vertical, normalizeHeight(2))
            .background(
                Capsule()
                    .fill(color.opacity(0.12))
            )
            .tracking(0.8)
    }

    private var chanceProgressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(.white.opacity(0.1))

                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: chanceBarColors,
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * min(vm.effectiveChance / 100.0, 1.0))
            }
        }
        .frame(height: normalizeHeight(8))
    }

    private var chanceBarColors: [Color] {
        if vm.effectiveChance >= 90 {
            return [Color(hex: "22C55E"), Color(hex: "2DD4A8")]
        } else if vm.effectiveChance >= 50 {
            return [Color(hex: "F97316"), Color(hex: "FFD700")]
        } else {
            return [Color(hex: "EF4444"), Color(hex: "F97316")]
        }
    }

    // MARK: - Sacrifice Section

    private func sacrificeSection(preview: RefinementPreviewResponse) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            Text("MATERIAL")
                .font(.inter(normalize(10), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(1)

            if !vm.useCopyScroll {
                // Sacrifice item slot
                Button {
                    showSacrificePicker = true
                } label: {
                    HStack(spacing: normalizeWidth(12)) {
                        if let sacrifice = vm.selectedSacrifice {
                            TierFrameView(tier: sacrifice.tierInfo.tier, size: .small) {
                                KFImage(URL(string: sacrifice.imageUrl))
                                    .placeholder { ProgressView() }
                                    .cacheMemoryOnly()
                                    .resizable()
                                    .scaledToFit()
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text(sacrifice.displayName)
                                    .font(.inter(normalize(13), weight: .semibold))
                                    .foregroundStyle(sacrifice.tierInfo.tier.nameColor)

                                if vm.hasEqualLevelBonus {
                                    Text("+50% BONUS!")
                                        .font(.inter(normalize(10), weight: .black))
                                        .foregroundStyle(Color(hex: "FFD700"))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(
                                            Capsule().fill(Color(hex: "FFD700").opacity(0.15))
                                        )
                                }
                            }
                        } else {
                            Image(systemName: "plus.circle")
                                .font(.system(size: normalize(24)))
                                .foregroundStyle(Color(hex: "F97316"))
                            Text("Select Sacrifice Item")
                                .font(.inter(normalize(13), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.5))
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: normalize(12)))
                            .foregroundStyle(.colorTextDark.opacity(0.3))
                    }
                    .padding(normalizeWidth(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .fill(.colorBlack.opacity(0.3))
                    )
                }
            }

            // Copy Scroll toggle
            if vm.isCopyScrollAllowed {
                Button {
                    vm.toggleCopyScroll()
                } label: {
                    HStack(spacing: normalizeWidth(12)) {
                        Image(systemName: vm.useCopyScroll ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: normalize(20)))
                            .foregroundStyle(vm.useCopyScroll ? Color(hex: "2DD4A8") : .colorTextDark.opacity(0.3))

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Copy Scroll")
                                .font(.inter(normalize(13), weight: .semibold))
                                .foregroundStyle(.colorTextDark)
                            Text("\(vm.copyScrollCount) available")
                                .font(.inter(normalize(11), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.4))
                        }

                        Spacer()

                        if vm.copyScrollCount == 0 {
                            Image(systemName: "lock.fill")
                                .foregroundStyle(.colorTextDark.opacity(0.3))
                        }
                    }
                    .padding(normalizeWidth(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .fill(.colorBlack.opacity(0.2))
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(10))
                                    .stroke(
                                        vm.useCopyScroll ? Color(hex: "2DD4A8").opacity(0.4) : .clear,
                                        lineWidth: 1
                                    )
                            )
                    )
                }
                .disabled(vm.copyScrollCount == 0)
            } else if let preview = vm.preview, !preview.copyScrollAllowed {
                HStack(spacing: normalizeWidth(8)) {
                    Image(systemName: "lock.fill")
                        .foregroundStyle(.colorTextDark.opacity(0.3))
                    Text("Copy Scroll (Standard +0 to +9 only)")
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.3))
                }
                .padding(normalizeWidth(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(10))
                        .fill(.colorBlack.opacity(0.15))
                )
            }
        }
    }

    // MARK: - Boost Scroll Section

    private var boostScrollSection: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text("BOOST SCROLLS")
                .font(.inter(normalize(10), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(1)

            HStack {
                Button {
                    vm.decrementBoost()
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: normalize(28)))
                        .foregroundStyle(vm.boostScrollsUsed > 0 ? Color(hex: "60A5FA") : .colorTextDark.opacity(0.2))
                }
                .disabled(vm.boostScrollsUsed == 0)

                Spacer()

                VStack(spacing: 2) {
                    Text("\(vm.boostScrollsUsed)/5")
                        .font(.inter(normalize(20), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                    Text("Each scroll = +5% chance")
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                    Text("Available: \(vm.boostScrollCount)")
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.3))
                }

                Spacer()

                Button {
                    vm.incrementBoost()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: normalize(28)))
                        .foregroundStyle(vm.boostScrollsUsed < 5 && vm.boostScrollsUsed < vm.boostScrollCount ? Color(hex: "60A5FA") : .colorTextDark.opacity(0.2))
                }
                .disabled(vm.boostScrollsUsed >= 5 || vm.boostScrollsUsed >= vm.boostScrollCount)
            }
            .padding(normalizeWidth(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(10))
                    .fill(.colorBlack.opacity(0.3))
            )
        }
    }

    // MARK: - Refine Fire Section

    private func refineFireSection(preview: RefinementPreviewResponse) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text("REFINE FIRE (RefineMaster)")
                .font(.inter(normalize(10), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(1)

            HStack(spacing: normalizeWidth(10)) {
                Image(systemName: vm.isRefineMasterExempt ? "checkmark.circle.fill" : (vm.refineMasterSufficient ? "checkmark.circle.fill" : "xmark.circle.fill"))
                    .font(.system(size: normalize(20)))
                    .foregroundStyle(vm.isRefineMasterExempt || vm.refineMasterSufficient ? Color(hex: "2DD4A8") : Color(hex: "EF4444"))

                if vm.isRefineMasterExempt {
                    Text("RefineMaster is exempt from this check")
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color(hex: "2DD4A8"))
                } else if vm.refineMasterSufficient {
                    Text("RefineMaster +\(vm.refineMasterLevel) (sufficient)")
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color(hex: "2DD4A8"))
                } else if vm.hasRefineMaster {
                    Text("RefineMaster insufficient (+\(preview.refineFireRequired) required)")
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color(hex: "EF4444"))
                } else {
                    Text("RefineMaster required")
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color(hex: "EF4444"))
                }
            }
            .padding(normalizeWidth(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(10))
                    .fill(.colorBlack.opacity(0.2))
            )
        }
    }

    // MARK: - Forge Button

    /// User-facing reason the Forge button is disabled. Returns nil when
    /// the button is enabled (canForge=true) so we don't render a hint.
    private var disabledReason: String? {
        guard !vm.canForge else { return nil }
        if vm.isForging { return nil }
        guard vm.selectedItem != nil else { return "Select an item to forge" }
        if !vm.refineMasterSufficient && !vm.isRefineMasterExempt {
            if vm.hasRefineMaster {
                return "RefineMaster +\(vm.refineMasterRequired) required (yours +\(vm.refineMasterLevel))"
            } else {
                return "RefineMaster +\(vm.refineMasterRequired) required — earn one from drops"
            }
        }
        if vm.useCopyScroll {
            return vm.copyScrollCount == 0
                ? "Out of Copy Scrolls"
                : "Copy Scroll ready — tap Forge"
        }
        if vm.selectedSacrifice == nil {
            return "Pick a sacrifice item or toggle Copy Scroll"
        }
        return nil
    }

    private var forgeButton: some View {
        VStack(spacing: normalizeHeight(6)) {
            Button {
                vm.forge()
            } label: {
                HStack(spacing: normalizeWidth(8)) {
                    if vm.isForging {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Image(systemName: "flame.fill")
                        Text("QUANTUM FORGE")
                    }
                }
                .font(.inter(normalize(18), weight: .black))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, normalizeHeight(16))
                .background(
                    Group {
                        if vm.canForge {
                            LinearGradient(
                                colors: [Color(hex: "F97316"), Color(hex: "EF4444")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        } else {
                            Color.gray.opacity(0.3)
                        }
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: normalize(14)))
                .shadow(color: vm.canForge ? Color(hex: "F97316").opacity(0.4) : .clear, radius: 12)
            }
            .disabled(!vm.canForge)

            // Disabled-reason hint — explains WHY the button is disabled
            // so the player isn't left guessing (RefineMaster missing,
            // sacrifice not picked, etc.).
            if let reason = disabledReason {
                HStack(spacing: 4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: normalize(10), weight: .semibold))
                    Text(reason)
                        .font(.inter(normalize(11), weight: .semibold))
                }
                .foregroundStyle(.colorTextDark.opacity(0.55))
                .padding(.horizontal, normalizeWidth(10))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, normalizeHeight(8))
    }

    // MARK: - Item Picker Sheet

    private var itemPickerSheet: some View {
        VStack(spacing: 0) {
            Text("Select Item to Forge")
                .font(.inter(normalize(18), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .padding(.top, normalizeHeight(20))
                .padding(.bottom, normalizeHeight(12))

            if vm.refinableItems.isEmpty && !vm.isLoading {
                // Backend ITEM_BLUEPRINTS sadece master + utility item'larını
                // refineable kabul ediyor (cosmetic ITM_xxx'ler refineable
                // değil). User'a NEDEN boş gözüktüğünü ve nasıl reach
                // edeceğini açıkla.
                VStack(spacing: normalizeHeight(12)) {
                    Spacer()

                    Image(systemName: "wand.and.stars")
                        .font(.system(size: normalize(36), weight: .light))
                        .foregroundStyle(.colorTextDark.opacity(0.35))

                    Text("No refinable items yet")
                        .font(.inter(normalize(15), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.75))

                    Text("Only Master items can be forged: APS, Omegatsu, Fire, Attack, Refine, Ultimate, Keyboard.")
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.45))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, normalizeWidth(28))

                    Text("Earn them via Omegatsu drops or subscription rewards.")
                        .font(.inter(normalize(11), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.35))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, normalizeWidth(32))

                    Spacer()
                }
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(8)) {
                        ForEach(vm.refinableItems) { item in
                            Button {
                                vm.selectItem(item)
                                showItemPicker = false
                            } label: {
                                itemRow(item: item)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }

    // MARK: - Sacrifice Picker Sheet

    private var sacrificePickerSheet: some View {
        VStack(spacing: 0) {
            Text("Select Sacrifice")
                .font(.inter(normalize(18), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .padding(.top, normalizeHeight(20))
                .padding(.bottom, normalizeHeight(12))

            if vm.sacrificeCandidates.isEmpty {
                // Backend rules (refinement.service.ts step 3):
                //   Standard target: same itemId, exact same level
                //   Paragon+ target: same itemId, tier-floor (Paragon+0 /
                //                    Ancient+0) OR same level
                // Boş gözükmesi user'a NEDEN olduğunu açıkla + Copy Scroll
                // alternatifi (Standard +0..+8 only) hint olarak göster.
                let target = vm.selectedItem
                let isStandardTransition = (target?.level ?? 0) < 9
                VStack(spacing: normalizeHeight(12)) {
                    Spacer()

                    Image(systemName: "scribble.variable")
                        .font(.system(size: normalize(36), weight: .light))
                        .foregroundStyle(.colorTextDark.opacity(0.35))

                    Text("No sacrifice candidates")
                        .font(.inter(normalize(15), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.75))

                    if let target {
                        let info = TierDisplayInfo.from(internalLevel: target.level)
                        let needText = target.tierInfo.tier == .standard
                            ? "another \(target.displayName) at the same level (\(info.tier.rawValue.capitalized) +\(info.displayLevel ?? 0))"
                            : "another \(target.displayName) at \(info.tier.rawValue.capitalized) +0 OR \(info.tier.rawValue.capitalized) +\(info.displayLevel ?? 0)"
                        Text("Need \(needText) to burn as material.")
                            .font(.inter(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.5))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, normalizeWidth(28))
                    }

                    if vm.isCopyScrollAllowed && vm.copyScrollCount > 0 && !vm.useCopyScroll {
                        // Actionable alternative — single tap dismisses
                        // picker and toggles Copy Scroll on the main page.
                        Button {
                            vm.toggleCopyScroll()
                            showSacrificePicker = false
                        } label: {
                            HStack(spacing: normalizeWidth(8)) {
                                Image(systemName: "scroll.fill")
                                    .font(.system(size: normalize(13), weight: .semibold))
                                Text("Use Copy Scroll instead (\(vm.copyScrollCount) available)")
                                    .font(.inter(normalize(12), weight: .black))
                                    .tracking(0.5)
                            }
                            .foregroundStyle(.colorBackgroundDark)
                            .padding(.horizontal, normalizeWidth(14))
                            .padding(.vertical, normalizeHeight(10))
                            .background(
                                Capsule()
                                    .fill(Color(hex: "2DD4A8"))
                            )
                        }
                        .buttonStyle(.plain)
                        .padding(.top, normalizeHeight(4))
                    } else if vm.isCopyScrollAllowed && vm.copyScrollCount == 0 {
                        Text("Copy Scroll alternative locked — earn Copy Scrolls from Omegatsu drops or subscription rewards.")
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.5))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, normalizeWidth(28))
                    }

                    Spacer()
                }
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(8)) {
                        ForEach(vm.sacrificeCandidates) { candidate in
                            let isEqualLevel = candidate.level == vm.selectedItem?.level
                            Button {
                                vm.selectedSacrifice = candidate
                                showSacrificePicker = false
                            } label: {
                                HStack(spacing: normalizeWidth(12)) {
                                    itemRow(item: candidate)

                                    if isEqualLevel {
                                        Text("+50%")
                                            .font(.inter(normalize(10), weight: .black))
                                            .foregroundStyle(Color(hex: "FFD700"))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 3)
                                            .background(Capsule().fill(Color(hex: "FFD700").opacity(0.15)))
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }

    // MARK: - Shared Item Row

    private func itemRow(item: UserItem) -> some View {
        HStack(spacing: normalizeWidth(12)) {
            TierFrameView(tier: item.tierInfo.tier, size: .small) {
                KFImage(URL(string: item.imageUrl))
                    .placeholder { ProgressView() }
                    .cacheMemoryOnly()
                    .resizable()
                    .scaledToFit()
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(item.displayName)
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(item.tierInfo.tier.nameColor)
                Text("Qty: \(item.availableQuantity)")
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
            }

            Spacer()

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
}
