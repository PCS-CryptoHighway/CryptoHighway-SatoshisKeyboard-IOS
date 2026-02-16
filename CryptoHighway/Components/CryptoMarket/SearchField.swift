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

struct PairSearchField: View {
    
    @Binding var searchText: String
    var body: some View {
        HStack(spacing: normalizeWidth(12)){
            Image("MagnifyingGlass")
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(20), height: normalizeWidth(20))
                .foregroundStyle(.colorTextDark)
            
            TextField(
                "",
                text: $searchText,
                prompt: Text("Search...").foregroundStyle(Color(hex: "FFFFFF").opacity(0.4))
            )
            .font(.inter(normalize(14), weight: .semibold))
            .foregroundStyle(.colorTextDark)
        }
        .padding(.leading, normalizeWidth(16))
        .padding(.vertical, normalizeWidth(14))
        .background(Color(hex: "000000").opacity(0.2))
        .applyConcentricity()
    }
}

extension View {
    @ViewBuilder
    func applyConcentricity(cornerRadius: CGFloat? = nil)-> some View {
        if #available(iOS 26.0, *){
            self.clipShape(.rect(corners: .concentric(), isUniform: true))
        }else{
            self.clipShape(RoundedRectangle(cornerRadius: normalize(cornerRadius ?? 16)))
        }
    }
}
