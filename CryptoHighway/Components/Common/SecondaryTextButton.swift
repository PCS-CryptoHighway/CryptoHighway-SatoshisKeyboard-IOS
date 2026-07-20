//
//  SecondaryTextButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct SecondaryTextButton: View {
    var text: String
    var action: () -> Void = {}
    var body: some View {
        Button {
            //MARK: Buy Action
            action()
        } label: {
            Text(text)
                .foregroundStyle(.colorBackgroundDark)
                .font(.dmSans(normalize(16), weight: .bold))
                .lineLimit(1)
                .frame(width: normalizeWidth(90))
                .padding(.horizontal, normalizeWidth(10))
                .padding(.vertical, normalizeHeight(7))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .foregroundStyle(.colorPrimary2)
                )
        }
    }
}

