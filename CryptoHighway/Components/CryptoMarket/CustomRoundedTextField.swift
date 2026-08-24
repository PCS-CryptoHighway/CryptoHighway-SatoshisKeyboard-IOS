//
//  CoinCurrentValue.swift
//  CryptoHighway
//

import SwiftUI

struct CustomRoundedTextField: View {
    @Binding var value: String
    // Varsayılan yer tutucu BOŞ (N-14, 2026-08-11). Eskiden "$118.000" idi:
    // gerçek piyasadan gelmeyen, uydurma bir BTC fiyatı. Tüm canlı çağrı
    // yerleri zaten kendi placeholder'ını geçiyor → görsel değişim SIFIR,
    // yalnız uydurma sayının kaynağı kurutuluyor.
    var placeholder: String = ""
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
                            // his:[YOK]
                            Button {
                                isFocused = false
                            } label: {
                                Text("DONE")
                                    .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                                    .foregroundStyle(Color.brandCyan)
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
        .background(
            // Frame-mog: focus-aware stroke. Idle muted hairline, focused
            // cyan accent (1pt). 0.18s easeInOut geçişi.
            RoundedRectangle(cornerRadius: normalize(4))
                .foregroundStyle(.colorSurfaceDark4)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(4))
                        .strokeBorder(
                            isFocused
                                ? Color.brandCyan.opacity(0.55)
                                : .colorTextDark.opacity(0.10),
                            lineWidth: isFocused ? 1 : 0.5
                        )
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
