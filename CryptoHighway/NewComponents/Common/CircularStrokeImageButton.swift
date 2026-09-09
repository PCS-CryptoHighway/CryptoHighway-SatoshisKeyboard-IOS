//
//  CircularStrokeImageButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

struct CircularStrokeImageButton: View {
    var imageName: String
    var action: () -> Void = {}
    var body: some View {
        Button {
            hapticFeedback()
            action()
        } label: {
            Image(imageName)
                .resizable()
                .renderingMode(.template)
                .foregroundStyle(Color(hex: "787D8F"))
                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                .background(
                    Circle()
                        .stroke(
                            .colorTextDark.opacity(0.5),
                            style: StrokeStyle.init(lineWidth: 0.5)
                        )
                        .fill(Color.inkOnAccent)
                        .frame(
                            width: normalizeWidth(34),
                            height: normalizeWidth(34)
                        )
                )
        }
        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
    }
}
