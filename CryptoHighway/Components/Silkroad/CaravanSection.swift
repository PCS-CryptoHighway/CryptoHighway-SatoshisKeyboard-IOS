//
//  CaravanSection.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.11.2025.
//

import SwiftUI

struct CaravanSection: View {
    @EnvironmentObject var caravanVM: CaravanViewModel
    @EnvironmentObject var caravanTopupsVM: CaravanTopupsViewModel

    @State private var selectedIndex: Int = 0
    @Binding var caravanIndex: Int?
    @Binding var goldIndex: Int?
    @Binding var usdIndex: Int?

    var items: [String] = ["GOLD", "USD", "Items"]

    var body: some View {
        CustomSegmentedPicker(
            selection: $selectedIndex,
            items: items
        )
        .padding(.horizontal, normalizeWidth(58))
        .padding(.top, normalizeHeight(12))

        Group {
            if selectedIndex == 0 {
                CenteredHScroll(
                    items: caravanTopupsVM.gold,
                    index: $goldIndex,
                    itemWidth: normalizeWidth(86),
                    height: normalizeHeight(118),
                    spacing: normalizeWidth(25),
                    lockTripleView: true
                ) { item in
                    GOLDBuyCard(
                        goldCount: formatToShortNumber(item.amount),
                        goldPrice: item.defaultPrice,
                        goldCurrency: item.defaultPriceCurrency
                    )
                }
            } else if selectedIndex == 1 {
                CenteredHScroll(
                    items: caravanTopupsVM.usd,
                    index: $usdIndex,
                    itemWidth: normalizeWidth(86),
                    height: normalizeHeight(118),
                    spacing: normalizeWidth(25),
                    lockTripleView: true
                ) { item in
                    USDBuyCard(
                        usdCount: formatToShortNumber(item.amount),
                        ucsPrice: item.defaultPrice,
                        ucsCurrency: item.defaultPriceCurrency
                    )
                }
            } else {
                CenteredHScroll(
                    items: caravanVM.items,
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
