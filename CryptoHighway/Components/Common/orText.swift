//
//  orWithText.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct orText: View {
    var body: some View {
        HStack{
            Rectangle()
                .frame(height: normalizeHeight(1))
                .foregroundStyle(.colorSurfaceDark)
            
            Text("or")
                .font(.dmSans(14, weight: .regular))
                .foregroundStyle(.colorTextDark)
                .padding(.horizontal, normalizeWidth(16))
            
            Rectangle()
                .frame(height: normalizeHeight(1))
                .foregroundStyle(.colorSurfaceDark)
        }
        .padding(.horizontal, normalizeWidth(16))
    }
}

#Preview {
    ZStack{
        Color.colorBackgroundDark
            .ignoresSafeArea()
        orText()
    }
    
}
