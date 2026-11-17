//
//  CloseBearBullButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI

struct CloseBearBullButton: View {
    var action: () -> Void = { }
    var text: String
    /// X414 · K163 (b): hücrenin taşabileceği komşu boşlukları (çağıran yazar). Yetmeyen pay satırı alta büyütür.
    var ustPay: CGFloat = 0
    var altPay: CGFloat = 0

    /// Çizilen yazının boyu (ölçülür; 0 = henüz yok → taşma yok).
    @State private var yaziBoyu: CGFloat = 0
    private var tasma: SKDokunmaHucresi.Tasma { SKDokunmaHucresi.tasma(cizilen: yaziBoyu, ustPay: ustPay, altPay: altPay) }

    var body: some View {
        Button {
            hapticFeedback()   // üç duyu: göz + parmak (Market dirilişi, 2026-09-14)
            //
            action()
        } label: {
            // X414 (TF 2017 son tarama 2 ✗A): dokunma alanı yalnız yazının kutusuydu (10 pt, iki satır ≈ 24 pt); alt
            // yarısına dokunuş altındaki beyan şeridinin iz koduna gidiyordu. K163 (a) hücre ≥ 44 × 44: yazı AYNI,
            // dikey taşma `SKDokunmaHucresi`, yerleşim aşağıda geri alınır; yatayda en az 44 (kardeşler bitişik).
            Text(LocalizedStringKey(text))
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { yaziBoyu = $0 }
                .padding(.horizontal, normalizeWidth(4))
                // Yetmeyen pay (`buyume`) satırı İKİ yana eşit büyütür: yazı satırın ortasında, sekme adlarıyla aynı
                // çizgide kalır (cihazda ölçüldü: yalnız alta büyüyen pay yazıyı ≈ 5 pt yukarı itiyordu; hiza
                // kılavuzu iç içe yığından geçmedi).
                .padding(.top, tasma.ust + tasma.buyume / 2)
                .padding(.bottom, tasma.alt + tasma.buyume / 2)
                .frame(minWidth: SKDokunmaHucresi.taban)
                .contentShape(Rectangle())
        }
        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
        .padding(.top, -tasma.ust)
        .padding(.bottom, -tasma.alt)
    }
}
