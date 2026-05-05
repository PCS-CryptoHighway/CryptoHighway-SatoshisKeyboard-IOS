import SwiftUI

struct LeaderBoardListView: View {
    @EnvironmentObject var leaderBoardVM: LeaderBoardViewModel
    @EnvironmentObject var router: MainFlowRouter
    let module: LBModule

    private func formatScore(_ scoreText: String) -> String {
        switch module {
        case .market:
            return formatMarketScore(scoreText)
        case .lfa, .streak, .dailyChallenge, .achievements, .wallet:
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

            ZStack {
                if leaderBoardVM.items.isEmpty && !leaderBoardVM.isLoadingMore {
                    leaderboardEmptyState
                } else {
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

    // Plan §29 launch-day fresh-server scenario: leaderboard tablosu boş
    // başlar (henüz hiç user oynamadı). Silent blank ScrollView yerine
    // friendly açıklama + ana gameplay'e CTA. New user için non-dead-end.
    private var leaderboardEmptyState: some View {
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: normalize(36), weight: .light))
                .foregroundStyle(.colorTextDark.opacity(0.35))

            Text("No rankings yet")
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.75))

            Text(emptyStateMessage)
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.5))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(28))

            Button {
                hapticFeedback()
                // Plan §51 — Plan §44 defect fix. BottomTab.lfa tab bar'dan
                // kaldırıldı; LFAPlayView push destination olarak kayıtlı.
                router.pushLFA()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "scope")
                        .font(.system(size: normalize(11), weight: .semibold))
                    Text("Play Laser Focus Again")
                        .font(.inter(normalize(11), weight: .black))
                        .tracking(1)
                }
                .foregroundStyle(.colorBackgroundDark)
                .padding(.horizontal, normalizeWidth(14))
                .padding(.vertical, normalizeHeight(8))
                .background(
                    Capsule().fill(Color(hex: "2DD4A8"))
                )
            }
            .buttonStyle(LFAPressStyle())
            .padding(.top, normalizeHeight(2))
        }
        .padding(.vertical, normalizeHeight(40))
        .frame(maxWidth: .infinity)
    }

    private var emptyStateMessage: String {
        switch module {
        case .lfa:
            return "Be the first Operator on the board. One Omegatsu lands you here."
        case .market:
            return "Trading rankings update once players close positions."
        case .streak:
            return "Streak rankings unlock as players keep daily activity going."
        case .dailyChallenge:
            return "Daily Challenge rankings appear after players complete missions."
        case .achievements:
            return "Achievement rankings build up as players unlock milestones."
        case .wallet:
            return "Wealth rankings update once players accumulate balances."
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
