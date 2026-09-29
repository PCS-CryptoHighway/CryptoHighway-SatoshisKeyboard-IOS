//
//  CircularButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.09.2025.
//

import SwiftUI

struct CircularButton: View {
    var imageName: String = "GearSix"
    var action: () -> Void = {}
    var body: some View {
        Button {
            action()
        } label: {
            Image(imageName)
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(18), height: normalizeWidth(18))
                .foregroundStyle(Color.rdlSolukIkincil)
                .background(
                    Circle()
                        .frame(width: normalizeWidth(36), height: normalizeWidth(36))
                        .foregroundStyle(Color.rdlGirdi)
                )
        }
        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

    }
}

#Preview {
    CircularButton()
}
