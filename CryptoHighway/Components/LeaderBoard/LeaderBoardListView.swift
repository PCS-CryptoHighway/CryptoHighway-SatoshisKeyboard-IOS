import SwiftUI

struct LeaderBoardListView: View {
    @EnvironmentObject var leaderBoardVM: LeaderBoardViewModel
    let module: LBModule

    private func formatScore(_ scoreText: String) -> String {
        switch module {
        case .market, .cryptoMarket:
            return formatMarketScore(scoreText)
        case .mineRift:
            return formatMineriftScore(scoreText)
        default:
            return formatToShortNumber(scoreText)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Rank").font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
                
                Text("Username").font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
                    .padding(.leading, normalizeWidth(44))
                Spacer()
                Text("Score").font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
            }
            .padding(.top, normalizeHeight(20))
            .padding(.bottom, normalizeHeight(10))
            .padding(.horizontal, normalizeWidth(36))

            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(
                        Array(leaderBoardVM.items.enumerated()),
                        id: \.element.id
                    ) { index, row in
                        let rank = index + 1
                        RankUserScore(
                            rank: rank,
                            name: row.name,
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
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .foregroundStyle(.colorBlack.opacity(0.2))
            )
            .padding(.bottom, normalizeHeight(35))
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    //MARK: Format Market Score
    func formatMarketScore(_ scoreText: String) -> String {
        let normalized = scoreText.replacingOccurrences(of: ",", with: ".")

        guard let value = Double(normalized) else {
            return scoreText
        }

        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        let text = formatter.string(from: NSNumber(value: value)) ?? normalized
        return text + "%"
    }

    //MARK: Format Minerift Score
    func formatMineriftScore(_ scoreText: String) -> String {
        guard let ms = Int(scoreText) else {
            return scoreText
        }

        return formatMillisAsStopwatch(ms)
    }

    //MARK: Format Millis As Stop Watch
    func formatMillisAsStopwatch(_ millis: Int) -> String {
        let totalSeconds = millis / 1000
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60

        let centiseconds = (millis % 1000) / 10

        return String(format: "%02d:%02d:%02d", minutes, seconds, centiseconds)
    }
}
