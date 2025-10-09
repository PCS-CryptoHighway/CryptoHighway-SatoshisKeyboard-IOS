//
//  RankUserScore.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 9.10.2025.
//

import SwiftUI

struct RankUserScore: View {
    var rank: String = "1"
    var username: String = "The Reader"
    var score: String = "120,2500"
    var body: some View {
        HStack{
            ZStack{
                Image("LeaderRank")
                Text(rank)
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
            }
            
            Spacer()
            
            Avatar(imageName: "human_1", width: normalizeWidth(14), height: normalizeWidth(14))
            Text(username)
                .font(.dmSans(normalize(14), weight: .regular))
                .foregroundStyle(.colorTextDark)
            
            Spacer()
            
            Text(score)
                .font(.dmSans(normalize(14), weight: .regular))
                .foregroundStyle(.colorTextDark)
        }
        .padding(.top, normalizeHeight(16))
        .padding(.leading, normalizeWidth(26))
        .padding(.trailing, normalizeWidth(11))

    }
}

#Preview {
    RankUserScore()
}
