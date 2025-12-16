//
//  Avatar.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import Kingfisher
import SwiftUI

struct Avatar: View {
    var imageName: String
    var frame: CGFloat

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
            .clipShape(Circle())
    }
}
