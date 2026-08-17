//
//  SignalHistorySection.swift
//  CryptoHighway
//

import SwiftUI

struct SignalHistorySection: View {
    @EnvironmentObject var signalVM: SignalViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            Text("Streak History")
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .padding(.top, normalizeHeight(20))

            if signalVM.signalCards.isEmpty && !signalVM.isCardsLoading {
                // İKİ DURUM AYRI: "yükleyemedik" bir olgu iddiası DEĞİL,
                // "geçmişin yok" ise ÖYLE. İkisini aynı ekrana koymak
                // uygulamayı yalancı yapar (T4 DÜRÜST).
                if signalVM.cardsError != nil {
                    hataState
                } else {
                    emptyState
                }
            } else {
                LazyVStack(spacing: normalizeHeight(10)) {
                    ForEach(signalVM.signalCards) { card in
                        SignalHistoryCard(card: card)
                            .onAppear {
                                if card.id == signalVM.signalCards.last?.id {
                                    signalVM.fetchSignalCards()
                                }
                            }
                    }

                    if signalVM.isCardsLoading {
                        ProgressView()
                            .tint(.colorTextDark)
                            .padding(.vertical, normalizeHeight(12))
                    }
                }
            }
        }
    }

    /// ULAŞILAMIYOR hâli — depo bu primitife zaten sahip (`EmptyListView`
    /// `isError:/retry:`, emsal `CryptoView`), ama bu bölüm kendi kutusunu
    /// çiziyor; aynı gramer korunur, YALNIZ dürüstlük eklenir.
    private var hataState: some View {
        VStack(spacing: normalizeHeight(8)) {
            Text(AppLocale.t("signal.history.loadFail"))
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(.colorError)
                .multilineTextAlignment(.center)
            Button(AppLocale.t("common.retry")) {
                signalVM.cardsError = nil
                signalVM.fetchSignalCards()
            }
            .font(.inter(normalize(13), weight: .semibold))
            .foregroundStyle(.colorPrimary1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(24))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(.colorBlack.opacity(0.2))
        )
    }

    private var emptyState: some View {
        VStack(spacing: normalizeHeight(8)) {
            Text(AppLocale.t("signal.history.empty"))
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(24))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(.colorBlack.opacity(0.2))
        )
    }
}

// MARK: - Individual Card
private struct SignalHistoryCard: View {
    let card: SignalCard

    private static let isoFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private static let isoFormatterNoFrac: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    private static let displayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "dd MMM yyyy"
        return f
    }()

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            // Top row: assets + status badge
            HStack {
                Text(card.assetsSummary)
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .lineLimit(1)

                Spacer()

                statusBadge
            }

            // Dates
            HStack(spacing: normalizeWidth(16)) {
                if let entry = card.officialEntryAt ?? card.entryAt {
                    dateLabel(title: "Entry", value: formatDate(entry))
                }
                if let exit = card.officialExitAt ?? card.exitAt {
                    dateLabel(title: "Exit", value: formatDate(exit))
                }
                Spacer()
            }

            // PnL row
            HStack(spacing: normalizeWidth(20)) {
                if let pnl = card.officialPnlDouble {
                    pnlLabel(title: AppLocale.t("signal.streakPnl"), value: pnl)
                }
                if let pnl = card.playerPnlDouble {
                    pnlLabel(title: AppLocale.t("signal.yourPnl"), value: pnl)
                }
                Spacer()
            }
        }
        .padding(normalizeWidth(14))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(.colorBlack.opacity(0.2))
        )
    }

    // MARK: - Subviews
    private var statusBadge: some View {
        Text(card.status)
            .font(.inter(normalize(10), weight: .bold))
            .foregroundStyle(card.isOpen ? .cyan : .colorTextDark.opacity(0.5))
            .padding(.horizontal, normalizeWidth(8))
            .padding(.vertical, normalizeHeight(4))
            .background(
                Capsule()
                    .fill(card.isOpen ? .cyan.opacity(0.15) : .colorTextDark.opacity(0.08))
            )
    }

    private func dateLabel(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.4))
            Text(value)
                .font(.inter(normalize(12), weight: .semibold))
                .foregroundStyle(.colorTextDark.opacity(0.7))
        }
    }

    private func pnlLabel(title: String, value: Double) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.4))
            Text(String(format: "%+.2f%%", value))
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(value >= 0 ? .colorPrimary1 : .colorError)
                .contentTransition(.numericText())
        }
    }

    // MARK: - Date Formatting
    private func formatDate(_ isoString: String) -> String {
        if let date = Self.isoFormatter.date(from: isoString) {
            return Self.displayFormatter.string(from: date)
        }
        if let date = Self.isoFormatterNoFrac.date(from: isoString) {
            return Self.displayFormatter.string(from: date)
        }
        return String(isoString.prefix(10))
    }
}

#Preview {
    ZStack {
        Color.colorTabBar.ignoresSafeArea()
        ScrollView {
            SignalHistorySection()
                .padding()
        }
    }
    .environmentObject(SignalViewModel())
}
