//
//  FriendsItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 21.10.2025.
//

import SwiftUI

struct FriendsItem: View {
    var username: String
    var body: some View {
        
        HStack(spacing: normalizeWidth(4)){
            Image("human_1")
                .resizable()
                .frame(width: normalizeWidth(32), height: normalizeWidth(32))
            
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
