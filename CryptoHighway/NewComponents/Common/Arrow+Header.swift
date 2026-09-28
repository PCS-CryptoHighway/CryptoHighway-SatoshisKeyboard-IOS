//
//  Arrow+Header.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.02.2026.
//

import SwiftUI

struct Arrow_Header: View {
    var title: String = ""
    var buttonVisible: Bool = true
    var action: () -> Void = { }

    
    var body: some View {
        HStack (spacing: normalizeWidth(16)) {
            if buttonVisible {
                Button {
                    hapticFeedback()
                    action()
                } label: {
                    Image("ArrowLeft")
                        .resizable()
                        .renderingMode(.template)
                        .foregroundStyle(Color.rdlMetin)
                        .frame(
                            width: normalizeWidth(20),
                            height: normalizeWidth(20)
                        )
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
            }
            
            Text(LocalizedStringKey(title))
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            Spacer()

        }
    }
}

#Preview {
    Arrow_Header()
}
