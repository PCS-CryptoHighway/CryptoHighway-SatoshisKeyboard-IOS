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

    @State private var selectedTab: CaravanTab = .gold

    var body: some View {
        CaravanTabs(selectedTab: $selectedTab)
            .padding(.top, normalizeHeight(12))

        Group {
            if selectedTab == .premium {
                // MARK: Premium Section (boş)
                Spacer()
            } else if selectedTab == .gold {
                // MARK: Gold Section
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: normalizeWidth(8)) {
                        ForEach(caravanTopupsVM.gold) { item in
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
                                .frame(width: normalizeWidth(86), height: normalizeHeight(118))
                            }
                            .disabled(caravanTopupsVM.isPurchasing)
                            .opacity(caravanTopupsVM.isPurchasing ? 0.6 : 1.0)
                        }
                    }
                    .frame(minWidth: (UIScreen.main.bounds.width - normalizeWidth(32)), alignment: .center)
                }
                .padding(.top, normalizeHeight(12))
                .scrollClipDisabled()
            } else if selectedTab == .usd {
                // MARK: USD Section
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: normalizeWidth(8)) {
                        ForEach(caravanTopupsVM.usd) { item in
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
                                .frame(width: normalizeWidth(86), height: normalizeHeight(118))
                            }
                            .disabled(caravanTopupsVM.isPurchasing)
                            .opacity(caravanTopupsVM.isPurchasing ? 0.6 : 1.0)
                        }
                    }
                    .frame(minWidth: (UIScreen.main.bounds.width - normalizeWidth(32)), alignment: .center)
                }
                .padding(.top, normalizeHeight(12))
                .scrollClipDisabled()
            } else {
                // MARK: Items Section
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: normalizeWidth(8)) {
                        ForEach(caravanVM.items) { item in
                            ItemsBuyCard(
                                item: item,
                                displayPrice: caravanVM.getLocalizedPrice(for: item)
                            ) {
                                caravanVM.buyItem(item) {
                                    userVM.getUserItems(forceRefresh: true)
                                }
                            }
                            .frame(width: normalizeWidth(86), height: normalizeHeight(118))
                            .disabled(caravanVM.isPurchasing)
                            .opacity(caravanVM.isPurchasing ? 0.6 : 1.0)
                        }
                    }
                    .frame(minWidth: (UIScreen.main.bounds.width - normalizeWidth(32)), alignment: .center)
                }
                .padding(.top, normalizeHeight(12))
                .scrollClipDisabled()
            }
        }

        // IAP Disclaimer
        Text("All purchases are for virtual content only and carry no real-world monetary value.")
            .font(.dmSans(normalize(9), weight: .medium))
            .foregroundStyle(.colorTextDark.opacity(0.3))
            .multilineTextAlignment(.center)
            .padding(.top, normalizeHeight(8))
            .padding(.horizontal, normalizeWidth(16))
    }
}
