//
//  InventoryItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 1.10.2025.
//

import Kingfisher
import SwiftUI

struct InventoryItem: View {
    var imageName: String
    var itemCode: String? = nil
    var title: String
    var description: String
    var body: some View {
        HStack {
            ItemIcon(
                itemCode: itemCode,
                imageUrl: imageName,
                size: normalizeWidth(30)
            )
            .background(
                RoundedRectangle(cornerRadius: normalize(4))
                    .foregroundStyle(.colorSurfaceDark)
            )

            VStack(alignment: .leading) {
                Text(title)
                    .font(.inter(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextDark)
                Text(description)
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
            }
            Spacer()
        }
        .padding(.horizontal, normalizeWidth(24))

    }
}
