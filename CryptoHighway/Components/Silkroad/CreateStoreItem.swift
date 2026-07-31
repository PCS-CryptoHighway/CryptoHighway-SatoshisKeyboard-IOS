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
                    // Tasarlanmış loading — çıplak spinner yerine satır-şekilli
                    // skeleton (SelectPairSheet iskelet grameri; yalnız loading
                    // ömrü kadar yaşar, repeatForever eklenmez).
                    VStack(spacing: normalizeHeight(8)) {
                        ForEach(0..<4, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: normalize(10))
                                .fill(Color.colorSurfaceDark3.opacity(0.6))
                                .frame(height: normalizeHeight(56))
                                .shimmering(active: true)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(32))
                }else if userVM.userItems.isEmpty{
                    ZStack{
                        
                        Image("openPackage")
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: normalizeWidth(172), height: normalizeWidth(172))
                            .foregroundStyle(.colorSurfaceDark3)
                        
                        VStack(spacing: normalizeHeight(30)) {
                            Text("No items in your\n inventory!")
                                .multilineTextAlignment(.center)
                                .font(.dmSans(normalize(24), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                                .padding(.top, normalizeHeight(10))
                            
                            Text("No items yet.\n Explore the market to start trading.")
                                .multilineTextAlignment(.center)
                                .font(.dmSans(normalize(12), weight: .regular))
                                .foregroundStyle(.colorTextDark)
                                .padding(.top, normalizeHeight(10))
                        }
                    }
                    .padding(.top, normalizeHeight(17))
               
                }else{
                    ScrollView{
                        LazyVStack(spacing: normalizeHeight(8)){
                            ForEach(userVM.userItems.filter{$0.availableQuantity > 0 && $0.itemCode != "GOLD"}){item in
                                InventoryPageItem(imageName: item.imageUrl, quantity: item.quantity, title: item.name, description: item.description, itemCode: item.itemCode)
                                    .onTapGesture {
                                        onSelect(item)
                                        dismiss()
                                    }
                            }
                        }
                    }
                    .padding(.top, normalizeHeight(32))
                    .refreshable {
                        userVM.getUserItems(forceRefresh: true)
                    }
                }
                
                Spacer()
            }
        }
        .presentationDetents([.height(normalizeHeight(624))])
        .presentationDragIndicator(.visible)
        .onAppear {
            DispatchQueue.main.async{
                userVM.getUserItems(forceRefresh: true)
            }
        }
    }
}

#Preview{
    @Previewable @State var show = true
    ZStack{
        Color.colorBackgroundDark.ignoresSafeArea()
    }
    .sheet(isPresented: $show) {
        CreateStoreItem()
            .environmentObject(UserViewModel())
    }
   
}
