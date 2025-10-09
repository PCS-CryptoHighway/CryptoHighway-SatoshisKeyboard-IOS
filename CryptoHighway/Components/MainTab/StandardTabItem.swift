//
//  StandardTabItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI

struct StandardTabItem: View {
    let title: String
    let icon: String
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 4) {
            Image(icon)
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .frame(width: normalizeWidth(24), height: normalizeHeight(24))
                .foregroundStyle(isSelected ? Color.colorPrimary1 : Color.colorTextDark)

            Text(title)
                .font(.dmSans(normalize(12), weight: .regular))
                .foregroundStyle(isSelected ? Color.colorPrimary1 : Color.colorTextDark)
        }
        .frame(maxHeight: .infinity, alignment: .center)
    }
}
