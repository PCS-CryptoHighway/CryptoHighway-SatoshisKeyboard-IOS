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
        KFImage(url)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
    }
}
