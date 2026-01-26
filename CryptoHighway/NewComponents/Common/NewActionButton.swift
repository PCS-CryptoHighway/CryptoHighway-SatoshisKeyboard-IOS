//
//  NewActionButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.01.2026.
//

import SwiftUI

struct NewActionButton: View {
    var name: String
    var backgroundColor: Color = Color(hex: "0E7471")
    var action: () -> Void = {}
    
    var body: some View {
        Button(action: { action() }) {
            Text(name)
                .font(.inter(normalize(20), weight: .semibold))
                .foregroundStyle(Color(hex: "020E14"))
                .padding(.vertical, normalizeHeight(14))
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .foregroundStyle(backgroundColor)
                )
        }
    }
}
