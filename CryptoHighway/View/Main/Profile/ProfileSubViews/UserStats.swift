//
//  UserStats.swift
//  CryptoHighway
//

import SwiftUI

struct UserStats: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var statsVM = StatisticsViewModel()

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            ScrollView(showsIndicators: false) {
                ZStack(alignment: .top) {
                    StarfieldBackdrop(
                        starCount: 50,
                        height: normalizeHeight(180),
                        accent: Color.brandGold
                    )

                    VStack(spacing: normalizeHeight(16)) {
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                    HStack(spacing: 6) {
                        Image(systemName: "chart.bar.xaxis")
                            .font(.system(size: normalize(13), weight: .bold))
                            .foregroundStyle(Color.rdlAltinMetin)
                        Text(AppLocale.t("profile.header.statistics"))
                            .foregroundStyle(Color.rdlAltinMetin)
                            .rdlYazi(.bolum)
                    }
                    .padding(.top, normalizeHeight(12))

                    Text(AppLocale.t("stats.careerPerformance"))
                        .font(.inter(normalize(20), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)

                    // Game picker
                    gamePicker
                        .padding(.horizontal, normalizeWidth(16))

                    if statsVM.isLoading {
                        ProgressView()
                            .tint(Color.rdlVurgu)
                            .padding(.top, normalizeHeight(40))
                    } else if let stats = statsVM.statistics {
                        statsContent(stats)
                    } else if let error = statsVM.errorMessage {
                        Text(error)
                            .font(.inter(normalize(13), weight: .medium))
                            .foregroundStyle(Color.rdlZararCH)
                            .padding(.horizontal, normalizeWidth(16))
                    }

                    Spacer()
                        .frame(height: normalizeHeight(32))
                    }
                }
            }
        }
        .onAppear {
            statsVM.fetchStatistics()
        }
        .pageTitle(AppLocale.t("page.statistics"))
    }

    // MARK: - Game Picker

    private var gamePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: normalizeWidth(8)) {
                ForEach(statsVM.availableTitles, id: \.self) { title in
                    let isSelected = statsVM.selectedTitle == title
                    Button {
                        SFXManager.shared.playEnhanced(.tab, haptic: .selectionChange)
                        statsVM.fetchStatistics(title: title)
                    } label: {
                        Text(statsVM.displayName(for: title))
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(isSelected ? Color.rdlMetin : Color.rdlMetin.opacity(0.6))
                            .padding(.horizontal, normalizeWidth(12))
                            .padding(.vertical, normalizeHeight(8))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(8))
                                    .fill(isSelected ? Color.rdlVurgu : Color.rdlMetin.opacity(0.05))
                            )
                    }
                    .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                }
            }
        }
    }

    // MARK: - Stats Content

    private func statsContent(_ stats: UserLeaderboardStatistics) -> some View {
        VStack(spacing: normalizeHeight(12)) {
            // All-time card
            allTimeCard(stats.allTime)
                .padding(.horizontal, normalizeWidth(16))

            // 🆕 F25.9 — MÜHÜRLER: kapanan dönemlerin sırası, tarihiyle
            // ("GÜNLÜK · 3 Eyl · #7 · MÜHÜRLENDİ 4 Eyl"). Mühür SUNUCUDAN.
            if let muhurler = stats.sealed, !muhurler.isEmpty {
                muhurKarti(muhurler)
                    .padding(.horizontal, normalizeWidth(16))
            }

            // Period cards
            periodCard(title: AppLocale.t("stats.dailyBest"), donem: .gunluk, period: stats.daily)
                .padding(.horizontal, normalizeWidth(16))

            periodCard(title: AppLocale.t("stats.weeklyBest"), donem: .haftalik, period: stats.weekly)
                .padding(.horizontal, normalizeWidth(16))

            periodCard(title: AppLocale.t("stats.monthlyBest"), donem: .aylik, period: stats.monthly)
                .padding(.horizontal, normalizeWidth(16))
        }
    }

    // MARK: - All-time Card (HoloFrame wrapped)

    private func allTimeCard(_ info: AllTimeRankInfo) -> some View {
        VStack(spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                ZStack {
                    Circle()
                        .stroke(Color.brandGold.opacity(0.5), lineWidth: 1)
                        .frame(width: normalize(36), height: normalize(36))
                    Image(systemName: "trophy.fill")
                        .font(.system(size: normalize(16), weight: .bold))
                        .foregroundStyle(Color.rdlAltinMetin)
                        .shadow(color: Color.brandGold.opacity(0.5), radius: 4)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(AppLocale.t("etiket.allTime"))
                        .foregroundStyle(Color.rdlAltinMetin)
                        .rdlYazi(.satir)
                    Text(AppLocale.t("stats.careerBest"))
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                }
                Spacer()
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("RANK")
                        .foregroundStyle(Color.rdlSoluk)
                        .rdlYazi(.satir)
                    // ZERO LAW (Doktrin 2. Kural) — sıralanmamış kariyerde 28pt
                    // bir "—" duruyordu. Yokluk işareti yerine mühür dili:
                    // UNSEALED. Kelimede punto düşer, satır yüksekliği sabit
                    // kalır → rank geldiğinde layout sıçraması olmaz.
                    let rankText = ZeroLaw.rank(info.rank)
                    Text(rankText)
                        .font(.monoOlcekli(normalize(ZeroLaw.isWord(rankText) ? 15 : 28), relativeTo: ZeroLaw.isWord(rankText) ? .footnote : .title2, weight: .black))
                        .tracking(ZeroLaw.isWord(rankText) ? 1.5 : 0)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(height: normalize(34), alignment: .leading)
                        .foregroundStyle(Color.rdlMetin)
                        .accessibilityLabel(ZeroLaw.rankVoice(info.rank))
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("SCORE")
                        .foregroundStyle(Color.rdlSoluk)
                        .rdlYazi(.satir)
                    // ZERO LAW — kariyer skoru hiç işaretlenmediyse ("-" / "0")
                    // rekor dili: UNMARKED. Sahte skor uydurulmaz.
                    let scoreText = ZeroLaw.count(formatted: info.formattedScore, empty: ZeroLaw.unmarked)
                    Text(scoreText)
                        .font(.monoOlcekli(normalize(ZeroLaw.isWord(scoreText) ? 15 : 28), relativeTo: ZeroLaw.isWord(scoreText) ? .footnote : .title2, weight: .black))
                        .tracking(ZeroLaw.isWord(scoreText) ? 1.5 : 0)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(height: normalize(34), alignment: .trailing)
                        .foregroundStyle(Color.rdlAltinMetin)
                        .shadow(color: Color.brandGold.glowShadow(), radius: 4)
                }
            }
        }
        .padding(normalizeWidth(16))
        .holoFrame(accent: .orange, label: AppLocale.t("stats.chip.career"))   // EN CAREER · TR KARİYER
    }

    // MARK: - 🆕 F25.9 · Mühür kartı

    /// Kapanan dönemler — sıra ve mühür anı SUNUCUDAN (ödül dağıtım defteri).
    /// *"Hafta 34 · #7 · mühürlendi"* dili; defter satırı yoksa "MÜHÜR BEKLİYOR"
    /// (tarih uydurulmaz). Tarih satın alınamaz: bu listeye hiçbir SKU yazamaz.
    private func muhurKarti(_ muhurler: [SealedRankEntry]) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: 6) {
                Image(systemName: "seal.fill")
                    .font(.system(size: normalize(13), weight: .bold))
                    .foregroundStyle(Color.brandBlue)
                Text(AppLocale.t("stats.sealed.title"))
                    .foregroundStyle(Color.brandBlue)
                    .rdlYazi(.bolum)
                Spacer()
            }

            ForEach(muhurler) { m in
                HStack(spacing: normalizeWidth(8)) {
                    Text("#\(m.rank)")
                        .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                        .foregroundStyle(rankColor(m.rank))
                        .frame(width: normalize(40), alignment: .leading)
                    VStack(alignment: .leading, spacing: 0) {
                        Text("\(m.periodLabel) · \(m.formattedPeriod)")
                            .font(.monoOlcekli(normalize(10), relativeTo: .caption2, weight: .semibold))
                            .foregroundStyle(Color.rdlSoluk)
                        Text(m.isSealed
                             ? String(format: AppLocale.t("stats.sealed.at"), m.formattedSealedAt ?? "")
                             : AppLocale.t("stats.sealed.pending"))
                            .foregroundStyle(m.isSealed ? Color.brandCyan.opacity(0.9) : Color.rdlMetin.opacity(0.35))
                            .rdlYazi(.satir)
                    }
                    Spacer()
                    // ZERO LAW — geçmiş dönem satırı "0" basmaz.
                    Text(ZeroLaw.count(formatted: formatToShortNumber(Double(m.score) ?? 0, dil: AppLocale.paraDili), empty: ZeroLaw.unmarked))
                        .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.rdlMetin)
                }
            }
        }
        .padding(normalizeWidth(16))
        .holoFrame(accent: .orange, label: AppLocale.t("common.sealed"))
    }

    // MARK: - Period Card (HoloFrame wrapped)

    /// Kartın dönemi — çip ve ikon BUNDAN türer, yerelleşmiş başlığın
    /// İngilizce sözcüğünden değil (TR'de "Günlük Rekor" "DAILY " ile
    /// başlamadığı için çip hep PERIOD'a, ikon hep saate düşüyordu).
    private enum Donem { case gunluk, haftalik, aylik }

    private func periodCard(title: String, donem: Donem, period: PeriodBestRanks) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: 6) {
                Image(systemName: periodIcon(donem))
                    .font(.system(size: normalize(13), weight: .bold))
                    .foregroundStyle(Color.brandBlue)
                Text(title)
                    .foregroundStyle(Color.brandBlue)
                    .rdlYazi(.bolum)
                Spacer()
            }

            if period.bestRanks.isEmpty {
                Text(AppLocale.t("stats.noRecords"))
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.vertical, normalizeHeight(8))
            } else {
                ForEach(period.bestRanks) { entry in
                    HStack {
                        ZStack {
                            Circle()
                                .fill(rankColor(entry.rank).opacity(0.15))
                                .frame(width: normalize(32), height: normalize(32))
                                .overlay(
                                    Circle()
                                        .stroke(rankColor(entry.rank).opacity(0.5), lineWidth: 0.8)
                                )
                            Text("#\(entry.rank)")
                                .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                                .foregroundStyle(rankColor(entry.rank))
                        }

                        VStack(alignment: .leading, spacing: 0) {
                            Text(entry.formattedPeriod)
                                .font(.system(size: normalize(10), weight: .semibold, design: .monospaced))
                                .foregroundStyle(Color.rdlSoluk)
                            // ZERO LAW — geçmiş dönem satırı "0" basmaz.
                            Text(ZeroLaw.count(formatted: entry.formattedScore, empty: ZeroLaw.unmarked))
                                .font(.system(size: normalize(14), weight: .black, design: .monospaced))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .foregroundStyle(Color.rdlMetin)
                        }
                        .padding(.leading, normalizeWidth(4))

                        Spacer()
                    }
                    .padding(.vertical, normalizeHeight(4))
                }
            }
        }
        .padding(normalizeWidth(12))
        .holoFrame(accent: .cyan, label: AppLocale.t(donem == .gunluk ? "stats.chip.day" : "stats.chip.period"))   // EN DAY/PERIOD · TR GÜN/DÖNEM
    }

    private func periodIcon(_ donem: Donem) -> String {
        switch donem {
        case .gunluk:   return "sun.max.fill"
        case .haftalik: return "calendar"
        case .aylik:    return "calendar.badge.clock"
        }
    }

    private func rankColor(_ rank: Int) -> Color {
        switch rank {
        case 1: return Color.brandGold
        case 2: return Color.madalyaGumus
        case 3: return Color.madalyaBronz
        default: return Color.rdlMetin
        }
    }
}

#Preview {
    UserStats()
        .environmentObject(AuthViewModel())
        .environmentObject(MainFlowRouter())
}
