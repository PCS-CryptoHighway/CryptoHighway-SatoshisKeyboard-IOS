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
                .foregroundStyle(Color.rdlMetin)
            
            TextField(
                "",
                text: $searchText,
                prompt: Text("Search...").foregroundStyle(Color.rdlMetin)
            )
            .font(.inter(normalize(14), weight: .regular))
            .foregroundStyle(Color.rdlMetin)
        }
        .padding(.leading, normalizeWidth(16))
        .padding(.vertical, normalizeWidth(6))
        .background(Color.rdlGirdi)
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
                .foregroundStyle(Color.rdlMetin)
            
            TextField(
                "",
                text: $searchText,
                prompt: Text("Search...").foregroundStyle(Color.rdlSolukIkincil)
            )
            .font(.inter(normalize(14), weight: .semibold))
            .foregroundStyle(Color.rdlMetin)
        }
        .padding(.leading, normalizeWidth(16))
        .padding(.vertical, normalizeWidth(12))
        .background(Color.rdlKart)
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
