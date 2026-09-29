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
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
            
            Spacer()
            
            TextField("", text: $text)
                .frame(width: normalizeWidth(145), height: normalizeHeight(40))
                .font(.inter(normalize(10), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .padding(.horizontal, normalizeWidth(8))
                .background(
                    Color.rdlGirdi
                )
                .clipShape(RoundedRectangle(cornerRadius: normalize(8)))
                .keyboardType(.numberPad)
        }
        .padding(.horizontal, normalizeWidth(16))
    }
}
