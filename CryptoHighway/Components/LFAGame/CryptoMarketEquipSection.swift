//
//  CryptoMarketEquipSection.swift
//  CryptoHighway
//
//  CryptoMarket equipment slots — keyboard equip/unequip
//

import SwiftUI
import Kingfisher

struct CryptoMarketEquipSection: View {
    @EnvironmentObject var lfaVM: LFAViewModel

    @State private var selectedSlot: Int? = nil
    @State private var showPickerSheet: Bool = false
    @State private var showActionSheet: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(AppLocale.t("lfa.equipment.cryptoTitle"))
                .font(.inter(normalize(11), weight: .bold))
                .foregroundStyle(Color.rdlSolukIkincil)
                .tracking(1.5)

            HStack(spacing: normalizeWidth(12)) {
                ForEach(1...3, id: \.self) { slot in
                    equipSlotCard(
                        slot: slot,
                        item: lfaVM.cryptoEquippedItem(forSlot: slot)
                    )
                }
            }
        }
        // Blok 263 — ağ çağrısı ilk kuruluş turundan sonraki tura (`.task`);
        // LFAEquipmentSection ile aynı rol, davranış aynen.
        .task {
            #if DEBUG || SK_K4_ABLATION
            await SKK4Ablation.taskGecik()   // Blok 365 K4 (v) ölçüm anahtarı; varsayılan kapalı
            #endif
            lfaVM.fetchCryptoEquippedItems()
        }
        .sheet(isPresented: $showPickerSheet) {
            itemPickerSheet
                .presentationDetents([.medium, .large])
                .presentationContentInteraction(.scrolls)
                .presentationDragIndicator(.visible)
                .presentationBackground { DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")) }
        }
        .confirmationDialog(
            AppLocale.t("equip.slot.label", selectedSlot ?? 1),   // Onay 287 G11 (6a)
            isPresented: $showActionSheet,
            titleVisibility: .visible
        ) {
            Button(AppLocale.t("item.swap")) {
                lfaVM.fetchCryptoAvailableItems()
                showPickerSheet = true
            }
            Button(AppLocale.t("item.unequip"), role: .destructive) {
                guard let slot = selectedSlot else { return }
                lfaVM.unequipCryptoItem(slot: slot)
            }
            Button(AppLocale.t("common.cancel"), role: .cancel) {}
        }
    }

    // MARK: - Slot Card

    private func equipSlotCard(slot: Int, item: EquippedGameItem?) -> some View {
        Button {
            hapticFeedback()   // 12.0 · slot seçimi
            selectedSlot = slot
            if item != nil {
                showActionSheet = true
            } else {
                lfaVM.fetchCryptoAvailableItems()
                showPickerSheet = true
            }
        } label: {
            VStack(spacing: normalizeHeight(6)) {
                if let item {
                    TierFrameView(tier: item.tierInfo.tier, size: .small, motif: TierFrameMotif.forItemCode(item.itemCode)) {
                        ItemIcon(itemCode: item.itemCode, imageUrl: item.imageUrl, tier: item.tierInfo.tier)
                    }

                    // 🔴 İKİZ KUSUR (2026-09-14 · indeks:21.199). Hemen ÜSTTE
                    //    bir `TierFrameView` var — kademe ÇERÇEVEDE söyleniyor.
                    //    Adın da kademe rengini taşıması, kartı o renge boyar
                    //    ve kazanılan parça bir hata yüzeyi gibi okunur
                    //    (LFA ekipman ekranında piksel ölçüldü: %19 kırmızı).
                    Text(item.displayName)
                        .font(.inter(normalize(10), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                } else {
                    RoundedRectangle(cornerRadius: normalize(8))
                        .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [6]))
                        .foregroundStyle(Color.rdlMetin.opacity(0.2))
                        .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                        .overlay(
                            Image(systemName: "plus")
                                .font(.system(size: normalize(16), weight: .medium))
                                .foregroundStyle(Color.rdlSolukIkincil)
                        )

                    Text(AppLocale.t("equip.slot.label", slot))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(8))
            .background {
                TransparentBlurView(removeAllFilters: true)
                    .blur(radius: 4, opaque: true)
                    .background(Color.rdlMetin.opacity(0.05))
            }
            .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
            .overlay(
                RoundedRectangle(cornerRadius: normalize(12))
                    .stroke(
                        item != nil ? Color.brandCyan.opacity(0.3) : Color.rdlMetin.opacity(0.1),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Picker Sheet

    private var itemPickerSheet: some View {
        // Legacy crypto picker — slot-spesifik filter. Sadece SEÇİLİ slot'a
        // takılı item gizlenir; başka slot'lardakiler swap için kalır.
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
        let mevcutEsya = selectedSlot.flatMap { lfaVM.cryptoEquippedItem(forSlot: $0) }
        let currentSlotItemId = mevcutEsya?.id
        let pickerItems = lfaVM.cryptoAvailableItems.filter { $0.id != currentSlotItemId }

        return VStack(spacing: 0) {
            Text(AppLocale.t("equip.toSlot", selectedSlot ?? 1))
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .padding(.top, normalizeHeight(20))
                .padding(.bottom, normalizeHeight(12))

            // Slottaki mevcut eşya — ADIYLA, seviyesiyle ve (varsa) statıyla.
            if let mevcut = mevcutEsya {
                HStack(spacing: normalizeWidth(6)) {
                    Text(AppLocale.t("equip.current.label"))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .rdlYazi(.satir)
                    // i18n:[K] 2026-09-10 — EŞYA ADI — kayıtlı hüküm gereği [K] mühürlü ve DEĞİŞMEZ: bunlar eşyadır, mekanik değil.
                    Text(mevcut.displayName)
                        .font(.inter(normalize(12), weight: .semibold))
                        .foregroundStyle(mevcut.tierInfo.tier.nameColor)
                        .lineLimit(1)
                    if let taslak = ItemBlueprint.from(itemCode: mevcut.itemCode),
                       let etki = taslak.statSatiri(level: mevcut.level ?? 0) {
                        Text(etki)
                            .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                            .foregroundStyle(Color.rdlSoluk)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.bottom, normalizeHeight(8))
                .accessibilityElement(children: .combine)
            }


            if pickerItems.isEmpty {
                Spacer()
                Text(AppLocale.t("lfa.equipment.empty"))
                    .font(.inter(normalize(14), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                Spacer()
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: normalizeHeight(8)) {
                        ForEach(pickerItems) { item in
                            Button {
                                // 12.0 · EŞYAYI GERÇEKTEN KUŞANAN tuş.
                                hapticFeedback(style: .medium)
                                guard let slot = selectedSlot else { return }
                                lfaVM.equipCryptoItem(userItemId: item.id, slot: slot, tier: item.tierInfo.tier, itemCode: item.itemCode) {
                                    showPickerSheet = false
                                }
                            } label: {
                                HStack(spacing: normalizeWidth(12)) {
                                    TierFrameView(tier: item.tierInfo.tier, size: .medium, motif: TierFrameMotif.forItemCode(item.itemCode)) {
                                        ItemIcon(itemCode: item.itemCode, imageUrl: item.imageUrl, tier: item.tierInfo.tier)
                                    }

                                    VStack(alignment: .leading, spacing: 2) {
                                        // 🔴 İKİZ KUSUR (indeks:21.199) — satırın
                                        //    SOLUNDA `TierFrameView(.medium)` var.
                                        Text(item.displayName)
                                            .font(.inter(normalize(14), weight: .semibold))
                                            .foregroundStyle(Color.rdlMetin)

                                        Text("Qty: \(item.availableQuantity)")
                                            .font(.inter(normalize(11), weight: .medium))
                                            .foregroundStyle(Color.rdlSolukIkincil)
                                        if let taslak = ItemBlueprint.from(itemCode: item.itemCode),
                                           let etki = taslak.statSatiri(level: item.level ?? 0) {
                                            // Adayın statı — kıyasın öteki yarısı.
                                            Text(etki)
                                                .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                                                .foregroundStyle(Color.rdlSoluk)
                                                .lineLimit(1)
                                        }
                                    }

                                    Spacer()

                                    Image(systemName: "chevron.right")
                                        .font(.system(size: normalize(12)))
                                        .foregroundStyle(Color.rdlSolukIkincil)
                                }
                                .padding(normalizeWidth(12))
                                // 🔴 KENAR ARTIK KARTIN — VIP'İN DİLİ (2026-09-15 · hüküm 21.230)
                                //    VIP ölçüldü: kaplarının kenarının 5/5'i KARTIN KENDİ AKSANI,
                                //    sabit bir marka rengi DEĞİL. Reader'ın "anatomik nizam" dediği
                                //    şeyin bir parçası bu: her kap kim olduğunu KENARIYLA söylüyor.
                                //    Bu satır bir EŞYAYI gösteriyor ve eşyanın kimliği kademesidir —
                                //    ikonu zaten `TierFrameView(tier:)` ile o rengi taşıyor, kabı
                                //    taşımıyordu. Yetenek kanonda ZATEN VARDI (`accent:`); 69
                                //    çağrının yalnız 7'si kullanıyordu.
                                .cardStyle(
                                    cornerRadius: normalize(8),
                                    accent: item.tierInfo.tier.frameBorderColor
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
