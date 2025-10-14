//
//  SearchField.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.10.2025.
//

import SwiftUI

struct SearchField: View {
    @Binding var searchText: String
    var body: some View {
        HStack(spacing: normalizeWidth(6)){
            Image("MagnifyingGlass")
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(20), height: normalizeWidth(20))
                .foregroundStyle(.colorTextDark)
            
            TextField(
                "",
                text: $searchText,
                prompt: Text("Search...").foregroundStyle(.colorTextDark)
            )
            .font(.dmSans(normalize(14), weight: .regular))
            .foregroundStyle(.colorTextDark)
        }
        .padding(.leading, normalizeWidth(16))
        .padding(.vertical, normalizeWidth(6))
        .background(Color.colorSurfaceDark4)
        .clipShape(RoundedRectangle(cornerRadius: normalize(6)))
    }
}
