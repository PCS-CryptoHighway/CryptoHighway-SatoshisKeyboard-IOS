//
//  OpenMerchantTextField.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.10.2025.
//

import SwiftUI

struct OpenMerchantTextField: View {
    var title: String
    @Binding var text: String
    var body: some View {
        HStack{
            Text(LocalizedStringKey(title))
                .font(.dmSans(normalize(20), weight: .bold))
                .foregroundStyle(.colorTextDark)
            
            Spacer()
            
            TextField("", text: $text)
                .frame(width: normalizeWidth(145), height: normalizeHeight(40))
                .font(.dmSans(normalize(10), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .padding(.horizontal, normalizeWidth(10))
                .background(
                    Color.colorSurfaceDark3
                )
                .clipShape(RoundedRectangle(cornerRadius: normalize(8)))
                .keyboardType(.numberPad)
        }
        .padding(.horizontal, normalizeWidth(16))
    }
}
