//
//  ConnectButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.10.2025.
//

import SwiftUI

struct ConnectButton: View {
    var color: Color = .colorPrimary1
    var action: () -> Void = {}
    var body: some View {
        Button {
           //coin action
            action()
        } label: {
            Text("Connect")
                .font(.dmSans(normalize(12), weight: .bold))
                .foregroundStyle(.colorBackgroundDark)
                .padding(.vertical, normalizeHeight(2.5))
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: normalize(8))
                        .foregroundStyle(color)
                )
        }
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    ConnectButton()
}
