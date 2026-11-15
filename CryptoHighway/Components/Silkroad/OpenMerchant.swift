//
//  OpenMerchant.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.10.2025.
//

import Kingfisher
import SwiftUI

struct OpenMerchant: View {
    var item: UserItem
    @Binding var price: String
    @Binding var quantity: String
    @Binding var total: String
    @Binding var note: String
    // Satır-içi kâtip reddi — sheet toast'ları örten yüzeylerde (fullScreenCover)
    // hata sheet'in KENDİ satırında söylenir; nil'de sıfır iz.
    var errorText: String? = nil
    var cancelAction: () -> Void = {}
    var listForSaleAction: () -> Void = {}

    @State private var isFailed: Bool = false

    var body: some View {
        ZStack {
            Color.rdlGirdi.ignoresSafeArea()

            // İçerik
            VStack(spacing: 0) {
                header

                itemSummary
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(32))

                // MARK: Text Fields
                // ADIM-6 [55] — alan başlıkları BİRİM söyler: oyuncu ilanın hangi
                // parayla fiyatlandığını alandan okur (oyuncu pazarı GOLD).
                OpenMerchantTextField(title: AppLocale.t("merchant.field.priceGold"), text: $price)
                    .padding(.top, normalizeHeight(24))

                OpenMerchantTextField(title: AppLocale.t("merchant.field.quantity"), text: $quantity)
                    .padding(.top, normalizeHeight(20))

                OpenMerchantTextField(title: AppLocale.t("merchant.field.totalGold"), text: $total)
                    .padding(.top, normalizeHeight(20))

                TextField(
                    "",
                    text: $note,
                    prompt: Text(AppLocale.t("silkroad.merchant.note"))
                        .foregroundStyle(Color.rdlMetin)
                )
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(Color.rdlMetin)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(12))
                .background(Color.rdlGirdi)
                .clipShape(RoundedRectangle(cornerRadius: normalize(4)))
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(24))

