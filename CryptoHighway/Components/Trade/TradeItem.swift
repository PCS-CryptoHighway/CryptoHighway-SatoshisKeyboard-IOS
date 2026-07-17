//
//  TradeItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct TradeItem: View {
    var imageName: String = "bodies_circle"
    var itemCode: String? = nil
    var tradeText: String
    var quantity: Int
    var price: String = "5000 USD"
    var closeTrade: () -> Void = {}
    var body: some View {
        HStack(alignment: .center) {
            ItemIcon(itemCode: itemCode, imageUrl: imageName, size: normalizeWidth(36))
                .clipShape(Circle())
                .padding(.leading, normalizeWidth(8))

            Text("\(quantity)")
                .font(.dmSans(normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark)
                .background {
                    Circle()
                        .frame(
                            width: normalizeWidth(30),
                            height: normalizeWidth(30)
                        )
                        .foregroundStyle(.colorTextMutedDark2)
                }
                .padding(.leading, normalizeWidth(16))

            Text(tradeText)
                .font(.dmSans(normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark)
                .padding(.leading, normalizeWidth(16))

            Spacer()

            Text("\(price)")
                .font(.dmSans(normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark)

            Button {
                //Close Trade
                closeTrade()
            } label: {
                Image("CaretCircleRight")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )
                    .foregroundStyle(.colorTextDark)
            }

        }
        .padding(.vertical, normalizeHeight(10))
        .padding(.horizontal, normalizeWidth(4))
        .background(
            RoundedRectangle(cornerRadius: normalize(4))
                .foregroundStyle(.colorSurfaceDark2)
                .overlay(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: normalize(4))
                        .frame(height: normalizeHeight(1))
                        .foregroundStyle(.colorSurfaceDark4)
                }
        )
        .padding(.horizontal, normalizeWidth(16))
    }
}

struct InteractiveTradeItem: View {
    var isInteractive: Bool = false
    var imageName: String = "bodies_circle"
    var itemCode: String? = nil
    var tradeText: String
    var price: String = "5000 USD"
    var requestPrice: String = "5200 USD"
    var acceptAction: () -> Void = {}
    var rejectAction: () -> Void = {}

    var body: some View {
        HStack(alignment: .center) {
            ItemIcon(itemCode: itemCode, imageUrl: imageName, size: normalizeWidth(36))
                .clipShape(Circle())
                .padding(.leading, normalizeWidth(8))

            Text(tradeText)
                .font(.dmSans(normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark)
                .padding(.leading, normalizeWidth(6))

            Spacer()

            Text("\(price)")
                .font(.dmSans(normalize(16), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
                .padding(.leading, normalizeWidth(6))

            Text("\(requestPrice)")
                .font(.dmSans(normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark)
                .padding(.leading, normalizeWidth(6))

            if isInteractive {
                Button {
                    //Accept Action
                    acceptAction()
                } label: {
                    Image("acceptButton")
                        .resizable()
                        .frame(
                            width: normalizeWidth(24),
                            height: normalizeHeight(24)
                        )
                        .contentShape(Circle())
                }

                Button {
                    //Reject Action
                    rejectAction()
                } label: {
                    Image("rejectButton")
                        .resizable()
                        .frame(
                            width: normalizeWidth(24),
                            height: normalizeHeight(24)
                        )
                        .contentShape(Circle())
                }
                .padding(.trailing, normalizeWidth(6))
            }

        }
        .padding(.vertical, normalizeHeight(10))
        .padding(.horizontal, normalizeWidth(4))
        .background(
            RoundedRectangle(cornerRadius: normalize(4))
                .foregroundStyle(.colorSurfaceDark2)
        )
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    ZStack {
        Color.colorBackgroundDark
            .ignoresSafeArea()
        VStack {
            InteractiveTradeItem(isInteractive: true, tradeText: "Golden")
            TradeItem(tradeText: "Items", quantity: 1)
        }

    }
}
