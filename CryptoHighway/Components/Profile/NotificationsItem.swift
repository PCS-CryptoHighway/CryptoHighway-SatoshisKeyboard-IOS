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
    var sentAt: String = ""
    // FIX (audit LOW): "Title" / "Lorem ipsum" placeholder default'ları "" yapıldı — eksik
    // bildirim verisinde profesyonel olmayan placeholder yerine boş gösterilir.
    var title: String = ""
    var description: String = ""
    var isDetail: Bool = false

    private var truncatedDescription: String {
        let words = description.split(separator: " ")
        guard words.count > 5 else { return description }
        return words.prefix(5).joined(separator: " ") + "..."
    }

    private var formattedSentAt: String {
        guard !sentAt.isEmpty else { return "" }
        let parser = ISO8601DateFormatter()
        parser.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        var date = parser.date(from: sentAt)
        if date == nil {
            parser.formatOptions = [.withInternetDateTime]
            date = parser.date(from: sentAt)
        }
        guard let date else { return sentAt }
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMMM yyyy, HH:mm"
        formatter.locale = Locale(identifier: LanguageManager.shared.currentLanguage)
        return formatter.string(from: date)
    }

    var body: some View {
        HStack (alignment: .top, spacing: normalizeWidth(16)){
            Image(imageName)
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(20), height: normalizeWidth(20))
                .padding(normalize(8))
                .background(
                    Circle()
                        .foregroundStyle(Color.rdlVurgu.opacity(0.1))
                )
                .foregroundStyle(Color.rdlVurgu)

            VStack(alignment: .leading) {
                Text(title)
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
                
                Text("\(notificationName) · \(formattedSentAt)")
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))

                Text(isDetail ? description : truncatedDescription)
                    .font(.inter(normalize(13), weight: .regular))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.top, normalizeHeight(12))
            }
            .padding(.bottom, normalizeHeight(12))
            .overlay(alignment: .bottom) {
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(Color.rdlMetin.opacity(0.1))
            }

            Spacer()
        }
    }
}

#Preview {
    ZStack {
        Color.rdlZemin
            .ignoresSafeArea()
        VStack(spacing: normalizeHeight(12)){
            NotificationsItem(imageName: "Storefront", notificationName: "MarketPlace", title: "Item", description: "There is a sale on this item")
            
            NotificationsItem(imageName: "Users", notificationName: "Friends", title: "Friends", description: "@yusufsonmez have added you as a friend")
            NotificationsItem(imageName: "Users", notificationName: "Friends", title: "Friends", description: "@yusufsonmez have added you as a friend")
        }
        .padding(.horizontal, normalizeWidth(16))
      
    }
}
