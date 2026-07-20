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
            // Legibility — açık gradyan üstünde KOYU metin + hiyerarşi
            // (başlık bold, fiyat satırı hafif). Gökkuşağı gradyanda açık
            // metin okunmuyordu.
            VStack(alignment: .leading, spacing: 2) {
                Text("Skip the grind.")
                    .font(.inter(normalize(15), weight: .bold))
                    .foregroundStyle(Color(hex: "020E14"))
                Text("Premium tiers start at $0.99")
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color(hex: "020E14").opacity(0.7))
            }

            Spacer()

            Button {
                hapticFeedback()
                onUpgrade()
            } label: {
                Text("Upgrade")
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.colorBackgroundDark)
                    .padding(.vertical, normalizeHeight(8))
                    .padding(.horizontal, normalizeWidth(14))
                    .background(Color(hex: "020E14"))
                    .clipShape(RoundedRectangle(cornerRadius: normalize(24)))
            }
            .buttonStyle(PrimaryCTAStyle())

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
