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
    /// Önek birim (sanal `$` önde durur, KARAR 52 c: "$ her iki dilde önde").
    var prefix: String? = nil
    /// X413 (son tarama · 38. denetim) — sistemin klavye araç çubuğundaki «Tamam». SK yığınında `false`: orada
    /// «Tamam»ı `SKAltKapsul` → `SKKlavyeCubugu` çizer (rol kuralı, `SKSayiKlavyesi.swift` başlığı: her sayı alanı
    /// TEK çözüm); ikisi birden iki «Tamam»ı üst üste koyuyordu. Sayfalar (TP/SL) ve Classic `true` kalır.
    var sistemTamami: Bool = true

    /// Önek/sonek birim etiketi — iki uç tek görünümden (aynı punto, aynı ton).
    private func birimEtiketi(_ metin: String) -> some View {
        Text(metin)
            .font(.inter(normalize(12), weight: .medium))
            .foregroundStyle(Color.rdlSolukIkincil)
            .allowsHitTesting(false)
    }

    var body: some View {
        ZStack(alignment: alignment) {
            // Custom placeholder
            if value.isEmpty {
                Text(placeholder)
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlMetin)
                    .frame(maxWidth: .infinity, alignment: alignment)
            }

            HStack(spacing: normalizeWidth(4)) {
                if let prefix { birimEtiketi(prefix).padding(.leading, normalizeWidth(2)) }
                TextField("", text: $value)
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(textAlignment)
                    // .decimalPad — fiyat ve amount girişleri için doğru tip;
                    // numberPad'de nokta tuşu yoktu, "118.500" girilemiyordu.
                    .keyboardType(.decimalPad)
                    .focused($isFocused)
                    .toolbar {
                        // Done button — numberPad/decimalPad'de iOS'ta
                        // Return tuşu yok; toolbar olmadan kullanıcı klavyeyi
                        // dışına dokunmadan kapatamıyordu.
                        // 2026-09-29 (SK teminat klavyesi, rol kuralı): yalnız
                        // ODAKTAKİ alan öğe verir — ekranda iki alan varken
                        // (LeverageLimitMarket, TpSl) iki DONE üst üste binmesin;
                        // etiket yerelleştirildi (`sk.klavye.tamam`, EN Done · TR Tamam).
                        if isFocused && sistemTamami {
                            ToolbarItemGroup(placement: .keyboard) {
                                Spacer()
                                // his:[YOK]
                                Button {
                                    isFocused = false
                                } label: {
                                    Text(verbatim: AppLocale.t("sk.klavye.tamam", value: "Done"))
                                        .appBuyukHarf()
                                        .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                                        .foregroundStyle(Color.brandCyan)
                                        .tracking(2)
                                }
                            }
                        }
                    }
                    // Odak dışı dokunuş klavyeyi kapatır (SK teminat klavyesiyle aynı kapı).
                    .skKlavyeDisDokunusKapisi()

                if let suffix { birimEtiketi(suffix).padding(.trailing, normalizeWidth(2)) }
            }
        }
        .padding(.vertical, normalizeHeight(2))
        .padding(.horizontal, normalizeWidth(8))
        .frame(width: normalizeWidth(width), height: normalizeHeight(height))
        .background(
            // Frame-mog: focus-aware stroke. Idle muted hairline, focused
            // cyan accent (1pt). 0.18s easeInOut geçişi.
            RoundedRectangle(cornerRadius: normalize(4))
                .foregroundStyle(Color.rdlGirdi)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(4))
                        .strokeBorder(
                            isFocused
                                ? Color.brandCyan.opacity(0.55)
                                : Color.rdlMetin.opacity(0.10),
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
