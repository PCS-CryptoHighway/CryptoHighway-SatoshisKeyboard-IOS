//
//  NewTerminalView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

struct NewTerminalView: View {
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
                TerminalMerchantsCard()
                    .padding(.top, normalizeHeight(8))
                    .padding(.horizontal, normalizeWidth(16))
                    .zIndex(0)

                TerminalValueCard()
                    .padding(.top, normalizeHeight(1))
                    .padding(.horizontal, normalizeWidth(16))
                    .zIndex(1)

                TerminalCashCard()
                    .padding(.top, normalizeHeight(1))
                    .padding(.horizontal, normalizeWidth(16))
                    .zIndex(1)

                TerminalCashCardInfo()
                    .padding(.top, normalizeHeight(1))
                    .padding(.horizontal, normalizeWidth(16))

                // Action Button
                NewActionButton()
                    .padding(.top, normalizeHeight(10))
                    .padding(.horizontal, normalizeWidth(16))

                // Numpad
                TerminalNumpad()
                    .padding(.top, normalizeHeight(10))
                    .padding(.horizontal, normalizeWidth(16))

                Spacer()

            }
        }
    }
}

#Preview {
    NewTerminalView()
}
