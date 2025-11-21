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
    var error: Bool = false
    @State private var selectedCountryCode: String = "+90"
    
    private var isThreeDigitsOnly: Bool {
        input.count >= 3 && input.allSatisfy { $0.isNumber }
    }
    
    
    
    var body: some View {
        ZStack{
            RoundedRectangle(cornerRadius: normalize(8))
                .stroke(error ? Color.colorError : (!isFocused ? Color.colorTextMutedDark : Color.colorPrimary1), lineWidth: 1)
                .frame(height: normalizeHeight(60))
            
            HStack{
                if isThreeDigitsOnly {
                    Menu {
                        ForEach(countryCodes) { country in
                            Button(action: { selectedCountryCode = country.code }) {
                                Text("\(country.flag) \(country.code)")
                            }
                        }
                    } label: {
                        HStack(spacing: normalizeWidth(6)) {
                            Text("\(countryCodes.first { $0.code == selectedCountryCode }?.flag ?? "") \(selectedCountryCode)")
                                .font(.dmSans(14, weight: .medium))
                                .foregroundStyle(.colorTextDark)
                            
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.colorTextDark)
                        }
                        .padding(.vertical, normalizeHeight(6))
                        .padding(.horizontal, normalizeWidth(10))
                        .contentShape(Rectangle())
                    }
                } else {
                    Image(iconName)
                        .renderingMode(.template)
                        .resizable()
                        .frame(width: normalizeWidth(24), height: normalizeHeight(24))
                        .foregroundStyle(.colorTextMutedDark)
                }
                
                Rectangle()
                    .fill(Color.colorPrimary1)
                    .frame(width: 1, height: normalizeHeight(60))
                    .opacity(isThreeDigitsOnly ? 1 : 0)
                
                TextField("", text: $input, prompt: isThreeDigitsOnly ? nil : Text(LocalizedStringKey(placeholder)).foregroundStyle(.colorTextMutedDark))
                    .textContentType(isThreeDigitsOnly ? .telephoneNumber : .emailAddress)
                    .font(.dmSans(16, weight: isThreeDigitsOnly ? .bold : .regular))
                    .foregroundStyle(isThreeDigitsOnly ? .colorTextDark : .colorTextMutedDark)
                    .padding(.leading, normalizeWidth(4))
                    .focused($isFocused)
                    .textInputAutocapitalization(.never)
                    .submitLabel(isThreeDigitsOnly ? .done : .go)
                    .id("singleStableTextField")
                
                Spacer()
            }
            .padding(.horizontal,normalizeWidth(12))
            .animation(.easeInOut(duration: 0.2), value: isThreeDigitsOnly)
        }
    }
}

//
//    #Preview {
//        CustomTextInput(
//            input: .constant("444"),
//            placeholder: "Email address",
//            iconName: "email",
//            error: false
//        )
//        .padding()
//        .previewLayout(.sizeThatFits)
//        .background(Color.colorBackgroundDark)
//    }
