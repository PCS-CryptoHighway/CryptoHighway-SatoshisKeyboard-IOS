//
//  CustomTextInput.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct CustomTextInput: View {
    @Binding var input: String
    @FocusState private var isFocused: Bool
    var placeholder:String
    var iconName: String
    var body: some View {
        ZStack{
            RoundedRectangle(cornerRadius: normalize(8))
                .stroke(!isFocused ? Color.colorTextMutedDark : Color.colorPrimary1, lineWidth: 1)
                .frame(height: normalizeHeight(60))
            
            HStack{
                Image(iconName)
                    .renderingMode(.template)
                    .resizable()
                    .frame(width: normalizeWidth(24), height: normalizeHeight(24))
                    .foregroundStyle(.colorTextMutedDark)
                
                TextField("", text: $input, prompt: Text(placeholder).foregroundStyle(.colorTextMutedDark))
                    .font(.dmSans(16, weight: .regular))
                    .foregroundStyle(.colorTextMutedDark)
                    .padding(.leading, normalizeWidth(4))
                    .focused($isFocused)
                
                Spacer()
            }
            .padding(.horizontal,normalizeWidth(12))
        }
    }
}

