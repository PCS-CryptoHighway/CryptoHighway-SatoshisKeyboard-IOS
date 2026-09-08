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
    @ObservedObject private var cosmeticVM = CosmeticViewModel.shared

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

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
                        // 🔴 "3 Slotluk Vitrin" SABİT sayı taşıyordu; slot
                        // satın alınabilir olunca o başlık YALAN söylerdi.
                        // Sayı tek kaynaktan (sunucu) okunur.
                        Text(String(format: AppLocale.t("showcase.nSlot", value: "%d-Slot Display"),
                                    cosmeticVM.showcaseSlots))
                            .font(.dmSans(normalize(20), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                        Spacer()
                        // ZERO LAW (Doktrin 2. Kural) — hiç seçilmemişte "0 / 3"
                        // değil, hedefe bakan biçim.
                        Text(showcaseVM.selectedItemIds.count > 0
                             ? "\(showcaseVM.selectedItemIds.count) / 3"
                             : ZeroLaw.toTarget(3))
                            .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.brandGold)
                            .padding(.horizontal, normalizeWidth(10))
                            .padding(.vertical, normalizeHeight(4))
                            .brandChipBackground(accent: Color.brandGold)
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
                            // Kanonik feedback dili ($+5 pop) — merkez pop, worn
                            // doktrin accent'i pop içinde otomatik çözülür (tek kaynak).
                            NotificationCenter.default.post(
                                name: .realizePop,
                                object: RealizePayload(
                                    heroText: "SHOWCASE SET",
                                    subtitle: AppLocale.t("showcase.theFaceYouShow"),
                                    magnitude: .subtle,
                                    tone: .gain,
                                    sound: .silent
                                )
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

                        slotSatinAlmaSeridi

                        Spacer()
                            .frame(height: normalizeHeight(32))
                    }
                }
            }
        }
        .onAppear {
            showcaseVM.fetchShowcase()
            userVM.getUserItems(forceRefresh: true)
            // [52] — slot tavanı ve fiyat SUNUCUDAN. Bu çağrı olmadan
            // `toggleItem` taban 3'e düşer ve satın alınmış slot İŞLEMEZ.
            cosmeticVM.fetchIfStale()
        }
        .pageTitle(AppLocale.t("page.showcase"))
    }

    /// [52] — SLOT SATIN ALMA ŞERİDİ (Reader kararı 2026-08-23).
    ///
    /// Gold sink; USD SKU YOK. Fiyat SUNUCUDAN gelir — burada hiçbir sayı
    /// yazılı değil. Tavana ulaşılınca şerit HİÇ ÇİZİLMEZ: satın alınacak
    /// bir şey yokken buton göstermek ölü butondur.
    @ViewBuilder
    private var slotSatinAlmaSeridi: some View {
        if let fiyat = cosmeticVM.catalog?.showcase.nextPriceGold {
            Button {
                hapticFeedback()
                cosmeticVM.buySlot()
            } label: {
                HStack(spacing: normalizeWidth(10)) {
                    Image(systemName: "plus.rectangle.on.rectangle")
                        .font(.system(size: normalize(14), weight: .semibold))
                        .foregroundStyle(Color.brandAmber)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(LocalizedStringKey("showcase.slot.buy.title"))
                            .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.brandAmber.opacity(0.9))
                            .tracking(2)
                        Text(LocalizedStringKey("showcase.slot.buy.body"))
                            .font(.inter(normalize(11), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.75))
                    }

                    Spacer(minLength: 0)

                    if cosmeticVM.isPurchasing {
                        ProgressView().tint(Color.brandAmber)
                    } else {
                        // Fiyat GERÇEK: sunucunun verdiği sayı basılır.
                        Text(verbatim: "\(fiyat)")
                            .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.brandAmber)
                            .monospacedDigit()
                        Image("gold_icon")
                            .resizable()
                            .frame(width: normalize(14), height: normalize(14))
                    }
                }
                .padding(.horizontal, normalizeWidth(14))
                .padding(.vertical, normalizeHeight(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                        .fill(Color.brandAmber.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                                .stroke(Color.brandAmber.opacity(0.25), lineWidth: 1)
                        )
                )
                .padding(.horizontal, normalizeWidth(16))
            }
            .buttonStyle(LFAPressStyle())
            .disabled(cosmeticVM.isPurchasing)
        }
    }

    /// Vitrin-1 — sergi item'ını envanterdeki gerçek kayda bağlar: ShowcaseItem
    /// DTO'sunda itemCode yok; pixel-art/tier/yaldız UserItem'dan çözülür.
    /// Eşleşme yoksa nil → çağıran eski görünüme düşer (kırılmaz).
    private func ownedUserItem(for showcaseItem: ShowcaseItem) -> UserItem? {
        userVM.userItems.first { $0.id == showcaseItem.id || $0.itemId == showcaseItem.itemId }
    }

    // MARK: - Current Showcase Preview

    private var currentShowcasePreview: some View {
        HStack(spacing: normalizeWidth(12)) {
            ForEach(0..<3, id: \.self) { index in
                if index < showcaseVM.showcaseItems.count {
                    let item = showcaseVM.showcaseItems[index]
                    VStack(spacing: normalizeHeight(4)) {
                        // Vitrin-1 — sergi önizlemesi artık pixel-art + tier
                        // çerçevesiyle (itemCode geçilmiyordu → sanat bypass
                        // oluyordu). Envanter kaydı yoksa eski görünüm birebir.
                        if let owned = ownedUserItem(for: item) {
                            TierFrameView(
                                tier: owned.tierInfo.tier,
                                size: .small,
                                motif: TierFrameMotif.forItemCode(owned.itemCode)
                            ) {
                                ItemIcon(
                                    itemCode: owned.itemCode,
                                    imageUrl: item.imageUrl.isEmpty ? nil : item.imageUrl,
                                    tier: owned.tierInfo.tier,
                                    gilded: owned.isGilded
                                )
                            }
                        } else {
                            ItemIcon(itemCode: nil, imageUrl: item.imageUrl, size: normalizeWidth(48))
                                .clipShape(RoundedRectangle(cornerRadius: normalize(8)))
                        }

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
        // SESSİZ ÖLÜ TAP KAPANDI (PK-doktrin-30, 2026-09-08). Üç yuva dolunca
        // seçilmemiş her satır soluyor ve dokunuş SESSİZCE yutuluyordu; `isFull`
        // dosyada yalnız `.disabled` ve `.opacity`te geçiyordu, sınır hiçbir
        // yerde YAZMIYORDU. GEREK-0725: devre dışı her kontrol SEBEBİNİ ve
        // ROTASINI söyler. Sınır KAZANIMLA değil KURALLA geldiği için metin
        // yeterli — sayaç her durumda görünür, dolunca rota cümlesi eklenir.
        let secili = showcaseVM.selectedItemIds.count
        return LazyVStack(spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(String(format: AppLocale.t("showcase.limit.count"), secili, 3))
                    .font(.dmSans(normalize(12), weight: .bold))
                    .foregroundStyle(secili >= 3 ? .brand : .colorTextMutedDark2)
                if secili >= 3 {
                    Text(AppLocale.t("showcase.limit.full"))
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                }
                Spacer()
            }
            .padding(.bottom, normalizeHeight(2))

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
                            // ZERO LAW — bu seçici userItems'ı filtrelemiyor;
                            // tükenmiş relic "x0" basardı.
                            Text(item.quantity > 0 ? "x\(item.quantity)" : ZeroLaw.notYet)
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
                // Sebep SATIRIN KENDİSİNDE de durur: başlıktaki sayaç gözle
                // görülür, ama ekran okuyucu kullanan oyuncu soluk satıra
                // dokunduğunda BUGÜNE KADAR hiçbir şey duymuyordu. Devre dışı
                // kontrol sebebini SÖYLER (GEREK-0725), yalnız göstermez.
                .accessibilityHint(!isSelected && isFull
                                   ? AppLocale.t("showcase.limit.full") : "")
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
