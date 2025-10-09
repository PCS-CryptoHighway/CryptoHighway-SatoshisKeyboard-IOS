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
    let mode: MainTabView.SuiteMode
    
    private var activeColor: Color {
        if isSelected{
            return mode == .crypto ? .colorPrimary2 : .colorPrimary1
        }else{
            return .colorTextDark
        }
    }

    var body: some View {
        VStack(spacing: 4) {
            Image(icon)
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .frame(width: normalizeWidth(24), height: normalizeHeight(24))
                .foregroundStyle(activeColor)

            Text(title)
                .font(.dmSans(normalize(12), weight: .regular))
                .foregroundStyle(activeColor)
        }
        .frame(maxHeight: .infinity, alignment: .center)
    }
}
