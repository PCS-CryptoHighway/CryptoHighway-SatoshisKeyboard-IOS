//
//  Coins.swift
//  CryptoHighway
//

import SwiftUI

struct Coins: View {
    @Binding var selectedCoin: String
    @Namespace private var coinNamespace

    private let coins = ["SOL", "ETH", "BTC"]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(coins, id: \.self) { coin in
                Button {
                    hapticFeedback()
                    withAnimation(RDLMotion.honest(.spring(response: 0.35, dampingFraction: 0.65))) {
                        selectedCoin = coin
                    }
                } label: {
                    Text(coin)
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(textGradient(isSelected: selectedCoin == coin))
                        .padding(.vertical, normalizeHeight(8))
                        .frame(maxWidth: .infinity)
                        .background {
                            if selectedCoin == coin {
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .fill(Color.rdlDerinlik)   // seçili coin paneli (E-1: opak panel → derinlik)
                                    .matchedGeometryEffect(id: "coinBackground", in: coinNamespace)
                            }
                        }
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
            }
        }
        .padding(.vertical, normalizeHeight(4))
        .padding(.horizontal, normalizeWidth(4))
        .frame(maxWidth: .infinity)
        // 🔴 KANONİK KABUĞA ÇEKİLDİ (2026-09-15 · hüküm 21.222 · sınıf turu)
        //    Dolgu ZATEN `Color.kartZemini` idi, elle yazılmış hâli. Kanonu
        //    KOPYALAYAN kod kanonu ÇAĞIRMIYORSA kanondan yararlanamaz:
        //    dövülmüş bizote bu yüzeye HİÇ ulaşmıyordu.
        .cardStyle(cornerRadius: normalize(16))
    }

    private func textGradient(isSelected: Bool) -> LinearGradient {
        isSelected
            ? LinearGradient(colors: [.brand, .secimYesili], startPoint: .leading, endPoint: .trailing)
            : LinearGradient(colors: [Color.rdlSoluk], startPoint: .leading, endPoint: .trailing)
    }
}

#Preview {
    ZStack {
        Color.rdlZemin.ignoresSafeArea()
        Coins(selectedCoin: .constant("SOL"))
            .padding()
    }
}
