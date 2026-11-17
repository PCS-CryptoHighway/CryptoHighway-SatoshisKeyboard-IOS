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
    /// X401 ek 6 · K163 (b): hücrenin taşabileceği komşu boşlukları (çağıran yazar). Yetmeyen pay satırı alta büyütür.
    var ustPay: CGFloat = 0
    var altPay: CGFloat = 0

    /// Çizilen çipin boyu (ölçülür; 0 = henüz yok → taşma yok).
    @State private var cipBoyu: CGFloat = 0
    private var tasma: SKDokunmaHucresi.Tasma { SKDokunmaHucresi.tasma(cizilen: cipBoyu, ustPay: ustPay, altPay: altPay) }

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
                        // X401 ek 6 (aynı rol: emir türü seçicisi): seçili olmayan çipin zemini `Color.clear` — SwiftUI
                        // saydam şekli dokunuşa saymaz (X305 kökü), yalnız yazı dokunuluyordu; çip ≈ 13 pt. Çizilen çip
                        // aynı; K163 (a) hücre ≥ 44 pt: dikey taşma `SKDokunmaHucresi`, yerleşim aşağıda geri alınır.
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { cipBoyu = $0 }
                        .padding(.top, tasma.ust)
                        .padding(.bottom, tasma.alt + tasma.buyume)
                        .frame(minWidth: SKDokunmaHucresi.taban)
                        .contentShape(Rectangle())
                }
                .buttonStyle(LFAPressStyle())
                .animation(.spring(response: 0.22, dampingFraction: 0.9), value: selection)
            }
        }
        .padding(.top, -tasma.ust)
        .padding(.bottom, -tasma.alt)
    }
}
