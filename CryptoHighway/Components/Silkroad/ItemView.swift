//
//  ItemView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI
import Kingfisher

struct ItemView: View {
    let item: StoreItem
    var ownerItem: Bool = false
    // MONEY IN — Caravan: kuşanılan doktrin satırlara ince bir omurga + kenar
    // basar ("House provisions"). Kuşanılmamışsa nötr (mevcut görünüm BİREBİR).
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var wornAccent: Color? { IdentitySet(rawValue: wornRaw)?.accent }
    var body: some View {
        ZStack(alignment: .leading) {
            
            HStack(spacing: normalizeWidth(12)) {
                // ItemIcon: bilinen itemCode -> yerel pixel-art SVG; yoksa
                // imageUrl (KFImage) + item-default fallback. Ham KFImage
                // placeholder URL'leri (placehold.co) vitrine taşıyordu.
                ItemIcon(
                    itemCode: item.itemCode,
                    imageUrl: item.imageUrl,
                    size: normalizeWidth(32)
                )
                .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    Text("\(item.name) x\(item.quantity)")
                        .font(.inter(normalize(15), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                        .lineLimit(1)
                    
                    Text(item.description)
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .lineLimit(1)
                }
                
                Spacer()
                
                HStack(spacing: normalizeHeight(2)) {
                    // SAYI POLİTİKASI §7b.2 FACT-4 — vitrindeki FİYAT ETİKETİ
                    // daima tam. "12.3K" bir satın alma kararını yanlış
                    // besliyordu (12.300 mü 12.349 mu?). Sığmazsa ölçeklenir.
                    // PARA İŞARETİ (P1XSymbol.swift) — vitrin etiketi "1,240 USD"
                    // diyordu; backend kodu USD, oyuncunun birimi P1X.
                    Text("\(TrueScale.exactAmount(item.price)) " + "\(P1XSymbol.displayCode(item.currency))")
                        .font(.system(size: normalize(13), weight: .semibold, design: .monospaced))
                        .tracking(0.3)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .foregroundStyle(.colorTextDark)
                }
            }
            .padding(.vertical, normalizeHeight(14))
            .padding(.horizontal, normalizeWidth(16))
            // Token fix — hardcoded hex zemin bölge standardına çekildi
            // (altta DoctrineAtmosphere nefes alır).
            .background(Color.colorBlack.opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: normalize(14)))
            // Doktrin kenarı — yalnız kuşanılıyken (unworn → sıfır, birebir eski).
            .overlay(
                RoundedRectangle(cornerRadius: normalize(14))
                    .strokeBorder((wornAccent ?? .clear).opacity(wornAccent != nil ? 0.18 : 0),
                                  lineWidth: wornAccent != nil ? 1 : 0)
            )
            // Doktrin omurgası — sol kenarda ince accent şerit ("House malı").
            .overlay(alignment: .leading) {
                if let accent = wornAccent {
                    Capsule()
                        .fill(accent.opacity(0.7))
                        .frame(width: normalize(2.5))
                        .padding(.vertical, normalizeHeight(9))
                        .padding(.leading, normalize(1))
                }
            }
            .overlay(alignment: .topLeading){
                if ownerItem{
                    ZStack {
                        Image("ownerRectangle")
                            .padding(.bottom, normalizeHeight(10))
                        Text("owner")
                            .font(.dmSans(normalize(8), weight: .semibold))
                            .foregroundStyle(.colorTextDark)
                            .rotationEffect(.degrees(-45))
                            .padding(.bottom, normalizeHeight(26))
                    }
                }
            }
        }
    }
}

#if DEBUG
import SwiftUI

extension StoreItem {
    static var preview: StoreItem {
        .init(
            id: "item-001",
            userItemId: "user-item-001",
            sellerId: "seller-001",
            currency: "USD",
            price: "1200",
            quantity: 1,
            createdAt: "2025-10-07T00:00:00Z",
            soldAt: nil,
            status: "active",
            itemId: "base-item-001",
            itemCode: nil,
            name: "Golden Dagger",
            description: AppLocale.t("item.desc.fallbackWeapon"),
            imageUrl: "https://images.unsplash.com/photo-1522312346375-d1a52e2b99b3",
            note: ""
        )
    }
}

#Preview("Item Preview – Dark Mode") {
   @Previewable @State var ownerItem: Bool = false
    ZStack {
        Color.colorBackgroundDark.ignoresSafeArea()
        ItemView(item: .preview, ownerItem: ownerItem)
            .padding()
            // B · SEÇİM — sahiplik filtresi.
            .onTapGesture {
                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                ownerItem.toggle()
            }
    }
}

#endif
