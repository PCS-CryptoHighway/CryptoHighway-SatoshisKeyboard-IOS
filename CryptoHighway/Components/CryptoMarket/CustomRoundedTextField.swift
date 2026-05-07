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
                    // .decimalPad — fiyat ve amount girişleri için doğru tip;
                    // numberPad'de nokta tuşu yoktu, "118.500" girilemiyordu.
                    .keyboardType(.decimalPad)
                    .focused($isFocused)
                    .toolbar {
                        // Done button — numberPad/decimalPad'de iOS'ta
                        // Return tuşu yok; toolbar olmadan kullanıcı klavyeyi
                        // dışına dokunmadan kapatamıyordu.
                        ToolbarItemGroup(placement: .keyboard) {
                            Spacer()
                            Button {
                                isFocused = false
                            } label: {
                                Text("DONE")
                                    .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                                    .foregroundStyle(Color(hex: "2DD4A8"))
                                    .tracking(2)
                            }
                        }
                    }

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
        // 2026-05-07 — Liquid Glass: solid colorSurfaceDark4 → ultraThinMaterial
        // (continuous corner). Focus-aware stroke aşağıdaki overlay'da, glass
        // dilinin üstünde animatif geçiş yapar.
        .liquidGlassCard(
            cornerRadius: normalize(4),
            rimOpacity: 0,  // focus stroke aşağıda
            showHighlight: false  // textfield için top highlight gereksiz
        )
        .overlay(
            RoundedRectangle(cornerRadius: normalize(4), style: .continuous)
                .strokeBorder(
                    isFocused
                        ? Color(hex: "2DD4A8").opacity(0.55)
                        : .colorTextDark.opacity(0.10),
                    lineWidth: isFocused ? 1 : 0.5
                )
                .animation(.easeInOut(duration: 0.18), value: isFocused)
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
