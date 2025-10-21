//
//  CoinAction.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI

struct CoinAction: View {
    let text: String
    let pnl: String
    let current: String
    var body: some View {
        VStack {
            HStack{
                Text(text)
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.trailing, normalizeWidth(8))
                
                Text(pnl)
                    .font(.dmSans(normalize(10), weight: .regular))
                    .foregroundStyle(pnl.hasPrefix("-") ? .colorError : .colorPrimary1)
                    .padding(.vertical, normalizeHeight(2))
                    .padding(.horizontal, normalizeWidth(3))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(4))
                            .foregroundStyle(pnl.hasPrefix("-") ? .colorError.opacity(0.15) : .colorPrimary1.opacity(0.15))
                    )
                
                Spacer()
                
                Text("$\(current)")
                    .font(.dmSans(normalize(16), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                
            }
        }
    }
}
