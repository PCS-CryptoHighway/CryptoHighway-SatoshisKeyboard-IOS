import SwiftUI

struct LeaderBoardListView: View {
    @EnvironmentObject var leaderBoardVM: LeaderBoardViewModel

    private func formatScore(_ scoreText: String) -> String {
        let normalized = scoreText.replacingOccurrences(of: ",", with: ".")
        if let d = Double(normalized) {
            let f = NumberFormatter()
            f.numberStyle = .decimal
            f.maximumFractionDigits = 0
            return f.string(from: NSNumber(value: d)) ?? scoreText
        }
        return scoreText
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Rank").font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark)
                Spacer()
                Text("Username").font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark)
                Spacer()
                Text("Score").font(.dmSans(normalize(14), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark)
            }
            .padding(.top, normalizeHeight(20))
            .padding(.bottom, normalizeHeight(10))
            .padding(.leading, normalizeWidth(40))
            .padding(.trailing, normalizeWidth(35))

            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(
                        Array(leaderBoardVM.items.enumerated()),
                        id: \.element.id
                    ) { index, row in
                        let rank = index + 1
                        RankUserScore(
                            rank: rank,
                            username: row.username,
                            avatarUrl: row.avatarUrl,
                            score: formatScore(row.score)
                        )
                        .onAppear {
                            if index == leaderBoardVM.items.count - 1 {
                                leaderBoardVM.loadMore()
                            }
                        }
                    }

                    if leaderBoardVM.isLoadingMore {
                        ProgressView().padding()
                    }
                }
            }
            .background(Color.colorSurfaceDark2)
            .padding(.bottom, normalizeHeight(35))
            .padding(.horizontal, normalizeWidth(16))
        }
    }
}
