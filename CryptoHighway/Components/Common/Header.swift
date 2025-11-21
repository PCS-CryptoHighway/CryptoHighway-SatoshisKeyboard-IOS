//
//  Header.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct Header: View {
    var pageName: String
    var avatarTapGesture: () -> Void = {}
    var body: some View {
        VStack{
            HStack{
                Text(LocalizedStringKey(pageName))
                    .font(.dmSans(normalize(22), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Spacer()
                
               Avatar(imageName: "human_1", width: 24, height: 24)
                    .onTapGesture {
                        avatarTapGesture()
                    }
            }
            .padding(.horizontal, normalizeWidth(16))
            Rectangle()
                .frame(height: normalizeHeight(1))
                .foregroundStyle(.colorBorder)
        }
        .padding(.top, normalizeHeight(12))
    }
}
