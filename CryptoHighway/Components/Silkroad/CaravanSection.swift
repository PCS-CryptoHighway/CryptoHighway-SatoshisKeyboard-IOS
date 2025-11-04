//
//  CaravanSection.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.11.2025.
//

import SwiftUI

struct CaravanSection: View {
    @EnvironmentObject var caravanViewModel: CaravanViewModel

    @State private var selectedIndex: Int = 0
    @Binding var caravanIndex: Int?

    var items: [String] = ["PCS", "USD", "Items"]

    var body: some View {
        CustomSegmentedPicker(
            selection: $selectedIndex,
            items: items
        )
        .padding(.horizontal, normalizeWidth(58))
        .padding(.top, normalizeHeight(12))

        Group {
            if selectedIndex == 0 {
                HStack(spacing: normalizeWidth(25)) {
                    PCSBuyCard(
                        pcsCount: "1 PCS",
                        pcsPrice: "0.05$"
                    )
                    PCSBuyCard(
                        pcsCount: "10 PCS",
                        pcsPrice: "0.5$"
                    )
                    PCSBuyCard(
                        pcsCount: "100 PCS",
                        pcsPrice: "4.6$"
                    )
                }
            } else if selectedIndex == 1 {
                HStack(spacing: normalizeWidth(25)) {
                    USDBuyCard(
                        usdCount: "1 USD",
                        ucsPrice: "1$"
                    )
                    USDBuyCard(
                        usdCount: "10 USD",
                        ucsPrice: "10$"
                    )
                    USDBuyCard(
                        usdCount: "100 USD",
                        ucsPrice: "100$"
                    )
                }
            } else {
                CenteredHScroll(
                    items: caravanViewModel.items,
                    index: $caravanIndex,
                    itemWidth: normalizeWidth(86),
                    height: normalizeHeight(118),
                    spacing: normalizeWidth(25)
                ) { item in
                    ItemsBuyCard(item: item)
                }
            }
        }

    }
}
