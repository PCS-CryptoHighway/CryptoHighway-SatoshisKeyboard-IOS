//
//  NewTerminalView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

struct NewTerminalView: View {
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @EnvironmentObject var userVM: UserViewModel
    @State private var showSelectPairSheet: Bool = false
    @State private var isBuyMode: Bool = true

    @State private var selectedPair: PairData?

    @State private var quoteUserItem: UserItem?
    @State private var baseUserItem: UserItem?

    var body: some View {
        ZStack {
            Color.colorTabBar
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                NewHeader(pageName: "Terminal")

                // Tabs
                TerminalTabs()
                    .padding(.top, normalizeHeight(20))
                    .padding(.horizontal, normalizeWidth(16))

                // Cards Section (Merchants & Value)
                TerminalMerchantsCard(
                    pair: selectedPair,
                    userItem: isBuyMode ? quoteUserItem : baseUserItem,
                    isBuyMode: isBuyMode,
                    action: {
                        showSelectPairSheet = true
                    }
                )
                .padding(.top, normalizeHeight(10))
                .padding(.horizontal, normalizeWidth(16))
                .zIndex(0)

                TerminalValueCard()
                    .padding(.top, normalizeHeight(3))
                    .padding(.horizontal, normalizeWidth(16))
                    .zIndex(1)

                TerminalCashCard(
                    isBuyMode: $isBuyMode,
                    pair: selectedPair,
                    userItem: isBuyMode ? baseUserItem : quoteUserItem
                )
                .padding(.top, normalizeHeight(3))
                .padding(.horizontal, normalizeWidth(16))
                .zIndex(1)

                TerminalCashCardInfo()
                    .padding(.top, normalizeHeight(1))
                    .padding(.horizontal, normalizeWidth(16))

                // Action Button
                NewActionButton(
                    name: isBuyMode ? "BUY" : "SELL",
                    backgroundColor: isBuyMode
                        ? Color(hex: "0E7471") : .colorPrimary2
                )
                .padding(.top, normalizeHeight(12))
                .padding(.horizontal, normalizeWidth(16))
                // Numpad
                TerminalNumpad()
                    .padding(.top, normalizeHeight(10))
                    .padding(.horizontal, normalizeWidth(16))

                Spacer()

            }
        }
        .onAppear {
            DispatchQueue.main.async {
                userVM.getUserWallet()
            }

            // Sadece pairs'i yükle, otomatik seçim yapma
            if marketplaceVM.pairs.isEmpty {
                marketplaceVM.getPairs()
            }
        }
        .sheet(isPresented: $showSelectPairSheet) {
            SelectPairSheet { pair in
                self.selectPair(pair)
                showSelectPairSheet = false
            }
        }
    }

    func selectPair(_ pair: PairData) {
        self.selectedPair = pair
        self.baseUserItem = nil
        self.quoteUserItem = nil

        // Önceki subscription'ları iptal et
        self.userVM.cancellables.removeAll()

        userVM.fetchSingleItem(itemId: pair.baseItemId)
            .receive(on: DispatchQueue.main)
            .sink { item in
                self.baseUserItem = item
            }
            .store(in: &userVM.cancellables)

        if pair.quoteAsset == "USD" {
            self.quoteUserItem = nil
        } else {
            if let quoteId = pair.quoteItemId {
                userVM.fetchSingleItem(itemId: quoteId)
                    .receive(on: DispatchQueue.main)
                    .sink { item in
                        self.quoteUserItem = item
                    }
                    .store(in: &userVM.cancellables)
            }
        }
    }
}

#Preview {
    NewTerminalView()
        .environmentObject(MarketPlaceViewModel())
        .environmentObject(UserViewModel())
}
