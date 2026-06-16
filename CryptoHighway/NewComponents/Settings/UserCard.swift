//
//  UserCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 9.03.2026.
//

import SwiftUI

struct UserCard: View {
    var imageName: String
    var name: String
    var username: String
    var body: some View {
        HStack{
            Avatar(imageName: imageName, frame: normalizeWidth(40))
            
            VStack(alignment: .leading) {
                HStack (spacing: normalizeWidth(4)) {
                    Text(name)
                        .font(.inter(normalize(16), weight: .semibold))
                        .foregroundStyle(.colorTextDark)
                    
                    Image("check-badge")
                        .resizable()
                        .renderingMode(.template)
                        .foregroundStyle(.brand)
                        .frame(width: normalizeWidth(12), height: normalizeWidth(12))
                }
                
                Text("@\(username.replacingOccurrences(of: "@", with: ""))")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
            }
            
            Spacer()
            
            Button {
                //
                hapticFeedback()
            } label: {
                Image("PlusCircle")
                    .resizable()
                    .frame(width: normalizeWidth(24), height: normalizeWidth(24))
            }

        }
        .padding(.vertical, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(16))
        .background(.colorBlack.opacity(0.2))
        .clipShape(RoundedRectangle(cornerRadius: normalize(24)))
    }
}
