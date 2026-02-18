//
//  HistoryDetailView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.02.2026.
//

import Kingfisher
import SwiftUI

struct HistoryDetailView: View {
    @EnvironmentObject var router: MainFlowRouter
    let params: HistoryDetailParams

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                Arrow_Header(title: "Transaction Details") {
                    router.pop()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))

                ZStack {
                    // 1. Quote Image (Altta kalan)
                    KFImage(URL(string: params.quoteImage))
                        .placeholder {
                            Circle().fill(Color.gray.opacity(0.3))
                        }
                        .resizable()
                        .scaledToFill()
                        .frame(
                            width: normalizeWidth(64),
                            height: normalizeWidth(64)
                        )
                        .clipShape(Circle())
                        .background(Circle().fill(Color.colorTabBar))  // PNG arkası için

                    // 2. Base Image (Üstte kalan)
                    KFImage(URL(string: params.baseImage))
                        .placeholder {
                            Circle().fill(Color.gray.opacity(0.3))
                        }
                        .resizable()
                        .scaledToFill()
                        .frame(
                            width: normalizeWidth(64),
                            height: normalizeWidth(64)
                        )
                        .clipShape(Circle())
                        .background(Circle().fill(Color.colorTabBar))  // PNG arkası için
                        .overlay(
                            Circle()
                                .stroke(Color.colorTabBar, lineWidth: 4)  // Kesik efekti için stroke
                        )
                        .offset(x: normalizeWidth(24), y: normalizeWidth(24))
                }

                .padding(.top, normalizeHeight(125))

                Text("\(params.quoteName) -> \(params.baseName)")
                    .foregroundStyle(.colorTextDark)
                    .font(.inter(normalize(24), weight: .bold))
                    .padding(.top, normalizeHeight(48))

                Spacer()

                Label("Received", systemImage: "checkmark.circle")
                    .foregroundStyle(Color(hex: "#00BC7D"))
                    .font(.inter(normalize(13), weight: .medium))
                    .padding(.vertical, normalizeHeight(6))
                    .padding(.horizontal, normalizeWidth(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(Color(hex: "#00BC7D").opacity(0.1))
                    )

                VStack(spacing: normalizeHeight(24)) {
                    DetailRow(
                        title: "Paid",
                        value: "-\(params.totalAmount)",
                        valueColor: .colorError
                    )
                    DetailRow(
                        title: "Received",
                        value: params.quantity,
                        valueColor: .colorPrimary1
                    )
                    DetailRow(
                        title: "Rate",
                        value:
                            "1 \(params.quoteName) = \(formattedPrice(params.price)) \(params.baseName)",
                        valueColor: .colorTextDark
                    )
                    DetailRow(
                        title: "Status",
                        value: "Success",
                        valueColor: .colorPrimary1
                    )
                    DetailRow(
                        title: "Date Created",
                        value: params.date,
                        valueColor: .colorTextDark
                    )
                }
                .padding(normalize(16))
                .background(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .foregroundStyle(.colorTextDark.opacity(0.05))
                )
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeWidth(8))

                Button {
                    router.pop()
                } label: {
                    Text("Dismiss")
                        .foregroundStyle(.colorTextDark)
                        .font(.inter(normalize(16), weight: .semibold))
                        .padding(.vertical, normalizeHeight(13))
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .foregroundStyle(.colorTextDark.opacity(0.05)))
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeWidth(8))
//                .padding(.bottom, normalizeHeight(20))
                .safeAreaPadding(.bottom)

            }
        }
        .preference(key: TabBarHiddenKey.self, value: true)
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    let valueColor: Color

    var body: some View {
        HStack {
            Text(title)
                .font(.inter(normalize(13), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.6))
            Spacer()
            Text(value)
                .font(.inter(normalize(13), weight: .medium))
                .foregroundStyle(valueColor)
        }
    }
}

