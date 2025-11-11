//
//  CoinCurrentValue.swift
//  CryptoHighway
//

import SwiftUI

struct CustomRoundedTextField: View {
    @Binding var value: String
    var placeholder: String = "$118.000"
    @FocusState.Binding var isFocused: Bool
    var alignment: Alignment = .center
    var textAlignment: TextAlignment = .center
    var width: CGFloat = 140
    var height: CGFloat = 28
    var suffix: String? = nil

    var body: some View {
        ZStack(alignment: alignment) {
            // Custom placeholder
            if value.isEmpty {
                Text(placeholder)
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .frame(maxWidth: .infinity, alignment: alignment)
            }

            HStack(spacing: normalizeWidth(4)) {
                TextField("", text: $value)
                    .font(.dmSans(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                    .multilineTextAlignment(textAlignment)
                    .keyboardType(.decimalPad)
                    .focused($isFocused)

                if let suffix {
                    Text(suffix)
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                        .padding(.trailing, normalizeWidth(2))
                        .allowsHitTesting(false)
                }
            }
        }
        .padding(.vertical, normalizeHeight(2))
        .padding(.horizontal, normalizeWidth(8))
        .frame(width: normalizeWidth(width), height: normalizeHeight(height))
        .background(
            RoundedRectangle(cornerRadius: normalize(4))
                .foregroundStyle(.colorSurfaceDark4)
        )
    }
}

#Preview {
    @Previewable @State var text = ""
    @Previewable @FocusState var isFocused: Bool
    CustomRoundedTextField(value: $text, isFocused: $isFocused)
        .padding()
        .background(.black)
}
