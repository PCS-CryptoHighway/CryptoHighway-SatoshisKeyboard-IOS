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
    @EnvironmentObject var userVM: UserViewModel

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
                //MARK: Gold Section
                CenteredHScroll(
                    items: caravanTopupsVM.gold,
                    index: $goldIndex,
                    itemWidth: normalizeWidth(86),
                    height: normalizeHeight(118),
                    spacing: normalizeWidth(25)
                ) { item in
                    Button {
                        caravanTopupsVM.buyItem(item) {
                            userVM.getUserWallet(forceRefresh: true)
                        }
                    } label: {
                        CaravanBuyCard(
                            type: .gold,
                            amount: formatToShortNumber(item.amount),
                            price: caravanTopupsVM.getLocalizedPrice(for: item),
                            currency: ""
                        )
                    }
                    .disabled(caravanTopupsVM.isPurchasing)
                    .opacity(caravanTopupsVM.isPurchasing ? 0.6 : 1.0)
                }
            } else if selectedIndex == 1 {
                //MARK: USD Section
                CenteredHScroll(
                    items: caravanTopupsVM.usd,
                    index: $usdIndex,
                    itemWidth: normalizeWidth(86),
                    height: normalizeHeight(118),
                    spacing: normalizeWidth(25)
                ) { item in
                    Button {
                        caravanTopupsVM.buyItem(item) {
                            userVM.getUserWallet(forceRefresh: true)
                        }
                    } label: {
                        CaravanBuyCard(
                            type: .usd,
                            amount: formatToShortNumber(item.amount),
                            price: caravanTopupsVM.getLocalizedPrice(for: item),
                            currency: ""
                        )
                    }
                    .disabled(caravanTopupsVM.isPurchasing)
                    .opacity(caravanTopupsVM.isPurchasing ? 0.6 : 1.0)
                }
            } else {
                //MARK: ITEM Section
                CenteredHScroll(
                    items: caravanVM.items,
                    index: $caravanIndex,
                    itemWidth: normalizeWidth(86),
                    height: normalizeHeight(118),
                    spacing: normalizeWidth(25)
                ) { item in
                    ItemsBuyCard(
                        item: item,
                        displayPrice: caravanVM.getLocalizedPrice(for: item)
                    ) {
                        caravanVM.buyItem(item) {
                            userVM.getUserItems(forceRefresh: true)
                        }
                    }
                    .disabled(caravanVM.isPurchasing)  
                    .opacity(caravanVM.isPurchasing ? 0.6 : 1.0)
                }
            }
        }

    }
}
