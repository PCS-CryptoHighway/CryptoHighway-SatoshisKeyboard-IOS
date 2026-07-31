//
//  PnLInfoCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.03.2026.
//

import SwiftUI

struct PnlInfoCard: View {
    var title: String
    var value: String
    var description: String
    var body: some View {
        VStack(alignment: .leading) {
            // Mikro-künye eyebrow (Vitrin-1 stageTag grameri) — kahraman
            // datum ledger kaydı ağırlığı kazanır.
            Text(title.uppercased())
                .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.55))
                .tracking(1.5)

            // Kahraman datum — etiketten net biçimde baskın (14→22pt bold) +
            // mono readout (PnLCelebration altın standardı ile hizalı; rakam
            // yüzeyleri tek okunuş dili). Etiket/açıklama Inter kalır.
            Text(formatToShortNumber(value))
                .font(.system(size: normalize(22), weight: .bold, design: .monospaced))
                .foregroundStyle(.colorTextDark)
                .padding(.top, normalizeHeight(12))

            Text(description)
                .font(.inter(normalize(11), weight: .light))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .padding(.top, normalizeHeight(8))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(12))
        
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.deepNavy.opacity(0.44))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .strokeBorder(Color.brandCyan.opacity(0.12), lineWidth: 1)
                )
                
        )
    }
}
