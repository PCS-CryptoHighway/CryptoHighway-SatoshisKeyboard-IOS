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
    /// X414 · K163 (b): tuşun ÜSTÜNDEKİ boş alan (çağıranın kendi boşluğu). Hücre buraya taşar; yetmeyen pay tuşun
    /// satırını büyütür (`satirTabani`), alta taşma yok.
    var ustPay: CGFloat = 0

    /// Satırın en az boyu: hücre (≥ 44) = üst pay + satır. İlk karede de aynı (ölçüye bağlı değil): yapışkan başlığın
    /// boyu bir kez ölçülür (X365), sonradan büyüyen satır şeridin altında kesilirdi (cihazda ölçüldü).
    private var satirTabani: CGFloat { max(0, SKDokunmaHucresi.taban - ustPay) }

    var body: some View {
        Button {
            hapticFeedback()   // üç duyu: göz + parmak (Market dirilişi, 2026-09-14)
            //
            action()
        } label: {
            // X414 (TF 2017 son tarama 2 ✗A): dokunma alanı yalnız yazının kutusuydu (10 pt, iki satır ≈ 24 pt); alt
            // yarısına dokunuş altındaki beyan şeridinin iz koduna gidiyordu. K163 (a) hücre ≥ 44 × 44, yazı AYNI:
            // satır en az `satirTabani` (yazı ortada, sekme adlarıyla aynı çizgide), hücre üstte `ustPay` kadar taşar
            // (yerleşim aşağıda geri alınır); yatayda en az 44 (kardeşler bitişik).
            Text(LocalizedStringKey(text))
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)
                .padding(.horizontal, normalizeWidth(4))
                .frame(minWidth: SKDokunmaHucresi.taban, minHeight: satirTabani)
                .padding(.top, ustPay)
                .contentShape(Rectangle())
        }
        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
        .padding(.top, -ustPay)
    }
}
