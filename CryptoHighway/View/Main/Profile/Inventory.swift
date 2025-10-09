//
//  Inventory.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct Inventory: View {
    @EnvironmentObject private var router: MainFlowRouter
    @StateObject var vm = UserViewModel()
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack(spacing: 0){
                    Header(pageName: "Inventory") {
                        router.pop()
                    }
                    
                    ScoreHeading()
                    
                    Button {
                        //MARK: Navigate to Profile
                        router.pop()
                    } label: {
                        HStack {
                            Image("ArrowLeft")
                                .resizable()
                                .renderingMode(.template)
                                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                                .foregroundStyle(.colorTextDark)
                            Spacer()
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(16))
                        
                    }
                    
                    if vm.isLoading{
                        ProgressView().tint(.colorPrimary2)
                    }else if vm.userItems.isEmpty{
                        Text("No Items Yet")
                            .font(.dmSans(normalize(14), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                    }else{
                        ScrollView{
                            LazyVStack(spacing: normalizeHeight(8)) {
                                ForEach(vm.userItems){ item in
                                    InventoryPageItem(imageName: item.imageUrl, title: item.name, description: item.description)
                                }
                            }
                        }
                        .padding(.top, normalizeHeight(16))
                    }
                    
                    
                    Spacer()
                }
            }
            .task {
                vm.getUserItems()
            }
        }
    }
}

#Preview {
    Inventory()
}
