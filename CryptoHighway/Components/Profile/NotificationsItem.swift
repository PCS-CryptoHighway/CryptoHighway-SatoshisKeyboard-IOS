//
//  NotificationsItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.11.2025.
//

import SwiftUI

struct NotificationsItem: View {
    var imageName: String = "cryptogamesfill"
    var notificationName: String = "System"
    var title: String = "Title"
    var description: String =
        "Lorem ipsum dolor sit amet, consectetur adipiscing elit."
    var isDetail: Bool = false
    private var truncatedDescription: String {
        let words = description.split(separator: " ")
        guard words.count > 5 else { return description }
        return words.prefix(5).joined(separator: " ") + "..."
    }

    var body: some View {
        HStack {
            Image(imageName)
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(20), height: normalizeHeight(22))
                .foregroundStyle(.colorTextMutedDark2)

            Text(notificationName)
                .font(.dmSans(normalize(14), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .frame(width: normalizeWidth(90), alignment: .leading)

            VStack(alignment: .leading) {
                Text(title)
                    .font(.dmSans(normalize(10), weight: .bold))
                    .foregroundStyle(.colorTextDark)

                Text(isDetail ? description : truncatedDescription)
                    .font(.dmSans(normalize(10), weight: .regular))
                    .foregroundStyle(.colorTextDark)
            }

            Spacer()
        }
        .padding(.horizontal, normalizeWidth(26))
    }
}

#Preview {
    ZStack {
        Color.colorBackgroundDark
            .ignoresSafeArea()
        VStack(spacing: normalize(8)){
            NotificationsItem(imageName: "Storefront", notificationName: "MarketPlace", title: "Item", description: "There is a sale on this item")
            
            NotificationsItem(imageName: "Users", notificationName: "Friends", title: "Friends", description: "@yusufsonmez have added you as a friend")
            NotificationsItem(imageName: "Users", notificationName: "Friends", title: "Friends", description: "@yusufsonmez have added you as a friend")
        }
      
    }
}
