//
//  CreateStoreItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 6.10.2025.
//

import SwiftUI

struct CreateStoreItem: View {
    @EnvironmentObject var userVM: UserViewModel
    var onSelect: (UserItem) -> Void = { _ in }
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        ZStack{
            Color.colorSurfaceDark
                .ignoresSafeArea()
            
            VStack{
                
                Text("Inventory")
                    .font(.dmSans(normalize(16), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(30))
                    .padding(.bottom, normalizeHeight(10))
                    .overlay(alignment: .bottom){
                        RoundedRectangle(cornerRadius: 100)
                            .frame(width: normalizeWidth(120), height: normalizeHeight(1))
                            .foregroundStyle(.colorPrimary1)
                    }
                
                if userVM.isLoading{
                    ProgressView().tint(.colorPrimary1)
                        .padding(.top, normalizeHeight(10))
                }else if userVM.userItems.isEmpty{
                    Text("No Items Yet!")
                        .font(.dmSans(normalize(14), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .padding(.top, normalizeHeight(10))
                }else{
                    ScrollView{
                        LazyVStack(spacing: normalizeHeight(8)){
                            ForEach(userVM.userItems.filter{$0.availableQuantity > 0}){item in
                                InventoryPageItem(imageName: item.imageUrl, quantity: item.quantity, title: item.name, description: item.description)
                                    .onTapGesture {
                                        onSelect(item)
                                        dismiss()
                                    }
                            }
                        }
                    }
                    .padding(.top, normalizeHeight(32))
                }
                
                Spacer()
            }
        }
        .presentationDetents([.height(normalizeHeight(624))])
        .onAppear {
            DispatchQueue.main.async{
                userVM.getUserItems()
            }
        }
    }
}
