//
//  StrokeText.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.09.2025.
//

import SwiftUI

struct StrokeText: View {
    var text: String
    var body: some View {
        Text(text)
            .font(.dmSans(normalize(14), weight: .regular))
            .foregroundStyle(.colorTextDark)
            .padding(.vertical, normalizeHeight(8))
            .padding(.horizontal, normalizeWidth(48))
            .overlay(
                RoundedRectangle(cornerRadius: normalize(16))
                    .stroke(Color.white, lineWidth: 1)
            )
    }
}
