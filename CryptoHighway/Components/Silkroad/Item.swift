//
//  Item.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct Item: View {
    let item: StoreItem
    var ownerItem: Bool = false
    var body: some View {
        ZStack(alignment: .leading) {
            
            HStack(spacing: normalizeWidth(12)) {
                // Thumbnail (prefers `thumbnail`, falls back to `imageUrl`)
                if !item.imageUrl.isEmpty, let url = URL(string: item.imageUrl) {
                    AsyncImage(url: url) { image in
                        image.resizable().scaledToFill()
                    } placeholder: {
                        Color.colorSurfaceDark
                    }
                    .frame(width: normalizeWidth(32), height: normalizeHeight(32))
                    .clipShape(RoundedRectangle(cornerRadius: normalize(6)))
                } else {
                    Image(systemName: "photo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: normalizeWidth(32), height: normalizeHeight(32))
                        .foregroundStyle(.colorTextMutedDark)
                }
                
                Text("\(item.quantity)")
                    .font(.dmSans(normalize(16), weight: .medium))
                    .foregroundStyle(.colorTextDark)
                    .background{
                        Circle()
                            .frame(width: normalizeWidth(30), height: normalizeWidth(30))
                            .foregroundStyle(.colorTextMutedDark2)
                    }
                    .padding(.leading, normalizeWidth(16))
                
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    Text(item.name)
                        .font(.dmSans(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                        .lineLimit(1)
                    
                    Text(item.description)
                        .font(.dmSans(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextMutedDark2)
                        .lineLimit(1)
                }
                .padding(.leading, normalizeWidth(8))
                
                Spacer()
                
                HStack(spacing: normalizeHeight(2)) {
                    Text("\(formatToShortNumber(item.price)) " + "\(item.currency)")
                        .font(.dmSans(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark)
                }
            }
            .padding(.vertical, normalizeHeight(10))
            .padding(.horizontal, normalizeWidth(14))
            .background(Color.colorSurfaceDark)
            .clipShape(RoundedRectangle(cornerRadius: normalize(4)))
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
            description: "A legendary weapon forged in the ancient Silkroad.",
            imageUrl: "https://images.unsplash.com/photo-1522312346375-d1a52e2b99b3",
            note: ""
        )
    }
}

#Preview("Item Preview – Dark Mode") {
   @Previewable @State var ownerItem: Bool = false
    ZStack {
        Color.colorBackgroundDark.ignoresSafeArea()
        Item(item: .preview, ownerItem: ownerItem)
            .padding()
            .onTapGesture {
                ownerItem.toggle()
            }
    }
}

#endif
