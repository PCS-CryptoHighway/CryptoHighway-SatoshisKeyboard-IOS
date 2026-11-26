//
//  SignalLeaderboardSheet.swift
//  CryptoHighway
//

import SwiftUI

struct SignalLeaderboardSheet: View {
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    // Ryu Etkisi — tahtada YALNIZ 'sen' kuşandığın doktrinin renginde yanar
    // ('bu benim, bu benim doktrinim'); diğer oyuncular nötr .brand kalır.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var selfAccent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? Color.rdlVurgu }

    @State private var selectedTab: LeaderboardTab = .streak

    enum LeaderboardTab: String, CaseIterable {
        // X276: sekme `rozet` rolüyle büyür. STREAK kanonik ad (KARAR 60 a, EN = TR) → `rawValue` kalır;
        // EXECUTIONS'ın TR karşılığı var (Onay 287 X298 (3c) «UYGULANAN») → tablodan.
        case streak = "STREAK"
        case execute = "EXECUTIONS"

        var baslik: String {
            switch self {
            case .streak:  return rawValue
            case .execute: return AppLocale.t("signal.leaderboard.tab.executions")
            }
        }
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Text(AppLocale.t("signal.leaderboard.title"))
                        .rdlYazi(.kartBasligi)
                        .foregroundStyle(Color.rdlMetin)
                    Spacer()
                    // his:[YOK] — sheet kapatma (xmark).
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: normalize(24)))
                            .foregroundStyle(Color.rdlSoluk)
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                }
                .padding(.horizontal, normalizeWidth(20))
                .padding(.top, normalizeHeight(20))
                .padding(.bottom, normalizeHeight(12))

                // Tab picker
                tabPicker
                    .padding(.horizontal, normalizeWidth(20))
                    .padding(.bottom, normalizeHeight(8))

                // Column headers
                columnHeaders
                    .padding(.horizontal, normalizeWidth(20))
                    .padding(.bottom, normalizeHeight(4))

                // List
                listContent

                // User rank pinned at bottom
                userRankFooter
            }
        }
        .onAppear {
            signalVM.fetchStreakLeaderboard()
            signalVM.fetchExecutionsLeaderboard()
        }
    }

    // MARK: - Tab Picker
    private var tabPicker: some View {
        HStack(spacing: 0) {
            ForEach(LeaderboardTab.allCases, id: \.self) { tab in
                Button {
                    SFXManager.shared.playEnhanced(.tab, haptic: .selectionChange)
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 0.2))) {
                        selectedTab = tab
                    }
                } label: {
                    Text(tab.baslik)
                        .rdlYazi(.rozet)
                        // #469: sekme adı küçülmez; iki sekme eşit en kalır, sığmazsa sözcük arasından alt satır.
                        .multilineTextAlignment(.center)
                        .skSatirSarar()
                        .foregroundStyle(selectedTab == tab ? Color.rdlMetin : Color.rdlMetin.opacity(0.4))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(8))
                        .background(
                            selectedTab == tab
                                ? Capsule().fill(Color.rdlMetin.opacity(0.1))
                                : Capsule().fill(.clear)
                        )
                }
                .buttonStyle(LFAPressStyle())   // 12.1 · merdiven
            }
        }
        .padding(normalizeWidth(4))
        .background(
            Capsule().fill(Color.rdlKart)
        )
    }

    // MARK: - Column Headers
    private var columnHeaders: some View {
        HStack {
            Text(AppLocale.t("Rank"))   // #475: uygulama dili (çıplak Text cihaz diline bakar)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
            Text(AppLocale.t("User"))   // #475
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .padding(.leading, normalizeWidth(40))
            Spacer()
            Text(AppLocale.t(selectedTab == .streak ? "signal.leaderboard.col.days" : "signal.leaderboard.col.count"))   // Onay 287 X298 (3a)(3b)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    // MARK: - List Content
    private var listContent: some View {
        Group {
            if signalVM.isLeaderboardLoading {
                Spacer()
                ProgressView()
                    .tint(Color.rdlMetin)
                Spacer()
            } else {
                let entries = currentEntries
                if entries.isEmpty {
                    Spacer()
                    Text(AppLocale.t("signal.leaderboard.empty"))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSolukIkincil)
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 0) {
                            ForEach(entries) { entry in
                                leaderboardRow(entry: entry)
                            }
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .foregroundStyle(Color.rdlKart)
                    )
                    .padding(.horizontal, normalizeWidth(16))
                }
            }
        }
    }

    // MARK: - Row
    private func leaderboardRow(entry: LeaderboardEntry) -> some View {
        let isCurrentUser = entry.userId == authVM.user?.id
        return HStack {
            // Rank
            ZStack {
                Image(rankImageName(for: entry.rank))
                    .resizable()
                    .frame(width: normalizeWidth(28), height: normalizeWidth(28))
                if entry.rank > 3 {
                    Text(verbatim: SKSayi.sayi(Double(entry.rank), hane: 0, dil: AppLocale.paraDili))
                        .rdlYazi(.satirMetni).bold()
                        .foregroundStyle(Color.rdlMetin.opacity(0.7))
                }
            }

            // Avatar
            Avatar(imageName: entry.avatarUrl ?? "", frame: 30, showBadge: false)
                .padding(.leading, normalizeWidth(12))

            // Username
            Text(entry.username)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlMetin)
                .lineLimit(1)
                .padding(.leading, normalizeWidth(8))

            Spacer()

            // Value
            // ZERO LAW (Doktrin 2. Kural) — Days/Count sütunu bir EFOR
            // sayacıdır; sıfır satır "0" değil kelime basar.
            Text(entry.value > 0 ? SKSayi.sayi(Double(entry.value), hane: 0, dil: AppLocale.paraDili) : ZeroLaw.notYet)
                .rdlYazi(.satirMetni).bold()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .foregroundStyle(isCurrentUser ? selfAccent : Color.rdlVurgu)
                .contentTransition(.numericText())
        }
        .padding(.vertical, normalizeHeight(12))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            isCurrentUser
                ? RoundedRectangle(cornerRadius: normalize(8)).fill(selfAccent.opacity(0.15))
                : RoundedRectangle(cornerRadius: normalize(8)).fill(.clear)
        )
        .overlay(alignment: .bottom) {
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(Color.rdlMetin.opacity(0.06))
                .padding(.horizontal, normalizeWidth(16))
        }
    }

    // MARK: - User Rank Footer
    @ViewBuilder
    private var userRankFooter: some View {
        let leaderboard = selectedTab == .streak ? signalVM.streakLeaderboard : signalVM.executionsLeaderboard
        if let userRank = leaderboard?.userRank {
            let isInTop50 = leaderboard?.data.contains(where: { $0.userId == userRank.userId }) ?? false
            if !isInTop50 {
                VStack(spacing: 0) {
                    Rectangle()
                        .frame(height: 1)
                        .foregroundStyle(Color.rdlMetin.opacity(0.1))

                    HStack(spacing: normalizeWidth(6)) {
                        Text(AppLocale.t("You"))   // #475
                            .rdlYazi(.etiket)
                            .foregroundStyle(Color.rdlSoluk)

                        // ZERO LAW — sıralanmamışta "#0" değil mühür dili.
                        Text(ZeroLaw.rank(userRank.rank))
                            .rdlYazi(.satirMetni).bold()
                            .foregroundStyle(selfAccent)
                            .accessibilityLabel(ZeroLaw.rankVoice(userRank.rank))
                            .contentTransition(.numericText())
                    }
                    .padding(.top, normalizeHeight(4))

                    leaderboardRow(entry: userRank)
                }
                .background(Color.rdlDerinlik)   // M1-E: yapışkan satır zemini, derinlik rolü
            }
        }
    }

    // MARK: - Helpers
    private var currentEntries: [LeaderboardEntry] {
        switch selectedTab {
        case .streak:
            return signalVM.streakLeaderboard?.data ?? []
        case .execute:
            return signalVM.executionsLeaderboard?.data ?? []
        }
    }

    private func rankImageName(for rank: Int) -> String {
        switch rank {
        case 1: return "gold_rank"
        case 2: return "silver_rank"
        case 3: return "bronz_rank"
        default: return "default_rank"
        }
    }
}

#Preview {
    SignalLeaderboardSheet()
        .environmentObject(SignalViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(UserViewModel())
}