                if let errorText {
                    // Sessiz no-op yasak — AuthGuardLine grameri (satır-içi arıza).
                    AuthGuardLine(.fault, errorText)
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(8))
                }

                actionBar
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(8))
                    .padding(.bottom, normalizeHeight(16))

            }
        }
        // Sheet davranışı
        .presentationDetents([.height(normalizeHeight(480))])
        .presentationDragIndicator(.visible)
        .endEditingOnDrag()
        .scrollDismissesKeyboard(.interactively)
        // Fiyat · adet · toplam sayı klavyesi: "Tamam" + dışarı dokunuş (`SKSayiKlavyesi`).
        .skSayiKlavyesiKapanisi(cubuk: true)
        .onChange(of: price) { _, _ in recalcFromPriceAndAmount() }
        .onChange(of: quantity) { _, _ in recalcFromPriceAndAmount() }
        .onChange(of: total) { _, _ in recalcFromTotalAndAmount() }
    }

    // MARK: - Parçalar

    private var header: some View {
        VStack(spacing: normalizeHeight(4)) {
            // Kâtip masası eyebrow'u — kanonik isim ("Open Merchant") korunur,
            // defter sesi eklenir (CaravanLedgerLine anlatısıyla aynı dünya).
            Text(AppLocale.t("merchant.ledger.listing"))
                .rdlYazi(.satir)
                .foregroundStyle(Color.rdlSolukIkincil)
            Text(AppLocale.t("silkroad.merchant.open"))
                .font(.inter(normalize(16), weight: .semibold))
                .foregroundStyle(Color.rdlMetin)
        }
        .padding(.top, normalizeHeight(32))
        .padding(.bottom, normalizeHeight(8))
        .overlay(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 100)
                .frame(
                    width: normalizeWidth(170),
                    height: normalizeHeight(1)
                )
                .foregroundStyle(headerAccent)
        }
    }

    /// Kuşanılan doktrin hairline'ı — kuşanma yoksa mevcut colorPrimary1 (parite).
    private var headerAccent: Color {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent ?? Color.rdlKazancCH
    }

    private var itemSummary: some View {
        HStack {
            if isFailed {
                Image("bodies-circle")
                    .resizable()
                    .scaledToFit()
                    .frame(
                        width: normalizeWidth(42),
                        height: normalizeWidth(46)
                    )
                    .padding(normalize(2))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(4))
                            .foregroundStyle(Color.rdlGirdi)
                    )
                    .padding(.leading, normalizeWidth(16))
            } else {
                // ItemIcon: yerel pixel-art öncelikli (placeholder URL'ler
                // envanter satırına sızmasın).
                ItemIcon(
                    itemCode: item.itemCode,
                    imageUrl: item.imageUrl,
                    size: normalizeWidth(30)
                )
                    .padding(normalize(2))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(4))
                            .foregroundStyle(Color.rdlGirdi)
                    )
                    .padding(.leading, normalizeWidth(16))
            }

            VStack(alignment: .leading) {
                Text(item.name)
                    .font(.inter(normalize(14), weight: .medium))
                    .foregroundStyle(Color.rdlMetin)

                // X311 · G16 aynı rol: eşya özetinin açıklaması kesilmez (tek okunduğu yer).
                Text(item.description)
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
        }
        .padding(.vertical, normalizeHeight(12))
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: normalize(6))
                .foregroundStyle(Color.rdlGirdi)
        )
    }

    private var actionBar: some View {
        HStack {
            Button {
                hapticFeedback()
                cancelAction()
            } label: {
                Text(AppLocale.t("common.cancel"))
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(12))
                    .background(Color.rdlGirdi)
                    .clipShape(RoundedRectangle(cornerRadius: normalize(16)))
            }
            .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

            Spacer().frame(width: normalizeWidth(12))

            Button {
                hapticFeedback()
                listForSaleAction()
            } label: {
                Text(AppLocale.t("silkroad.merchant.list"))
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(12))
                    .background(Color.rdlKazancCH)
                    .clipShape(RoundedRectangle(cornerRadius: normalize(16)))
            }
            .buttonStyle(LFAPressStyle())   // 12.1 · BİRİNCİL — `colorPrimary1` dolu zemin, sheet'in ANA eylemi (satışa çıkar)
            .disabled(
                price.isEmpty || quantity.isEmpty || quantity.hasPrefix("0")
            )
            .opacity(
                price.isEmpty || quantity.isEmpty || quantity.hasPrefix("0")
                    ? 0.5 : 1.0
            )

            // ADIM-6 [56] — kapalı butonun NEDENİ tek satırda (sessiz
            // disabled yasağı; AuthGuardLine grameriyle aynı satır-içi dil).
            if price.isEmpty || quantity.isEmpty || quantity.hasPrefix("0") {
                Text(AppLocale.t("merchant.list.needPriceQty"))
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.top, normalizeHeight(6))
            }
        }
    }

    // MARK: - Hesap fonksiyonları

    private func recalcFromPriceAndAmount() {
        // Denetim fix (MEDIUM) — isUpdating senkron set/reset onChange'leri
        // KİLİTLEMİYORDU (onChange bir sonraki update pass'te koşar; bayrak o
        // anda çoktan false). Gerçek koruma: değer-eşitliği — hedef alan yalnız
        // DEĞİŞECEKSE yazılır; sabit noktada onChange hiç tetiklenmez, ping-pong
        // deterministik olarak söner (zamanlama varsayımı yok).
        let p = Double(price) ?? 0
        let a = Double(quantity) ?? 0
        if p > 0 && a > 0 {
            let newTotal = String(format: "%.0f", p * a)
            if total != newTotal { total = newTotal }
        }
    }

    private func recalcFromTotalAndAmount() {
        // Değer-eşitliği koruması (yukarıdaki fix ile aynı desen).
        let t = Double(total) ?? 0
        let a = Double(quantity) ?? 0
        if t > 0 && a > 0 {
            let newPrice = String(format: "%.0f", t / a)
            if price != newPrice { price = newPrice }
        }
    }
}

#if DEBUG
    import SwiftUI

    extension UserItem {
        static var preview: UserItem {
            .init(
                id: "preview-1",
                userId: "aaaaa",
                itemId: "previewItem-1",
                itemCode: "previewCode",
                quantity: 1,
                availableQuantity: 5,
                level: 1,
                consumable: false,
                name: "Ancient Relic",
                description: AppLocale.t("item.desc.fallbackArtifact"),
                imageUrl:
                    "https://images.unsplash.com/photo-1549880338-65ddcdfd017b",
                createdAt: "aaaa",
                masteryCount: 0,
                gildedAt: nil
            )
        }
    }

    #Preview("OpenMerchant – SafeAreaInset Bar") {
        @Previewable @State var price = "1000"
        @Previewable @State var quantity = "1000"
        @Previewable @State var total = "0"
        @Previewable @State var note: String = ""
        @Previewable @State var show = true
        ZStack {
            Color.rdlGirdi
                .ignoresSafeArea()
        }
        .sheet(isPresented: $show) {
            OpenMerchant(
                item: .preview,
                price: $price,
                quantity: $quantity,
                total: $total,
                note: $note
            )
            .preferredColorScheme(.dark)
        }

    }
#endif
