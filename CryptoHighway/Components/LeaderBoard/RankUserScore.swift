//
//  RankUserScore.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 9.10.2025.
//

import SwiftUI

struct RankUserScore: View {
    var rank: Int = 1
    var name: String? = nil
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
                    .resizable()
                    .frame(width: normalizeWidth(28), height: normalizeWidth(28))
                if rankImageName == "default_rank" {
                    Text("\(rank)")
                        .font(.dmSans(normalize(14), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.7))
                }
            }

            Avatar(imageName: avatarUrl, frame: 30, showBadge: false)
                .padding(.leading, normalizeWidth(20))

            VStack(alignment: .leading) {
                Text(name ?? username)
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                    .lineLimit(1)
                Text(username)
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .lineLimit(1)
            }
            .padding(.leading, normalizeWidth(12))

            Spacer()

            Text(score)
                .font(.inter(normalize(15), weight: .semibold))
                .foregroundStyle(.brand)
        }
        .padding(.top, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(16))
        .padding(.bottom, normalizeHeight(12))
        .overlay(alignment: .bottom) {
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.colorTextDark.opacity(0.1))
                .padding(.horizontal, normalizeWidth(16))
        }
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
