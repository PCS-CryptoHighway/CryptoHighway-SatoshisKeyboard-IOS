//
//  LFAItemEquipSection.swift
//  CryptoHighway
//
//  LFA hub sayfasındaki 3 equipment slot — item giyim/çıkarma
//

import SwiftUI
import Kingfisher

struct LFAItemEquipSection: View {
    @EnvironmentObject var lfaVM: LFAViewModel
    // Adım 6 — boş durumun yönlendiren butonu odaya push atar.
    @EnvironmentObject private var router: MainFlowRouter

    @State private var selectedSlot: Int? = nil
    @State private var showPickerSheet: Bool = false
    @State private var showActionSheet: Bool = false
    /// THE ANTEROOM ② — seçicideki etki-türü süzgeci; sheet her açılışta temiz başlar.
    @State private var secilenTur: ItemBlueprint? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            Text("EQUIPMENT")
                .font(.inter(normalize(11), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(1.5)

            HStack(spacing: normalizeWidth(12)) {
                ForEach(1...3, id: \.self) { slot in
                    equipSlotCard(
                        slot: slot,
                        item: lfaVM.equippedItem(forSlot: slot)
                    )
                }
            }
        }
        .onAppear {
            lfaVM.fetchEquippedItems()
        }
        .sheet(isPresented: $showPickerSheet) {
            itemPickerSheet
                .presentationDetents([.medium, .large])
                .presentationContentInteraction(.scrolls)
                .presentationDragIndicator(.visible)
                .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        }
        .confirmationDialog(
            "Slot \(selectedSlot ?? 1)",
            isPresented: $showActionSheet,
            titleVisibility: .visible
        ) {
            Button(AppLocale.t("item.swap")) {
                lfaVM.fetchAvailableItems()
                secilenTur = nil
                showPickerSheet = true
            }
            Button(AppLocale.t("item.unequip"), role: .destructive) {
                guard let slot = selectedSlot else { return }
                lfaVM.unequipItem(slot: slot)
            }
            Button(AppLocale.t("common.cancel"), role: .cancel) {}
        }
    }

    // MARK: - Slot Card

