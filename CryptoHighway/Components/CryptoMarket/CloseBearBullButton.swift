//
//  CloseBearBullButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI

struct CloseBearBullButton: View {
    var action: () -> Void = { }
    var text: String
    var body: some View {
        Button {
            //
            action()
        } label: {
            Text(LocalizedStringKey(text))
                .font(.dmSans(normalize(10), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
        }
        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
    }
}

