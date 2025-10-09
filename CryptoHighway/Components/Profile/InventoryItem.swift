//
//  InventoryItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 1.10.2025.
//

import SwiftUI

struct InventoryItem: View {
    var imageName: String
    var title: String
    var description: String
    var body: some View {
        HStack{
            AsyncImage(url: URL(string: imageName)) { phase in
                switch phase {
                case .empty:
                    // placeholder (yüklenirken)
                    ProgressView()
                        .frame(width: normalizeWidth(30), height: normalizeWidth(30))
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: normalizeWidth(27), height: normalizeWidth(30))
                        .padding(normalize(2))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(4))
                                .foregroundStyle(.colorSurfaceDark)
                        )
                case .failure:
                    // hata durumunda placeholder görsel
                    Image("bodies-circle")
                        .resizable()
                        .scaledToFit()
                        .frame(width: normalizeWidth(27), height: normalizeWidth(30))
                        .padding(normalize(2))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(4))
                                .foregroundStyle(.colorSurfaceDark)
                        )
                @unknown default:
                    EmptyView()
                }
            }
            VStack(alignment: .leading){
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
