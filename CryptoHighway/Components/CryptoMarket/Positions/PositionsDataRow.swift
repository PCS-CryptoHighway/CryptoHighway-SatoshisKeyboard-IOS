//
//  PositionsDataRow.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.12.2025.
//

import SwiftUI

struct PositionsDataRow: View {
    let title: String
    let value: String
    var valueColor: Color = .colorTextDark
    
    var body: some View {
        HStack {
            Text(title)
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(valueColor)
            
            Spacer()
            
            Text(value)
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(valueColor)
        }
    }
}

struct PositionActionButton: View {
    let title: String
    var isPrimary: Bool = true 
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.dmSans(normalize(12), weight: isPrimary ? .medium : .regular))
                .foregroundStyle(.colorTextDark)
                .padding(.vertical, normalizeHeight(2))
                .padding(.horizontal, isPrimary ? normalizeWidth(4) : 0)
                .background(
                    isPrimary ? RoundedRectangle(cornerRadius: normalize(4)).foregroundStyle(.colorSurfaceDark) : nil
                )
        }
        .buttonStyle(ScaleButtonStyle())   // 12.1 · satır eylemi — ikincil
    }
}
