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
                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
            
            Text(navigationTitle)
                .font(.inter(20, weight: .medium))
                .foregroundStyle(Color.rdlMetin)
            Spacer()
        }
        .padding(.top, normalizeHeight(32))
    }
}

#Preview {
    CryptoHighwayHeader()
}
