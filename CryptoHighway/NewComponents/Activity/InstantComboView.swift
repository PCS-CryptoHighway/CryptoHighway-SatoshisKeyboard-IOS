//
//  InstantCombo.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.02.2026.
//

import SwiftUI

struct InstantComboView: View {
    var body: some View {
        ///Instant Combo
        HStack {
            VStack(alignment: .leading, spacing: normalizeHeight(8))
            {
                Text("Instant Combo")
                    .foregroundStyle(.colorTextDark)
                    .font(.inter(normalize(16), weight: .bold))

                Text(
                    "Rum tender fluke killick\nblack yard spirits blow"
                )
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .font(.inter(normalize(12), weight: .medium))
                .multilineTextAlignment(.leading)
            }

            Spacer()

        }
        .padding(.vertical, normalizeHeight(24))
        .padding(.horizontal, normalizeHeight(16))
        .overlay(alignment: .trailing) {
            LFAButton()
                .padding(.top, normalizeHeight(80))
                .padding(.trailing, normalizeHeight(20))
        }
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .foregroundStyle(Color(hex: "00917D"))
                .frame(maxHeight: normalizeHeight(104))
        )
    }
}

#Preview {
    InstantComboView()
}
