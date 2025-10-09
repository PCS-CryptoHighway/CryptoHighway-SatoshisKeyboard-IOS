//
//  AppleAndGoogleSquare.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 28.08.2025.
//

import SwiftUI

struct AppleAndGoogleSquare: View {
    var appleAction: () -> Void = { }
    var googleAction: () -> Void = { }
    var body: some View {
        HStack(spacing: normalizeWidth(27)) {
            SquareButton(iconName: "apple-dark") { appleAction() }
            SquareButton(iconName: "google") { googleAction() }
        }
    }
}

#Preview {
    AppleAndGoogleSquare()
}
