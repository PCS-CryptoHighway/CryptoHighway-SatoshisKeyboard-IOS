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
    var body: some View {
        HStack {
            TierFrameView(tier: tierInfo?.tier ?? .standard, size: .small) {
                KFImage(URL(string: imageName))
                    .placeholder {
                        ProgressView()
                    }
                    .onFailure { _ in }
                    .cacheMemoryOnly()
                    .fade(duration: 0.25)
                    .resizable()
                    .scaledToFit()
            }

            VStack(alignment: .leading) {
                Text("\(title) x\(quantity)")
                    .font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(tierInfo?.tier.nameColor ?? .colorTextDark)

                Text(description)
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark)
            }
            .padding(.leading, normalizeWidth(16))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, normalizeWidth(14))
        .padding(.vertical, normalizeHeight(10))
        .background(
            RoundedRectangle(cornerRadius: normalize(4))
                .foregroundStyle(.colorSurfaceDark2)
        )
        .padding(.horizontal, normalizeWidth(16))
    }
}
