//
//  CustomAsyncImage.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 19.11.2025.
//

import SwiftUI
import Kingfisher
struct CustomAsyncImage: View {
    var imageName: String
    var frame: CGFloat = 30
    var body: some View {
        KFImage(URL(string: imageName))
            .placeholder {
                ProgressView()
                    .frame(
                        width: normalizeWidth(frame),
                        height: normalizeWidth(frame)
                    )
            }
            .onFailure { _ in
                // Hata durumunda
            }
            .cacheMemoryOnly()
            .fade(duration: 0.25)  // Yüklenince yumuşak geçiş
            .resizable()
            .scaledToFill()  // Resmin daireye tam oturması için
            .frame(width: normalizeWidth(frame), height: normalizeWidth(frame))
            .background{
                RoundedRectangle(cornerRadius: normalize(4))
                    .foregroundStyle(.colorSurfaceDark)
            }
    }
}


