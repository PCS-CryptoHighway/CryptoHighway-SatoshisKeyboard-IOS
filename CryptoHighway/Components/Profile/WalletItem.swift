//
//  WalletItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 1.10.2025.
//

import SwiftUI

struct WalletItem: View {
    var coinName: String
    var balance: String
    var body: some View {
        HStack(spacing: normalizeWidth(8)){
            Text(coinName)
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextDark)
                .frame(width: normalizeWidth(40), alignment: .leading)
              
            Text(balance)
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextDark)
            
            Spacer()
        }
        .padding(.horizontal, normalizeWidth(26))
    }
}
