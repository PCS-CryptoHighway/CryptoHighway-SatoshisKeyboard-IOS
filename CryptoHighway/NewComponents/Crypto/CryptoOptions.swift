//
//  CryptoOptions.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI

struct CryptoOptions: View {
    private let options: [String] = ["Positions", "Open Orders", "History"]
    @Binding var selectedOption: String
    var body: some View {
        HStack(spacing: normalizeWidth(4)){
            ForEach(options, id: \.self) { opt in
                let isSelected = selectedOption == opt
                Button {
                    hapticFeedback()
                    selectedOption = opt
                } label: {
                    Text(opt)
                        .font(.inter(normalize(13), weight: .semibold))
                        .foregroundStyle(isSelected ? .brand : .colorTextDark.opacity(0.4))
                        .padding(.horizontal, normalizeWidth(10))
                        .padding(.vertical, normalizeHeight(8))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .fill(isSelected ? .brand.opacity(0.1) : .clear)
                        )
                }

            }
            
            Spacer()
        }
    }
}
