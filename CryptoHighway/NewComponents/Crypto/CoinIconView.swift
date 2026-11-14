//
//  CoinIconView.swift
//  CryptoHighway
//

import SwiftUI
import Kingfisher

struct CoinIconView: View {
    let symbol: String
    var size: CGFloat = 20

    private var url: URL? { CoinIconService.url(for: symbol) }

    var body: some View {
        // Perf: ikonlar 20-32pt'te scroll listelerinde yaşıyor — tam çözünürlük
        // decode edip her frame'de küçültmek yerine cache'e hedef boyutta indir.
        KFImage(url)
            .setProcessor(
                DownsamplingImageProcessor(
                    size: CGSize(width: size, height: size)
                )
            )
            .scaleFactor(UIScreen.main.scale)
            // X256 — görsel ana thread dışında çözülür (Pro ilk açılış izinde `UIImage.init(data:)` ana thread'deydi).
            .backgroundDecode()
            .cacheOriginalImage()
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
    }
}
