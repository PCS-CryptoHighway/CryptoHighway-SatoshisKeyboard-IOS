//
//  CoinAction.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI

struct CoinAction: View {
    let text: String
    let pnl: String
    /// X346: bilinmeyen yüzde «—» soluk (`FavoritesRow` · `ProCoinCard` kalıbı); yeşil / kırmızı yön almaz.
    private var pnlRengi: Color {
        // X364: «—» ve sıfıra yuvarlanan «%0,00» (işaretsiz) nötr (`skYonRengi` · `skMetinYonu`).
        pnl == "—" ? Color.rdlSoluk : skYonRengi(skMetinYonu(pnl), kar: Color.brandGreen, zarar: Color.brandRed)
    }
    var body: some View {
        VStack {
            HStack{
                Text(text)
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.trailing, normalizeWidth(8))
                
                Text(pnl)
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(pnlRengi)
                    .contentTransition(.numericText())
                    .sk24SaatSesi(pnl, bekleniyor: pnl == "—")   // Onay 291 kalem 2: Piyasa başlığı, geçici «—»
                    .padding(.vertical, normalizeHeight(2))
                    .padding(.horizontal, normalizeWidth(2))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(4))
                            .foregroundStyle(pnlRengi.opacity(0.15))
                    )
                
                Spacer()
                
                LivePriceText(symbol: text, font: .inter(normalize(16), weight: .regular))

                // 🔴 SIMULATED İŞARETİ (2026-09-14, Apple 3.1.5(a)).
                //    Market dirilince `simulated_kapsam_guard` bu satırı
                //    yakaladı: CANLI fiyat basan bir yüzey, işlemin SİMÜLE
                //    olduğunu söylemeden gösterilemez. Emsal `CoinValue`:
                //    "nokta (canlı nabız) + dolar işareti + SIMULATED".
                // ⚠ Kanonik EN, çevrilmez (F3.1 [K]) — marka gibi okunur ve
                //    Apple incelemesi bu kelimeyi arar.
                Text(AppLocale.t("sim.badge"))
                    // X390: mühür bir ROZETtir (plan § 0.3 rol kuralı 700 · 10 px; emsal `TerminalValueCard` · `SelectPairSheet`).
                    .rdlYazi(.rozet)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.leading, normalizeWidth(4))
                    .accessibilityLabel(AppLocale.t("a11y.simulated"))
            }
        }
    }
}
