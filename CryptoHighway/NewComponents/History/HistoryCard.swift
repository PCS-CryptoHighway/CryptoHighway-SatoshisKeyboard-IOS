//
//  HistoryCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.02.2026.
//

import Kingfisher
import SwiftUI

struct HistoryCard: View {
    var iconName: String
    var title: String
    var date: String
    var baseImage: String
    var quoteImage: String
    var baseItemCode: String? = nil
    var quoteItemCode: String? = nil
    var baseItemName: String
    var quoteItemName: String
    var quantity: Int
    var price: String
    var totalAmount: String
    
    private var cardBackgroundColor: Color { .rdlGirdi }
    private var dolarli: Bool { HistoryPara.dolarli(baseItemName, quoteItemName) }
    private var imageBackgroundColor: Color { .rdlGirdi }
    
    var body: some View {
        VStack {
            HStack {
                HStack {
                    Image(iconName)
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(12),
                            height: normalizeWidth(12)
                        )
                        .foregroundStyle(Color.rdlMetin)

                    Text(title)
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(Color.rdlMetin)
                }
                .padding(.vertical, normalizeHeight(6))
                .padding(.horizontal, normalizeWidth(8))
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .foregroundStyle(Color.rdlMetin.opacity(0.05))
                )

                Spacer()

                Text(date)
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(Color.rdlMetin.opacity(0.05))
                .padding(.horizontal, -normalizeWidth(7))

            HStack {
                ZStack {
                    ItemIcon(itemCode: quoteItemCode, imageUrl: quoteImage, size: normalizeWidth(28))
                        .clipShape(Circle())
                        .background(Circle().fill(imageBackgroundColor))

                    ItemIcon(itemCode: baseItemCode, imageUrl: baseImage, size: normalizeWidth(28))
                        .clipShape(Circle())
                        .background(Circle().fill(imageBackgroundColor))
                        .overlay(
                            Circle()
                                .stroke(cardBackgroundColor, lineWidth: 2)
                        )
                        .offset(x: normalizeWidth(8), y: normalizeHeight(8))
                }

                VStack(alignment: .leading) {
                    Text("\(HistoryPara.ad(quoteItemName)) → \(HistoryPara.ad(baseItemName))")
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(Color.rdlMetin)

                    // 🔴 Apple 3.1.5(a) — SİMÜLE FİYAT İŞARETİ (2026-08-22).
                    //
                    // KUSUR NEYDİ: bu kart bir DEĞİŞİM ORANI basıyor
                    // (`formattedPrice(price)`) ama History üçlüsünün
                    // hiçbirinde "simüle" sinyali YOKTU — ölçüldü:
                    // `SIMULATED|TradingDisclaimerFooter` → HistoryView 0 ·
                    // HistoryDetailView 0 · HistoryCard 0. Aynı anda CoinValue,
                    // TerminalValueCard ve grafik filigranı ibareyi TAŞIYOR;
                    // yani yasa vardı, bu zincire İNMEMİŞTİ. Ekran tarih ·
                    // çift · oran · miktar ile tam bir işlem defteri gibi
                    // okunuyordu.
                    //
                    // NİYE AYRI ROZET DEĞİL, METNİN İÇİNDE: oran satırı dar ve
                    // tek satır; yanına kapsül koymak dar ekranda sağdaki
                    // miktar sütununu kırpıyordu. İbare fiyatın KENDİ metnine
                    // yazılınca fiyattan AYRILAMAZ — kart nereye taşınırsa
                    // taşınsın işaret onunla gider. (Emsal: PositionsCard
                    // "SIMULATED ibaresi metnin İÇİNDE (Apple 3.1.5(a))".)
                    //
                    // "SIMULATED" kanonik EN ([K] yasası, emsal
                    // SimulatedChartWatermark) → yeni i18n anahtarı YOK.
                    Text(
                        "\(HistoryPara.ad(baseItemName)) / \(HistoryPara.ad(quoteItemName)) · \(HistoryPara.fiyat(price, dolarli: dolarli)) · virtual $"
                    )
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(Color.rdlSolukIkincil)
                }
                .padding(.leading, normalizeWidth(12))

                Spacer()

                VStack(alignment: .trailing) {
                    Text("\(quantity)")
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(Color.rdlKazancCH)

                    Text("-\(HistoryPara.tutar(totalAmount, dolarli: dolarli))")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                }
                .padding(.leading, normalizeWidth(12))
            }
            .padding(.horizontal, normalizeWidth(8))
            .padding(.vertical, normalizeHeight(4))
        }
        .padding(.top, normalizeHeight(8))
        .padding(.bottom, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(8))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(cardBackgroundColor)
        )
    }
}
