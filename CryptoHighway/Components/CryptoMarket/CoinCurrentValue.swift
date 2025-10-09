//
//  CoinCurrentValue.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI

struct CoinCurrentValue: View {
    var currentValue: String = "$118.000"
    var body: some View {
        Text(currentValue)
            .font(.dmSans(normalize(12), weight: .regular))
            .foregroundStyle(.colorTextDark)
            .padding(.vertical, normalizeHeight(2))
            .background(
                RoundedRectangle(cornerRadius: normalize(4))
                    .foregroundStyle(.colorSurfaceDark4)
                    .frame(width: normalizeWidth(140))
            )
    }
}

#Preview {
    CoinCurrentValue()
}
