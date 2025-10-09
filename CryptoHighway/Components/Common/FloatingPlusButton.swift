//
//  FloatingPlusButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.10.2025.
//

import SwiftUI

struct FloatingPlusButton: View {
    var color: Color = .colorPrimary1
    var action: () -> Void = {}
    
    var body: some View {
        Button {
            action()
        } label: {
            Image("PlusIcon")
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                .foregroundStyle(.colorBackgroundDark)
                .background(
                    Circle()
                        .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                        .foregroundStyle(color)
                )
        }

    }
}

#Preview {
    FloatingPlusButton()
}
