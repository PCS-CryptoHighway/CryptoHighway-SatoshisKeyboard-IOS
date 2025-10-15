//
//  BidAskButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.10.2025.
//

import SwiftUI

struct BidAskButton: View {
    @Binding var bidAskText: String
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: normalize(8))
                .frame(width: normalizeWidth(148), height: normalizeHeight(42))
                .foregroundStyle(.colorSurfaceDark3)
            TextField(
                "",
                text: $bidAskText,
                prompt: Text("BID/ASK")
                    .font(.dmSans(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)
            )
            .font(.dmSans(normalize(14), weight: .bold))
            .keyboardType(.numberPad)
            .foregroundStyle(.colorTextDark)
            .textFieldStyle(.plain)
            .multilineTextAlignment(.center)
            .frame(width: normalizeWidth(110), height: normalizeHeight(36))
        }
    }
}

