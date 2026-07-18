//
//  UpgradeBadge.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 9.03.2026.
//

import SwiftUI

struct UpgradeBadge: View {
    /// Paywall'ı açar (varsayılan no-op → #Preview güvenli).
    var onUpgrade: () -> Void = {}
    /// Badge'i kapatır.
    var onClose: () -> Void = {}

    var body: some View {
        HStack{
            Image("gift-box")
                .resizable()
                .frame(width: normalizeWidth(80), height: normalizeWidth(80))
            
            // 2026-07-18 — ESKİ metin "You've earned a 7-day free trial" idi;
            // StoreKit'te intro offer/trial YOK → kırık vaat (conversion katili
            // + Apple 3.1.2 yanıltıcı pazarlama riski). Dürüst değer copy'sine
            // çevrildi. ASC'de gerçek intro offer tanımlanırsa trial dili
            // StoreKit isEligibleForIntroOffer kontrolüyle geri gelebilir.
            Text("Skip the grind.\nPremium tiers\nstart at $0.99")
                .font(.inter(normalize(15), weight: .semibold))
                .foregroundStyle(.colorTextDark)
            
            Spacer()
            
            Button {
                hapticFeedback()
                onUpgrade()
            } label: {
                Text("Upgrade")
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(.colorBackgroundDark)
                    .padding(.vertical, normalizeHeight(8))
                    .padding(.horizontal, normalizeWidth(12))
                    .background(Color.colorTextDark)
                    .clipShape(RoundedRectangle(cornerRadius: normalize(24)))
            }

        }
        .overlay(alignment: .topTrailing, content: {
            Button {
                hapticFeedback()
                onClose()
            } label: {
                Image("X")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(12), height: normalizeWidth(12))
                    .foregroundStyle(.colorTextDark)
                    .padding(normalize(4))
                    .background(Color(hex: "35464E"))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.colorTabBar, lineWidth: 2))
            }
            .offset(x: normalize(16), y: -normalize(12))

        })
        .padding(.vertical, normalizeHeight(8))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(24))
                .foregroundStyle(LinearGradient(colors: [Color(hex: "7EFFD8"), Color(hex: "00ED97"), Color(hex: "0057FF")], startPoint: .leading, endPoint: .trailing))
        )
    }
}

#Preview {
    UpgradeBadge()
}
