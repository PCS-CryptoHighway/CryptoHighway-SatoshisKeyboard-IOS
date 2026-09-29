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
            hapticFeedback()   // üç duyu: göz + parmak (Market dirilişi, 2026-09-14)
            //
            action()
        } label: {
            Text(LocalizedStringKey(text))
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(Color.rdlSolukIkincil)
        }
        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
    }
}

