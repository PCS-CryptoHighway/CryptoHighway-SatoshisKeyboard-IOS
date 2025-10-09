//
//  InventoryPageItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct InventoryPageItem: View {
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
                        .frame(width: normalizeWidth(30), height: normalizeWidth(30))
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
                        .frame(width: normalizeWidth(30), height: normalizeWidth(30))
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
                    .foregroundStyle(.colorTextDark)
            }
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

