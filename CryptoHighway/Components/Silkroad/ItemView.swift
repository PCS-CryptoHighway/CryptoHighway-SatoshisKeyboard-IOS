//
//  Item.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI
import Kingfisher

struct ItemView: View {
    let item: StoreItem
    var ownerItem: Bool = false
    var body: some View {
        ZStack(alignment: .leading) {
            
            HStack(spacing: normalizeWidth(12)) {
                // Thumbnail (prefers `thumbnail`, falls back to `imageUrl`)
                KFImage(URL(string: item.imageUrl))
                    .placeholder {
                        ProgressView()
                            .frame(width: normalizeWidth(32), height: normalizeHeight(32))
                    }
                    .onFailure { _ in
                        // Hata durumunda
                    }
                    .cacheMemoryOnly()
                    .fade(duration: 0.25)
                    .resizable()
                    .scaledToFill()
                    .frame(width: normalizeWidth(32), height: normalizeHeight(32))
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    Text("\(item.name) x\(item.quantity)")
                        .font(.inter(normalize(15), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                        .lineLimit(1)
                    
                    Text(item.description)
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .lineLimit(1)
                }
                
                Spacer()
                
                HStack(spacing: normalizeHeight(2)) {
                    Text("\(formatToShortNumber(item.price)) " + "\(item.currency)")
                        .font(.inter(normalize(14), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                }
            }
            .padding(.vertical, normalizeHeight(14))
            .padding(.horizontal, normalizeWidth(16))
            .background(Color(hex: "031D2B"))
            .clipShape(RoundedRectangle(cornerRadius: normalize(14)))
            .overlay(alignment: .topLeading){
                if ownerItem{
                    ZStack {
                        Image("ownerRectangle")
                            .padding(.bottom, normalizeHeight(10))
                        Text("owner")
                            .font(.dmSans(normalize(8), weight: .semibold))
                            .foregroundStyle(.colorTextDark)
                            .rotationEffect(.degrees(-45))
                            .padding(.bottom, normalizeHeight(26))
                    }
                }
            }
        }
    }
}

#if DEBUG
import SwiftUI

extension StoreItem {
    static var preview: StoreItem {
        .init(
            id: "item-001",
            userItemId: "user-item-001",
            sellerId: "seller-001",
            currency: "USD",
            price: "1200",
            quantity: 1,
            createdAt: "2025-10-07T00:00:00Z",
            soldAt: nil,
            status: "active",
            itemId: "base-item-001",
            name: "Golden Dagger",
            description: "A legendary weapon forged in the ancient Terminal.",
            imageUrl: "https://images.unsplash.com/photo-1522312346375-d1a52e2b99b3",
            note: ""
        )
    }
}

#Preview("Item Preview – Dark Mode") {
   @Previewable @State var ownerItem: Bool = false
    ZStack {
        Color.colorBackgroundDark.ignoresSafeArea()
        ItemView(item: .preview, ownerItem: ownerItem)
            .padding()
            .onTapGesture {
                ownerItem.toggle()
            }
    }
}

#endif
