//
//  EmptySearch.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.11.2025.
//

import SwiftUI

struct EmptySearch: View {
    var text:String = "No favorites yet!"
    var body: some View {
        VStack(spacing: normalizeHeight(8)) {
            Image("noData")
                .resizable()
                .frame(
                    width: normalizeWidth(26),
                    height: normalizeHeight(31)
                )
            Text(text)
                .font(
                    .dmSans(normalize(12), weight: .light)
                )
                .foregroundStyle(.colorTextMutedDark2)
        }
    }
}

#Preview {
    EmptySearch()
}
