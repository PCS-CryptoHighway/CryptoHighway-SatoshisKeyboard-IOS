//
//  ImageButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.09.2025.
//

import SwiftUI

struct ImageButton: View {
    var imageName: String = "cekic_icon"
    var action: () -> Void = {}
    var body: some View {
        Button {
            action()
        } label: {
            Image(imageName)
                .resizable()
                .frame(width: normalizeWidth(72), height: normalizeWidth(72))
        }
        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

    }
}

#Preview {
    ImageButton()
}
