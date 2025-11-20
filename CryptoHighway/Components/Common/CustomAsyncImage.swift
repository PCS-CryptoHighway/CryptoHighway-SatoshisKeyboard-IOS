//
//  CustomAsyncImage.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 19.11.2025.
//

import SwiftUI

struct CustomAsyncImage: View {
    var imageName: String
    var body: some View {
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
    }
}

