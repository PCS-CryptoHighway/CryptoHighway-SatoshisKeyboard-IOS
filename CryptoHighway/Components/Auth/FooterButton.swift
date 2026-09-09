//
//  FooterButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 28.08.2025.
//

import SwiftUI

struct FooterButton: View {
    var firstText: String
    var secondText: String
    var action: () -> Void = {}
    var body: some View {
        HStack {
            Text(LocalizedStringKey(firstText))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.4))

            Button(
                action: {
                    //MARK: Sign Up
                    hapticFeedback()
                    action()
                },
                label: {
                    Text(LocalizedStringKey(secondText))
                        .font(.inter(normalize(12), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                }
            )
            .buttonStyle(ScaleButtonStyle())   // 12.1 · kayıt bağlantısı — ikincil
        }
    }
}
