//
//  InventoryPageItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import Kingfisher
import SwiftUI

struct InventoryPageItem: View {
    var imageName: String
    var quantity: Int
    var title: String
    var description: String
    var tierInfo: TierDisplayInfo?
    var itemCode: String? = nil
    /// Veteran yaldızı (kullanımla kazanılır — brandGold yıldız).
    var gilded: Bool = false
    var body: some View {
        HStack {
            TierFrameView(tier: tierInfo?.tier ?? .standard, size: .small, motif: TierFrameMotif.forItemCode(itemCode)) {
                // ItemIcon: bilinen itemCode (GOLD dahil) → yerel pixel-art SVG;
                // yoksa imageName (imageUrl) fallback; boşsa cube.
                ItemIcon(itemCode: itemCode, imageUrl: imageName.isEmpty ? nil : imageName, tier: tierInfo?.tier, gilded: gilded)
            }

            VStack(alignment: .leading) {
                Text("\(title) x\(quantity)")
                    .font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(tierInfo?.tier.nameColor ?? .colorTextDark)

                Text(description)
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
                    .lineLimit(2)
            }
            .padding(.leading, normalizeWidth(16))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, normalizeWidth(14))
        .padding(.vertical, normalizeHeight(10))
        // RDL kart reçetesi — radius 4→12 + tier-aksanlı hairline (envanterin
        // ana tekrarlanan satırı; her scroll'da köşeli-düz görünüyordu).
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(.colorSurfaceDark2)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(tierInfo?.tier.frameBorderColor ?? Color.white.opacity(0.08), lineWidth: 0.5)
                )
        )
        .padding(.horizontal, normalizeWidth(16))
    }
}
