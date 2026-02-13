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
                            Color(hex: "FFFFFFF").opacity(0.5),
                            style: StrokeStyle.init(lineWidth: 0.5)
                        )
                        .fill(Color(hex: "020E14"))
                        .frame(
                            width: normalizeWidth(34),
                            height: normalizeWidth(34)
                        )
                )
        }
    }
}
