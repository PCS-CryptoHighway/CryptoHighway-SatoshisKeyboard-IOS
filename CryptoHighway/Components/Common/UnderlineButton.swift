//
//  UnderlineButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 1.10.2025.
//

import SwiftUI

struct UnderlineButton: View {
    var text: String
    var action: () -> Void = { }

    var body: some View {
        Button {
            //MARK: See All Button
            action()
        } label: {
            Text(LocalizedStringKey(text))
                .font(.dmSans(normalize(10), weight: .medium))
                .foregroundStyle(.colorTextMutedDark)
                .underline()
        }
        .padding(.bottom, normalizeHeight(6))
    }
}
