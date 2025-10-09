//
//  CryptoHighwayHeader.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 28.08.2025.
//

import SwiftUI

struct CryptoHighwayHeader: View {
    var navigationTitle: String = "CryptoHighway"
    var body: some View {
        HStack{
            Image("cryptohighway")
                .resizable()
                .frame(width: normalizeWidth(24), height: normalizeHeight(24))
            
            Text(navigationTitle)
                .font(.dmSans(20, weight: .medium))
                .foregroundStyle(.colorTextDark)
            Spacer()
        }
        .padding(.top, normalizeHeight(30))
    }
}

#Preview {
    CryptoHighwayHeader()
}
