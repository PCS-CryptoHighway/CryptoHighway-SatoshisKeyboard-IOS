//
//  FriendsItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 21.10.2025.
//

import SwiftUI

struct FriendsItem: View {
    var username: String
    var avatarUrl: String = ""
    var body: some View {

        HStack(spacing: normalizeWidth(4)){
            // FIX (audit LOW): her arkadaş için hardcoded "human_1" yerine gerçek avatar.
            // Avatar component URL'i render eder, boş/hata durumunda human_1'e düşer.
            Avatar(imageName: avatarUrl, frame: normalizeWidth(32))

            Text("@\(username.replacingOccurrences(of: "@", with: ""))")
                .font(.dmSans(normalize(14), weight: .medium))
                .foregroundStyle(.colorTextDark)
            Spacer()
        }
        .padding(.leading, normalizeWidth(26))
        
    }
}

//#Preview {
//    FriendsItem()
//        .preferredColorScheme(.dark)
//}
