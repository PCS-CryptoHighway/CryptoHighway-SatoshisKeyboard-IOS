//
//  LimitMarketPicker.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI

struct LimitMarketPicker: View {
    let items: [String]
    @Binding var selection: Int
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(items.indices, id: \.self) { i in
                let isSelected = (i == selection)
                Button {
                    if selection != i {
                        hapticFeedback()
                        selection = i
                    }
                } label: {
                    Text(items[i])
                        .font(.inter(normalize(8), weight: .regular))
                        .foregroundStyle(Color.rdlMetin)
                        .padding(.vertical, normalizeHeight(2))
                        .padding(.horizontal, normalizeWidth(24))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(4))
                                .fill(isSelected ? Color.rdlVurgu.opacity(0.15) : Color.clear)
                        )
                }
                .buttonStyle(LFAPressStyle())
                .animation(.spring(response: 0.22, dampingFraction: 0.9), value: selection)
            }
        }
    }
}
