//
//  LFALaserView.swift
//  CryptoHighway
//
//  LFA Laser — passive income surface (memory glossary_lfa.md:
//  "LFALaser = pasif gelir"). Side-Navigator entry under Try-Train.
//
//  Visual rework (2026-04-26): user feedback "hava yok / minmalist
//  milyarder gibi yap". Refactored from 3-card sci-fi stack to a
//  minimalist hero + single harvest card + secondary equip CTA.
//  Bol whitespace + tek-renk accent (laser cyan) + monospaced HUD
//  numerals — Apple/Stripe/Linear aesthetic, not festival of cards.
//
//  Performance: pulse animation kaldırıldı (per-tick @State idle bütçesi
//  yiyordu). Static aura — hero ring + leaf icon yeterli.
//

import SwiftUI

struct LFALaserView: View {
    @StateObject private var tycoonVM = TycoonViewModel()
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter

    private static let accent = Color(hex: "2DD4A8")
    private static let textBright = Color(hex: "E5E7EB")
    private static let textMuted = Color(hex: "94A3B8")
    private static let bgEnd = Color(hex: "1A2345")

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            // Tek subtle starfield, bol negative space — yıldızlar arka plan
            // gürültüsü değil, kasıtlı sci-fi ima.
            ScrollView(showsIndicators: false) {
                ZStack(alignment: .top) {
                    StarfieldBackdrop(
                        starCount: 36,
                        height: normalizeHeight(280),
                        accent: Self.accent
                    )

                    VStack(spacing: normalizeHeight(48)) {
                        heroSection
                            .padding(.top, normalizeHeight(40))

                        harvestCard

                        equipFooter

                        Spacer().frame(height: normalizeHeight(40))
                    }
                    .padding(.horizontal, normalizeWidth(28))
                }
            }
        }
        .navigationBarBackButtonHidden(false)
        .navigationTitle("LFA Laser")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            userVM.getUserWallet(forceRefresh: true)
        }
    }

    // MARK: - Hero (minimalist: ring + leaf + tek HUD title)

    private var heroSection: some View {
        VStack(spacing: normalizeHeight(20)) {
            ZStack {
                Circle()
                    .stroke(Self.accent.opacity(0.18), lineWidth: 1)
                    .frame(width: normalize(140), height: normalize(140))

                Circle()
                    .stroke(Self.accent.opacity(0.45), lineWidth: 1)
                    .frame(width: normalize(96), height: normalize(96))

                Image(systemName: "leaf.fill")
                    .font(.system(size: normalize(36), weight: .semibold))
                    .foregroundStyle(Self.accent)
            }

            VStack(spacing: normalizeHeight(8)) {
                Text("◇  LFA LASER  ◇")
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .foregroundStyle(Self.accent)
                    .tracking(3)

                Text("Passive Earnings")
                    .font(.system(size: normalize(28), weight: .black, design: .monospaced))
                    .foregroundStyle(Self.textBright)
                    .tracking(0.5)

                Text("Equipped Masters quietly farm P1X while you're away. Up to 12 hours accumulate.")
                    .font(.system(size: normalize(13), weight: .regular, design: .monospaced))
                    .foregroundStyle(Self.textMuted.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, normalizeWidth(8))
                    .padding(.top, normalizeHeight(4))
            }
        }
    }

    // MARK: - Harvest Card (single, focused)

    private var harvestCard: some View {
        VStack(spacing: normalizeHeight(20)) {
            // Status block — pre-claim hint OR result lines.
            if let result = tycoonVM.harvestResult, result.claimed {
                resultBlock(result: result)
            } else if tycoonVM.harvestResult?.claimed == false {
                statusLine(text: "No offline earnings yet. Equip Masters and return.")
            } else {
                statusLine(text: "Tap to attempt a harvest. 1+ hour since last claim grants offline P1X.")
            }

            harvestButton

            if let error = tycoonVM.errorMessage {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.circle")
                        .font(.system(size: normalize(11), weight: .semibold))
                    Text(error)
                        .font(.system(size: normalize(11), weight: .medium, design: .monospaced))
                }
                .foregroundStyle(Color(hex: "EF4444"))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(28))
        .padding(.horizontal, normalizeWidth(20))
        .background(
            RoundedRectangle(cornerRadius: normalize(18), style: .continuous)
                .fill(Self.bgEnd.opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(18), style: .continuous)
                        .strokeBorder(Self.accent.opacity(0.18), lineWidth: 0.5)
                )
        )
    }

    private func statusLine(text: String) -> some View {
        Text(text)
            .font(.system(size: normalize(12), weight: .regular, design: .monospaced))
            .foregroundStyle(Self.textMuted.opacity(0.8))
            .multilineTextAlignment(.center)
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }

    private func resultBlock(result: TycoonHarvestResult) -> some View {
        VStack(spacing: normalizeHeight(14)) {
            VStack(spacing: normalizeHeight(4)) {
                Text("OFFLINE HOURS")
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .foregroundStyle(Self.textMuted)
                    .tracking(2)
                Text("\(result.formattedHours)h")
                    .font(.system(size: normalize(22), weight: .black, design: .monospaced))
                    .foregroundStyle(Self.textBright)
            }

            Rectangle()
                .fill(Self.accent.opacity(0.18))
                .frame(height: 0.5)
                .padding(.horizontal, normalizeWidth(40))

            VStack(spacing: normalizeHeight(4)) {
                Text("P1X EARNED")
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .foregroundStyle(Self.textMuted)
                    .tracking(2)
                Text("+\(result.formattedAmount)")
                    .font(.system(size: normalize(28), weight: .black, design: .monospaced))
                    .foregroundStyle(Self.accent)
                    .contentTransition(.numericText())
            }
        }
    }

    @ViewBuilder
    private var harvestButton: some View {
        Button {
            tycoonVM.claimPassiveHarvest()
        } label: {
            HStack(spacing: 8) {
                if tycoonVM.isLoading {
                    ProgressView().tint(Color(hex: "0A1128"))
                } else {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: normalize(13), weight: .bold))
                    Text("CLAIM PASSIVE P1X")
                        .tracking(2)
                }
            }
            .font(.system(size: normalize(13), weight: .black, design: .monospaced))
            .foregroundStyle(Color(hex: "0A1128"))
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(15))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Self.accent)
            )
        }
        .disabled(tycoonVM.isLoading)
    }

    // MARK: - Equip Footer (secondary, single line link)

    private var equipFooter: some View {
        Button {
            router.pushLFACoreSettings()
        } label: {
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: normalize(11), weight: .semibold))
                Text("MANAGE EQUIPMENT")
                    .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                    .tracking(2)
                Image(systemName: "arrow.right")
                    .font(.system(size: normalize(10), weight: .bold))
            }
            .foregroundStyle(Self.accent.opacity(0.85))
            .padding(.vertical, normalizeHeight(10))
            .frame(maxWidth: .infinity)
        }
    }
}
