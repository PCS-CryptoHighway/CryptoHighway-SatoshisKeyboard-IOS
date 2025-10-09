//
//  Trade.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct Trade: View {
    @EnvironmentObject private var router: MainFlowRouter
    @StateObject var vm = StoreItemsViewModel()
    @State private var selection: Int = 0
    let items = ["CaretDownFill", "cryptohighway"]
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack(spacing: 0){
                    Header(pageName: "Trade") {
                        router.pop()
                    }
                    
                    ScoreHeading()
                    
                    Button {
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
                    
                    
                    UnderlineSegmentedImagePicker(
                        selection: $selection,
                        items: items,
                        color: selection == 0 ? .colorPrimary1 : .colorPrimary2,
                        width: 64
                    )
                    .padding(.top, normalizeHeight(10))
                    
                    if selection == 0{
                        if vm.isLoading{
                            ProgressView().tint(.colorPrimary2)
                        }else if vm.bidStoreItems.isEmpty{
                            Text("No Trade Yet!")
                                .font(.dmSans(normalize(14), weight: .regular))
                                .foregroundStyle(.colorTextMutedDark2)
                                .padding(.top, normalizeHeight(24))
                        }else{
                            ScrollView{
                                LazyVStack(spacing: normalizeHeight(8)){
                                    ForEach(vm.bidStoreItems){ bid in
                                        TradeItem(tradeText: bid.bid + bid.currency + "/" + bid.storeItemPrice + bid.storeItemCurrency)
                                    }
                                }
                            }
                            .padding(.top, normalizeHeight(16))
                        }

                    }
                    else{
                        Text("CryptoHighway Trades")
                            .font(.dmSans(normalize(14), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                            .padding(.top, normalizeHeight(24))
                    }
                    
                    Spacer()
                }
            }
            .task {
                vm.getUserStoreBids()
            }
            .refreshable {
                vm.getUserStoreBids()
            }
        }
    }
}

#Preview {
    Trade()
}
