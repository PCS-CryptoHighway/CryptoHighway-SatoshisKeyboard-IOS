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
            Text(title)
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.6))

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
                .foregroundStyle(.colorTextDark.opacity(0.05))
                
        )
    }
}
