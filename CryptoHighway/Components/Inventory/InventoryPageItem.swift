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
    var body: some View {
        HStack {
            KFImage(URL(string: imageName))
                .placeholder {
                    ProgressView()
                        .frame(
                            width: normalizeWidth(30),
                            height: normalizeWidth(30)
                        )
                }
                .onFailure { _ in
                    //
                }
                .cacheMemoryOnly()
                .fade(duration: 0.25)  // Yüklenince yumuşak geçiş
                .resizable()
                .scaledToFit()  // Resmin daireye tam oturması için
                .frame(width: normalizeWidth(30), height: normalizeWidth(30))
                .background(
                    RoundedRectangle(cornerRadius: normalize(4))
                        .foregroundStyle(.colorSurfaceDark)
                )

            Text("\(quantity)")
                .font(.dmSans(normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark)
                .background {
                    Circle()
                        .frame(
                            width: normalizeWidth(30),
                            height: normalizeWidth(30)
                        )
                        .foregroundStyle(.colorTextMutedDark2)
                }
                .padding(.leading, normalizeWidth(16))

            VStack(alignment: .leading) {
                Text(title)
                    .font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextDark)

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
