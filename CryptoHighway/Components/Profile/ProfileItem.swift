//
//  ProfileItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 1.10.2025.
//

import SwiftUI

struct ProfileItem: View {
    @StateObject var vm = StoreItemsViewModel()
    @StateObject var userViewModel = UserViewModel()
    enum Section { case wallet, tradeAsk, inventory, none }

    var itemImageName: String = "Link"
    var itemTitle: String = "Connect Wallet"
    var buttonVisible: Bool = true
    var color: Color = .colorPrimary1
    var onAttach: () -> Void = {}
    @Binding var isExpanded: Bool
    @Binding var section: Section
    @Binding var imageSelectionNumber: Int
    let imageSelection: [String] = ["CaretDownFill", "cryptohighway"]
    var onTapAction: () -> Void = {}

    var body: some View {
        VStack {
            Button {
                onTapAction()
            } label: {
                HStack {
                    Image(itemImageName)
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                        .foregroundStyle(.colorTextMutedDark2)

                    Text(itemTitle)
                        .font(.dmSans(normalize(16), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                    if buttonVisible {
                        Button(action: onAttach) {
                            Text("Attach")
                                .font(.dmSans(normalize(12), weight: .bold))
                                .foregroundStyle(.colorBackgroundDark)
                                .padding(.vertical, normalizeHeight(2))
                                .padding(.horizontal, normalizeWidth(10))
                                .background(
                                    RoundedRectangle(cornerRadius: normalize(8))
                                        .foregroundStyle(color)
                                )
                        }
                    }

                    Button {
                        isExpanded.toggle()
                    } label: {
                        Image(isExpanded ? "CaretUp" : "CaretDown")
                            .resizable()
                            .renderingMode(.template)
                            .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                            .foregroundStyle(.colorTextMutedDark2)
                    }
                }
                .padding(.horizontal, normalizeWidth(26))
                .padding(.vertical, normalizeHeight(6))
               
            }

            if isExpanded {
                switch section {
                case .wallet:
                    ConnectButton(color: color) {
                        //MARK: Connect Action
                    }
                    .padding(.horizontal, normalizeWidth(10))
                    .padding(.bottom, normalizeWidth(10))

                case .tradeAsk:
                    UnderlineSegmentedImagePicker(
                        selection: $imageSelectionNumber,
                        items: imageSelection
                    )
                    if imageSelectionNumber == 0 {
                        if vm.isLoading {
                            ProgressView().tint(.colorPrimary2)
                                .padding(.top, normalizeHeight(12))
                        }else if vm.bidStoreItems.isEmpty{
                            Text("No Trade Yet!")
                                .font(.dmSans(normalize(12), weight: .regular))
                                .foregroundStyle(.colorTextMutedDark2)
                                .padding(.top, normalizeHeight(12))
                        }else{
                            ScrollView{
                                LazyVStack(spacing: normalizeHeight(8)){
                                    ForEach(vm.bidStoreItems.prefix(3)){ bid in
                                        TradeAskItem(value: bid.bid + bid.currency + "/" + bid.storeItemPrice + bid.storeItemCurrency)
                                    }
                                }
                            }
                        }
                    }else{
                        Text("CryptoHighway Trades")
                            .font(.dmSans(normalize(14), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                            .padding(.top, normalizeHeight(12))
                    }
                    UnderlineButton(text: "See all")

                case .inventory:
                    if userViewModel.isLoading {
                        ProgressView().tint(.colorPrimary2)
                            .padding(.top, normalizeHeight(12))
                    }else if userViewModel.userItems.isEmpty{
                        Text("No Trade Yet!")
                            .font(.dmSans(normalize(12), weight: .regular))
                            .foregroundStyle(.colorTextMutedDark2)
                            .padding(.top, normalizeHeight(12))
                    }else{
                        ScrollView{
                            LazyVStack(spacing: normalizeHeight(8)){
                                ForEach(userViewModel.userItems.prefix(3)){ item in
                                    InventoryItem(imageName: item.imageUrl, title: item.name, description: item.description)
                                }
                            }
                        }
                    }
                    UnderlineButton(text: "See all")

                case .none:
                    EmptyView()
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: normalize(6))
                .foregroundStyle(.colorSurfaceDark2)
                .padding(.horizontal, normalizeWidth(16))
        )
        .task {
            vm.getUserStoreBids()
            userViewModel.getUserItems()
        }
    }
}
