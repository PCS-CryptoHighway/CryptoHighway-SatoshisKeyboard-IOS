//
//  FavoritesRow.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

// Generic yapı: PriceContent herhangi bir View olabilir (LivePriceText gibi)
struct FavoritesRow<PriceContent: View>: View {
    let isFavorite: Bool
    let shortSymbol: String   // "BTC"
    let pairSuffix: String    // "/USDT"
    let pnlText: String?      // PNL hala string olarak hesaplanıp gelecek
    
    // String yerine ViewBuilder alıyoruz
    let priceContent: PriceContent
    
    var onToggleFavorite: () -> Void

    // Init bloğu sayesinde kullanımı kolaylaştırıyoruz
    init(
        isFavorite: Bool,
        shortSymbol: String,
        pairSuffix: String,
        pnlText: String?,
        onToggleFavorite: @escaping () -> Void,
        @ViewBuilder priceContent: () -> PriceContent
    ) {
        self.isFavorite = isFavorite
        self.shortSymbol = shortSymbol
        self.pairSuffix = pairSuffix
        self.pnlText = pnlText
        self.onToggleFavorite = onToggleFavorite
        self.priceContent = priceContent()
    }

    var body: some View {
        HStack(alignment: .center) {
            Image(isFavorite ? "starfill" : "star")
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                .foregroundStyle(
                    isFavorite ? Color.rdlAmberCH : Color.rdlSolukAcik
                )
                .onTapGesture {
                    hapticFeedback()
                    withAnimation(RDLMotion.honest(.spring(response: 0.25, dampingFraction: 0.6))) {
                        onToggleFavorite()
                    }
                }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun

            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                (Text(shortSymbol)
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                    + Text(pairSuffix)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlSolukAcik))
            }
            .padding(.leading, normalizeWidth(8))

            Spacer()

            VStack(alignment: .trailing, spacing: normalizeHeight(2)) {
                // BURASI DEĞİŞTİ: String yerine View basıyoruz
                priceContent
                
                if let pnl = pnlText, !pnl.isEmpty {
                    Text(pnl)
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(
                            // X338: bilinmeyen yüzde «—» soluk (CryptoTickerRow'un bilinmeyen fiyat kalıbı), yeşil değil.
                            // X364: sıfıra yuvarlanan «%0,00» (işaretsiz) nötr — eskiden «-» yoksa yeşil.
                            pnl == "—" ? Color.rdlSoluk : skYonRengi(skMetinYonu(pnl), kar: Color.brandGreen, zarar: Color.brandRed)
                        )
                        .contentTransition(.numericText())
                        .sk24SaatSesi(pnl, bekleniyor: pnl == "—")   // Onay 291 kalem 2: arama satırı, geçici «—»
                }
            }
        }
    }
}
