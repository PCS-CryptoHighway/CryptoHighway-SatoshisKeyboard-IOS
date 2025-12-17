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

                }
                .resizable()
                .scaledToFit()
                .frame(width: normalizeWidth(27), height: normalizeWidth(30))
                .background(
                    RoundedRectangle(cornerRadius: normalize(4))
                        .foregroundStyle(.colorSurfaceDark)
                )

            VStack(alignment: .leading) {
                Text(title)
                    .font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextDark)
                Text(description)
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
            }
            Spacer()
        }
        .padding(.horizontal, normalizeWidth(26))

    }
}
