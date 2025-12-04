//
//  EmptyPositionsView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.12.2025.
//

import SwiftUI

struct EmptyPositionsView: View {
    var body: some View {
        Image("noData")
            .resizable()
            .frame(
                width: normalizeWidth(
                    26
                ),
                height: normalizeHeight(
                    31
                )
            )
            .padding(
                .top,
                normalizeHeight(10)
            )
        Text("There is no open position yet.")
            .font(
                .dmSans(
                    normalize(12),
                    weight: .light
                )
            )
            .foregroundStyle(
                .colorTextMutedDark2
            )
    }
}

#Preview {
    EmptyPositionsView()
}
