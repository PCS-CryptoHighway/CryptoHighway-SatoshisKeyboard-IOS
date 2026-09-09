//
//  ItemDetailView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.12.2025.
//

import SwiftUI
import Kingfisher

struct ItemDetailView: View {
    //MARK: - Properties
    // BuyItemModal'dan gelen veriler
    var imageUrl: String
    var itemCode: String? = nil
    var itemName: String
    var game: String
    var category: String
    var description: String
    
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var itemsVM: ItemsViewModel

    // MONEY IN — Caravan kimlik bağı: kuşanılan doktrin, item vitrinini
    // "House provisions" gibi çerçeveler (ItemView omurgası DNA'sı). Kuşanma
    // yoksa nötr (mevcut görünüm BİREBİR — sıfır ek iz). Statik, gate'siz.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var wornAccent: Color? { IdentitySet(rawValue: wornRaw)?.accent }

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorBackgroundDark
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                //MARK: - Custom Header
                HStack {
                    // his:[YOK]
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "arrow.left")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                            .foregroundStyle(.colorTextDark)
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                    
                    Spacer()
                    
                    Text("Item Details")
                        .font(.dmSans(normalize(16), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                    
                    Spacer()
                    
                    // Dengelemek için boş bir view
                    Color.clear.frame(width: normalizeWidth(24), height: normalizeWidth(24))
                }
                .padding(.horizontal, normalizeWidth(20))
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(20))
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(alignment: .center, spacing: 0) {
                        
                        //MARK: - Big Image
                        ZStack {
                            RoundedRectangle(cornerRadius: normalize(16))
                                .fill(Color.colorSurfaceDark)
                                .frame(height: normalizeHeight(300))
                            
                            ItemIcon(
                                itemCode: itemCode,
                                imageUrl: imageUrl,
                                contentMode: .fit
                            )
                            .frame(maxHeight: normalizeHeight(260))
                            .padding(normalize(20))
                        }
                        // Doktrin çerçevesi — yalnız kuşanılıyken (unworn → sıfır,
                        // birebir eski). ItemView omurgası ile aynı aksan dili.
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(16))
                                .strokeBorder((wornAccent ?? .clear).opacity(wornAccent != nil ? 0.22 : 0),
                                              lineWidth: wornAccent != nil ? 1 : 0)
                        )
                        .padding(.horizontal, normalizeWidth(16))
                        
                        //MARK: - Title & Price Section
                        HStack(alignment: .center) {
                            Text(itemName)
                                .font(.dmSans(normalize(24), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                                .multilineTextAlignment(.leading)
                            
                            Spacer()
                            
                            VStack(alignment: .trailing) {
                                Text(game)
                                    .font(.dmSans(normalize(18), weight: .bold))
                                    .foregroundStyle(.colorPrimary1)
                                
                                Text(category)
                                    .font(.dmSans(normalize(14), weight: .medium))
                                    .foregroundStyle(.colorTextMutedDark2)
                            }
                        }
                        .padding(.horizontal, normalizeWidth(24))
                        .padding(.top, normalizeHeight(32))
                        
                        //MARK: - Divider
                        Rectangle()
                            .fill(Color.colorTextMutedDark2.opacity(0.2))
                            .frame(height: 1)
                            .padding(.vertical, normalizeHeight(20))
                            .padding(.horizontal, normalizeWidth(24))
                        
                        //MARK: - Description Section
                        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                            Text("Description")
                                .font(.dmSans(normalize(16), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                            
                            Text(description)
                                .font(.dmSans(normalize(14), weight: .regular))
                                .foregroundStyle(.colorTextMutedDark2)
                                .lineSpacing(4)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, normalizeWidth(24))
                        .padding(.bottom, normalizeHeight(40))
                    }
                }
            }
        }
        .navigationBarHidden(true)
    }
}

// Preview için dummy data
#Preview {
    ItemDetailView(
        imageUrl: "https://via.placeholder.com/300",
        itemName: "Ancient Sword of Valor",
        game: "MineRift",
        category: "Controller",
        description: "This sword was forged in the fires of the old world. It grants the wielder immense power and agility in combat. Highly durable and sought after by collectors."
    )
    .environmentObject(ItemsViewModel())
}
