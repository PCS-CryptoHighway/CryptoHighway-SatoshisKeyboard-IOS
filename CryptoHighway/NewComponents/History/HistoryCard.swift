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
    var baseItemName: String
    var quoteItemName: String
    var quantity: Int
    var price: String
    var totalAmount: String
    
    private let cardBackgroundColor = Color(hex: "#10242D")
    private let imageBackgroundColor = Color(hex: "#10242D")
    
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
                .padding(.horizontal, normalizeHeight(8))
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
                    KFImage(URL(string: quoteImage))
                        .placeholder {
                            Circle().fill(Color.gray.opacity(0.3))
                        }
                        .resizable()
                        .scaledToFill()
                        .frame(
                            width: normalizeWidth(32),
                            height: normalizeWidth(32)
                        )
                        .clipShape(Circle())
                        .background(Circle().fill(imageBackgroundColor))

                    KFImage(URL(string: baseImage))
                        .placeholder {
                            Circle().fill(Color.gray.opacity(0.3))
                        }
                        .resizable()
                        .scaledToFill()
                        .frame(
                            width: normalizeWidth(32),
                            height: normalizeWidth(32)
                        )
                        .clipShape(Circle())
                        .background(Circle().fill(imageBackgroundColor))
                        .overlay(
                            Circle()
                                .stroke(cardBackgroundColor, lineWidth: 2)
                        )
                        .offset(x: normalizeWidth(8), y: normalizeHeight(8))
                }

                VStack(alignment: .leading) {
                    Text("\(quoteItemName) -> \(baseItemName)")
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextDark)

                    Text(
                        "\(baseItemName) / \(quoteItemName) · \(formattedPrice(price))"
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
            .padding(.vertical, normalizeWidth(4))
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
