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
            // Sessiz dokunuştu (indeks:12.0). Bu tuş bir GEZİNME
            // eylemi — basıldığını hissettirmeyen bir gezinme, oyuncuya
            // "bastım mı?" sorusunu sordurur.
            hapticFeedback()
            action()
        } label: {
            Text(LocalizedStringKey(text))
                .font(.dmSans(normalize(10), weight: .medium))
                .foregroundStyle(.colorTextMutedDark)
                .underline()
        }
        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
        .padding(.bottom, normalizeHeight(6))
    }
}
