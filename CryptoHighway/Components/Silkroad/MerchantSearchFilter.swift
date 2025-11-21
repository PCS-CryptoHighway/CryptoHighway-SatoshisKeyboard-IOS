//
//  MerchantSearchFilter.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct MerchantSearchFilter: View {
    @Binding var selectedSearchIndex: Int
    @Binding var sort: String
    @Binding var showSearch: Bool
    @Binding var searchText: String
    @FocusState.Binding var isFocused: Bool
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false){
            HStack(spacing: normalizeWidth(4)) {
                if showSearch{
                    HStack(spacing: normalizeWidth(8)){
                        
                        Button {
                            withAnimation {
                                showSearch = false
                                isFocused = false
                            }
                        } label: {
                            Image("MagnifyingGlass")
                                .resizable()
                                .renderingMode(.template)
                                .frame(width: normalizeWidth(20), height: normalizeWidth(20))
                                .foregroundStyle(.colorTextMutedDark)
                        }
                        
                        TextField(
                            "",
                            text: $searchText,
                            prompt: Text("Search...")
                                .foregroundStyle(.colorTextMutedDark)
                        )
                        .font(.dmSans(normalize(14), weight: .regular))
                        .foregroundStyle(.colorTextDark)
                        .focused($isFocused)
                    }
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(2))
                    .frame(width: normalizeWidth(330))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(6))
                            .foregroundStyle(.colorSurfaceDark)
                    )
                }else{
                    ForEach(0..<4) { i in
                        let titles = ["All", "MineRift", "FightArena", "MergeFall"]
                        Button(action: {
                            selectedSearchIndex = i
                        }) {
                            ZStack{
                                RoundedRectangle(cornerRadius: normalize(4))
                                    .frame(width: normalizeWidth(72), height: normalizeHeight(24))
                                    .foregroundStyle(.colorSurfaceDark)
                                
                                Text(LocalizedStringKey(titles[i]))
                                    .font(.dmSans(normalize(12), weight: selectedSearchIndex == i ? .bold : .regular))
                                    .foregroundStyle(.colorTextDark)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                
                if !showSearch{
                    Button {
                        withAnimation {
                            showSearch = true
                            isFocused = true
                        }
                    } label: {
                        Image("MagnifyingGlass")
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: normalizeWidth(22), height: normalizeWidth(22))
                            .foregroundStyle(.colorTextDark)
                            .padding(.leading, normalizeWidth(2))
                    }
                }
             
                
                Button {
                    if sort == "asc"{
                        sort = "desc"
                    }else{
                        sort = "asc"
                    }
                } label: {
                    Image(sort == "asc" ? "ArrowsDownUp" : "ArrowsDownUp2")
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                        .foregroundStyle(.colorTextDark)
                        .padding(.leading, normalizeWidth(6))
                }
            }
        }
    }
}

