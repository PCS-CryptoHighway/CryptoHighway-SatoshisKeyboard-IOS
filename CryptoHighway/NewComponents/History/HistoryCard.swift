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
    
    // E1-8: `color-surface-dark2` ölü ilan edildi (Reader siliyor) — girdi zemini rolü.
    private let cardBackgroundColor = Color.rdlGirdi
    private let imageBackgroundColor = Color.rdlGirdi
    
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
                        .foregroundStyle(.colorTextDark)

                    Text(title)
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }
                .padding(.vertical, normalizeHeight(6))
                .padding(.horizontal, normalizeWidth(8))
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .foregroundStyle(.colorTextDark.opacity(0.05))
                )

                Spacer()

                Text(date)
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
            }
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.colorTextDark.opacity(0.05))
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
                    Text("\(quoteItemName) → \(baseItemName)")
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextDark)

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
                        "\(baseItemName) / \(quoteItemName) · \(formattedPrice(price)) · virtual $"
                    )
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                }
                .padding(.leading, normalizeWidth(12))

                Spacer()

                VStack(alignment: .trailing) {
                    Text("\(quantity)")
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorPrimary1)

                    Text("-\(totalAmount)")
                        .font(.inter(normalize(10), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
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
