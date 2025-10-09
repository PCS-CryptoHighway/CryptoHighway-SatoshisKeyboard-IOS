//
//  MerchantSearch.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct MerchantSearch: View {
    @Binding var searchText: String
    @Binding var sort: String
    var body: some View {
        HStack{
            HStack(spacing: normalizeWidth(8)){
                Image("MagnifyingGlass")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(20), height: normalizeWidth(20))
                    .foregroundStyle(.colorTextMutedDark)
                
                TextField(
                    "",
                    text: $searchText,
                    prompt: Text("Search...")
                        .foregroundStyle(.colorTextMutedDark)
                )
                .font(.dmSans(normalize(14), weight: .regular))
                .foregroundStyle(.colorTextDark)
          
                Image("Funnel")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(20), height: normalizeWidth(20))
                    .foregroundStyle(.colorTextMutedDark)
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(8))
            .frame(width: normalizeWidth(315))
            .background(
                RoundedRectangle(cornerRadius: normalize(6))
                    .foregroundStyle(.colorSurfaceDark)
            )
            
            Button {
                if sort == "asc"{
                    sort = "desc"
                }else{
                    sort = "asc"
                }
            } label: {
                Image("ArrowsDownUp")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                    .foregroundStyle(.colorTextMutedDark)
                    .padding(.leading, normalizeWidth(14))
            }
        }
    }
}
