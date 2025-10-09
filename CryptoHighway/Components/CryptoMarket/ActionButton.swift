//
//  ActionButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.10.2025.
//

import SwiftUI

struct ActionButton: View {
    var action: () -> Void = {}
    var body: some View {
        Button {
           //coin action
            action()
        } label: {
            Text("Action")
                .font(.dmSans(normalize(14), weight: .semibold))
                .foregroundStyle(.colorBackgroundDark)
                .padding(.vertical, normalizeHeight(7))
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: normalize(7))
                        .foregroundStyle(.colorPrimary2)
                )
        }
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    ActionButton()
}
