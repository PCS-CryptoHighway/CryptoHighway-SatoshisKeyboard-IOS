//
//  CustomAsyncImage.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 19.11.2025.
//

import Kingfisher
import SwiftUI

struct CustomAsyncImage: View {
    var imageName: String
    var frame: CGFloat = 30
    @State private var isFailed: Bool = false
    var body: some View {
        if isFailed {
            Image("human_1")
                .resizable()
                .scaledToFill() 
                .frame(
                    width: normalizeWidth(frame),
                    height: normalizeHeight(frame)
                )
                .background {
                    RoundedRectangle(cornerRadius: normalize(4))
                        .foregroundStyle(.colorSurfaceDark)
                }
        } else {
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
                    isFailed = true
                }
                .cacheMemoryOnly()
                .fade(duration: 0.25)  // Yüklenince yumuşak geçiş
                .resizable()
                .scaledToFill()  // Resmin daireye tam oturması için
                .frame(
                    width: normalizeWidth(frame),
                    height: normalizeWidth(frame)
                )
                .background {
                    RoundedRectangle(cornerRadius: normalize(4))
                        .foregroundStyle(.colorSurfaceDark)
                }
        }

    }
}
