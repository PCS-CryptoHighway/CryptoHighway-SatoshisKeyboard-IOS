//
//  RankUserScore.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 9.10.2025.
//

import SwiftUI

struct RankUserScore: View {
    var rank: Int = 1
    var username: String = "The Reader"
    var avatarUrl: String = "human_1"
    var score: String = "120,2500"

    private var rankImageName: String {
        switch rank {
        case 1: return "gold_rank"
        case 2: return "silver_rank"
        case 3: return "bronz_rank"
        default: return "default_rank"
        }
    }

    var body: some View {
        HStack {
            ZStack {
                Image(rankImageName)
                Text("\(rank)")
                    .font(.dmSans(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.7))
            }

            Avatar(imageName: avatarUrl, frame: 30, showBadge: false)
                .padding(.leading, normalizeWidth(70))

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
    ZStack {
        Color.colorBackgroundDark
            .ignoresSafeArea()
        VStack {
            RankUserScore()
            RankUserScore(username: "Sefades")
            RankUserScore(username: "benim")
        }
    }
}