    private func equipSlotCard(slot: Int, item: EquippedGameItem?) -> some View {
        Button {
            SFXManager.shared.haptic(.selectionChange)
            selectedSlot = slot
            if item != nil {
                showActionSheet = true
            } else {
                lfaVM.fetchAvailableItems()
                secilenTur = nil
                showPickerSheet = true
            }
        } label: {
            VStack(spacing: normalizeHeight(6)) {
                if let item {
                    TierFrameView(tier: item.tierInfo.tier, size: .small, motif: TierFrameMotif.forItemCode(item.itemCode)) {
                        ItemIcon(itemCode: item.itemCode, imageUrl: item.imageUrl, tier: item.tierInfo.tier)
                    }

                    Text(item.displayName)
                        .font(.inter(normalize(10), weight: .semibold))
                        .foregroundStyle(item.tierInfo.tier.nameColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                } else {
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
                    // Standing etiket (derin-okuma OPEN kalemi) — boş slot
                    // yalnız numara değil, İLERLETEN davet taşır (E-01 dili).
                    Text(AppLocale.t("equip.slot.tap"))
                        .font(.system(size: normalize(7), weight: .semibold, design: .monospaced))
                        .tracking(0.5)
                        .foregroundStyle(.colorTextDark.opacity(0.3))
                }
            }
            .frame(maxWidth: .infinity)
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
                        item != nil ? Color.brandCyan.opacity(0.3) : .white.opacity(0.1),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Picker Sheet

    private var itemPickerSheet: some View {
        // Slot-spesifik filter — sadece SEÇİLİ slot'taki item gizlenir;
        // başka slot'lardaki equipped item'ler swap için picker'da kalır.
        // Eski global filter (tüm equipped) inventory'deki item'leri
        // tamamen gizliyordu — user raporu: "daha iyi item'lerim var ama
        // listede gözükmüyor".
        // ═══ KIYAS (2026-09-09) — ÜÇ İKİZ BİRLİKTE ═══════════════════════
        // 🔴 SEÇİCİ, SLOTTAKİNİ LİSTEDEN ÇIKARIYOR (`filter { $0.id != ... }`)
        // ve başlıkta yalnız "Equip to Slot N" yazıyordu: aday ile slottaki
        // eşya ASLA aynı ekranda değildi. Oyuncu neyi neyle değiştirdiğini
        // göremeden kuşanıyordu. Aynı desen üç dosyada birden yaşıyor
        // (LFAItemEquipSection · CryptoMarketEquipSection · CryptoEquipmentView)
        // ve üçü AYNI turda kapanır — tek yerde kapatılan kusur ikizinde
        // yaşar ([[feedback_ikiz_ekran]]).
        //
        // ⚠ Kıyas SEVİYEYLE sınırlı değil: motora bağlı taslakta stat da
        // yazılır (salt-okur; `computeStat` DONUK).
        let mevcutEsya = selectedSlot.flatMap { lfaVM.equippedItem(forSlot: $0) }
        let currentSlotItemId = mevcutEsya?.id
        let adaylar = lfaVM.availableItems.filter { $0.id != currentSlotItemId }
        // THE ANTEROOM ② (2026-09-10) — kısa liste ETKİ TÜRÜNE göre süzülür;
        // sıralama yalnız aynı birim içinde. Gerekçe ve ölçüm: Anteroom/AnteroomShortlist.swift.
        let pickerItems = AnteroomShortlist.apply(adaylar, kind: secilenTur)

        return VStack(spacing: 0) {
            Text(String(format: AppLocale.t("equip.toSlot"), selectedSlot ?? 1))
                .font(.inter(normalize(18), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .padding(.top, normalizeHeight(20))
                .padding(.bottom, normalizeHeight(12))

            // Slottaki mevcut eşya — ADIYLA, seviyesiyle ve (varsa) statıyla.
            if let mevcut = mevcutEsya {
                HStack(spacing: normalizeWidth(6)) {
                    Text(AppLocale.t("equip.current.label"))
                        .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .tracking(1.5)
                    // i18n:[K] 2026-09-10 — EŞYA ADI — [K] mühürlü kanonik ad; çeviri eşyanın kimliğini böler.
                    Text(mevcut.displayName)
                        .font(.inter(normalize(12), weight: .semibold))
                        .foregroundStyle(mevcut.tierInfo.tier.nameColor)
                        .lineLimit(1)
                    if let taslak = ItemBlueprint.from(itemCode: mevcut.itemCode),
                       let etki = taslak.statSatiri(level: mevcut.level ?? 0) {
                        Text(etki)
                            .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                            .foregroundStyle(.colorTextDark.opacity(0.45))
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.bottom, normalizeHeight(10))
                .accessibilityElement(children: .combine)
            }

            // THE ANTEROOM ② — süzgeç çipleri: yalnız listede adayı olan türler
            // çip olur, yani süzgeç boş liste üretemez (aşağıdaki boş durum
            // "eşyan yok" der ve o cümle yalnız GERÇEKTEN eşya yokken doğrudur).
            if !adaylar.isEmpty {
                AnteroomShortlistFilterRow(items: adaylar, secilen: $secilenTur)
            }

            if pickerItems.isEmpty {
                Spacer()
                // Adım 6 altın standart — çıplak "No items available" yerine
                // sebep + yönlendiren buton (Inventory emsali, tek kanonik ses:
                // drop'un kaynağı Omegatsu'dur). Buton sheet'i kapatır, oyuncuyu
                // odaya götürür.
                EmptyListView(
                    title: AppLocale.t("equip.empty.title"),
                    subtitle: AppLocale.t("equip.empty.reason"),
                    actionTitle: AppLocale.t("equip.empty.cta"),
                    action: {
                        showPickerSheet = false
                        router.pushLFAPlay()
                    }
                )
                Spacer()
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(8)) {
                        ForEach(pickerItems) { item in
                            Button {
                                hapticFeedback()
                                guard let slot = selectedSlot else { return }
                                lfaVM.equipItem(userItemId: item.id, slot: slot, tier: item.tierInfo.tier, itemCode: item.itemCode) {
                                    showPickerSheet = false
                                }
                            } label: {
                                HStack(spacing: normalizeWidth(12)) {
                                    TierFrameView(tier: item.tierInfo.tier, size: .medium, motif: TierFrameMotif.forItemCode(item.itemCode)) {
                                        ItemIcon(itemCode: item.itemCode, imageUrl: item.imageUrl, tier: item.tierInfo.tier)
                                    }

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.displayName)
                                            .font(.inter(normalize(14), weight: .semibold))
                                            .foregroundStyle(item.tierInfo.tier.nameColor)

                                        Text("Qty: \(item.availableQuantity)")
                                            .font(.inter(normalize(11), weight: .medium))
                                            .foregroundStyle(.colorTextDark.opacity(0.4))
                                        if let taslak = ItemBlueprint.from(itemCode: item.itemCode),
                                           let etki = taslak.statSatiri(level: item.level ?? 0) {
                                            // Adayın statı — kıyasın öteki yarısı.
                                            Text(etki)
                                                .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                                                .foregroundStyle(.colorTextDark.opacity(0.45))
                                                .lineLimit(1)
                                        }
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
                            .buttonStyle(LFAPressStyle())
                            .disabled(lfaVM.isEquipActionLoading)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }
}
