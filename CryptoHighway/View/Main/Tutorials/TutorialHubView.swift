//
//  TutorialHubView.swift
//  CryptoHighway
//
//  Centralized tutorial hub. Reachable from Side-Navigator → Help.
//  Lists every gameplay system with a 1-tap entry to its full guide.
//
//  Plan §29 — onboarding/first-run experience polish. Goal: any time
//  a player needs help mid-game, they have ONE place to find every
//  explanation instead of digging through info buttons scattered
//  across the app.
//

import SwiftUI

struct TutorialHubView: View {
    @Environment(\.dismiss) private var dismiss

    // Each entry is one tutorial category. Keeping the data declarative
    // so adding/reordering tutorials never requires view restructure.
    private let entries: [TutorialEntry] = [
        TutorialEntry(
            icon: "scope",
            color: Color.brandCyanHex,
            title: AppLocale.t("lfa.name"),
            subtitle: AppLocale.t("tutorialhub.sub.lfa"),
            destination: .lfa
        ),
        TutorialEntry(
            icon: "flame.fill",
            color: Color.tierAncientHex,
            title: AppLocale.t("tutorials.streakSystem"),
            subtitle: AppLocale.t("tutorialhub.sub.streak"),
            destination: .streak
        ),
        TutorialEntry(
            icon: "sparkles",
            color: Color.brandGoldHex,
            title: AppLocale.t("page.quantumForge"),
            subtitle: AppLocale.t("tutorialhub.sub.forge"),
            destination: .forge
        ),
        TutorialEntry(
            icon: "shield.lefthalf.filled",
            color: Color.brandBlueHex,
            title: AppLocale.t("tier.tut.title"),
            subtitle: AppLocale.t("tutorialhub.sub.tier"),
            destination: .tier
        ),
        TutorialEntry(
            icon: "crown.fill",
            color: Color.brandRedHex,
            title: AppLocale.t("tutorials.subscriptionTiers"),
            subtitle: AppLocale.t("tutorialhub.sub.subscription"),
            destination: .subscription
        ),
    ]

    @State private var selectedDestination: TutorialDestination? = nil
    // Ryu Etkisi — kuşanılan doktrin bu utiliter hub'da da konuşur:
    // başlığın önünde ince accent işareti belirir + tek-atış giriş reveal.
    // Kuşanma yoksa nötr/sessiz (mevcut layout bit-for-bit korunur).
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    @State private var headerRevealed: Bool = false

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                // 2026-05-04 — LFA pages cross-page sticky pair-card.
                ScrollView(showsIndicators: false) {
                    // X265: kart kaydırma kabının sabitlenen başlığı; SK itilen ekranında çubuk içerikte.
                    LFAYapiskanIcerik(mod: .information) {

                // Header
                HStack(spacing: normalizeWidth(8)) {
                    if worn != nil {
                        Capsule()
                            .fill(Color.brandCyan)
                            .frame(width: normalize(3), height: normalize(22))
                            .shadow(color: Color.brandCyan.glowShadow(), radius: normalize(3))
                    }
                    Text(AppLocale.t("tutorials.hub.title"))
                        .font(.inter(normalize(20), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))
                .opacity((worn == nil || headerRevealed) ? 1 : 0)
                .offset(x: (worn == nil || headerRevealed) ? 0 : normalizeWidth(-8))
                .onAppear {
                    guard worn != nil, !headerRevealed else { return }
                    withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.05)) {
                        headerRevealed = true
                    }
                }

                Text(AppLocale.t("tutorials.hub.subtitle"))
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(2))

                    LazyVStack(spacing: normalizeHeight(8)) {
                        ForEach(entries) { entry in
                            Button {
                                hapticFeedback()
                                selectedDestination = entry.destination
                            } label: {
                                entryRow(entry)
                            }
                            .buttonStyle(LFAPressStyle())
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))
                    .padding(.bottom, normalizeHeight(40))
                    }
                }
            }
        }
        .navigationTitle(AppLocale.t("chrome.tutorials"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $selectedDestination) { destination in
            destinationView(for: destination)
        }
    }

    // MARK: - Row

    private func entryRow(_ entry: TutorialEntry) -> some View {
        HStack(spacing: normalizeWidth(12)) {
            ZStack {
                Circle()
                    .fill(Color(hex: entry.color).opacity(0.15))
                    .frame(width: normalize(46), height: normalize(46))
                Image(systemName: entry.icon)
                    .font(.system(size: normalize(20), weight: .semibold))
                    .foregroundStyle(Color(hex: entry.color))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.title)
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                Text(entry.subtitle)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.system(size: normalize(12), weight: .semibold))
                .foregroundStyle(Color.rdlSolukIkincil)
        }
        .padding(normalize(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.rdlKart)
        )
    }

    // MARK: - Destination

    @ViewBuilder
    private func destinationView(for dest: TutorialDestination) -> some View {
        switch dest {
        case .lfa:
            LFATutorialView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        case .streak:
            StreakTutorialSheet()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        case .forge:
            ForgeTutorialView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        case .tier:
            TierSystemTutorialView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        case .subscription:
            SubscriptionTutorialView()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }
}

// MARK: - Models

private struct TutorialEntry: Identifiable {
    let id = UUID()
    let icon: String
    let color: String
    let title: String
    let subtitle: String
    let destination: TutorialDestination
}

enum TutorialDestination: String, Identifiable {
    case lfa, streak, forge, tier, subscription
    var id: String { rawValue }
}

#Preview {
    NavigationStack { TutorialHubView() }
}
