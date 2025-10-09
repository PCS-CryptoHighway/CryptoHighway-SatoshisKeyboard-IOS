//
//  MenuOptionRow.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI
struct MenuOptionRow: View {
    let title: String
    let icon: String?
    let selected: Bool
    let action: () -> Void
   
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: normalizeWidth(10)) {
                if icon != nil {
                    Image(icon ?? "Joystick")
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: normalizeWidth(22), height: normalizeHeight(22))
                        .foregroundStyle(.colorTextDark)
                }
                
                Text(title)
                    .font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextDark)
                Spacer()
            }
            .padding(.vertical, normalizeHeight(10))
            .padding(.horizontal, normalizeWidth(10))
            .background(
                RoundedRectangle(cornerRadius: normalize(10), style: .continuous)
                    .fill(selected ? Color.white.opacity(0.1) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
}
