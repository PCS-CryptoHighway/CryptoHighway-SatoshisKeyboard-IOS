//
//  VIPStatusView.swift
//  CryptoHighway
//
//  FAZ-5 — VIP Hub / durum ekranı (§136). Frame'li avatar (TierFrameView) +
//  lifetime points ladder + Active Perks (stipend/kozmetik). GUARDRAIL copy'de
//  açık: VIP = kozmetik + konfor, ASLA pay-to-win; lifetime rank kalıcı, active
//  perks sub'a bağlı. Karanlık: available:false → boş ekran (çift karanlık).
//

import SwiftUI
import Kingfisher

struct VIPStatusView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @ObservedObject private var vm = VIPViewModel.shared
    // Girişte crown presence — tek-atış tier-accent bloom + frame scale-in
    // (DI legendary-item reveal damarı). repeatForever YOK.
    @State private var heroBloom: CGFloat = 0
    @State private var frameIn: CGFloat = 0.78

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            if let s = vm.status, s.available {
                content(s)
            } else if vm.isLoading {
                ProgressView().tint(Color.brandPurple)
            } else {
                unavailableState
            }
        }
        .pageTitle("VIP")
        .onAppear { vm.fetchIfStale() }
    }

    private func tierColor(_ s: VipStatusData) -> Color {
        if let hex = s.color, !hex.isEmpty { return Color(hex: hex) }
        return .brandPurple
    }

    private func frameTier(_ motif: String?) -> ItemTier {
        switch motif {
        case "paragon": return .paragon
        case "ancient": return .ancient
        case "primal": return .primalAncient
        default: return .standard
        }
    }

    @ViewBuilder
    private func content(_ s: VipStatusData) -> some View {
        let accent = tierColor(s)
        ScrollView(showsIndicators: false) {
            VStack(spacing: normalizeHeight(16)) {
                hero(s, accent: accent)
                lifetimeCard(s, accent: accent)
                if let next = s.nextTier {
                    ladderBar(s, next: next, accent: accent)
                } else {
                    maxTierBanner(accent: accent)
                }
                perksCard(s, accent: accent)
                guardrailNote
            }
            .padding(.top, normalizeHeight(8))
            .padding(.bottom, normalizeHeight(48))
        }
    }

    private func hero(_ s: VipStatusData, accent: Color) -> some View {
        ZStack {
            StarfieldBackdrop(starCount: 48, height: normalizeHeight(196), accent: accent)

            // Crown presence bloom — girişte frame ardında bir kez açılıp söner.
            Circle()
                .fill(
                    RadialGradient(
                        colors: [accent.opacity(0.45 * Double(1 - heroBloom)), accent.opacity(0.08 * Double(1 - heroBloom)), .clear],
                        center: .center, startRadius: 0, endRadius: normalize(100)
                    )
                )
                .frame(width: normalize(200), height: normalize(200))
                .scaleEffect(0.45 + heroBloom)
                .offset(y: -normalizeHeight(18))
                .allowsHitTesting(false)

            VStack(spacing: normalizeHeight(8)) {
                TierFrameView(tier: frameTier(s.frameMotif), size: .hero) {
                    KFImage(URL(string: authVM.user?.avatarUrl ?? ""))
                        .placeholder { Circle().fill(Color.colorSurfaceDark) }
                        .cacheMemoryOnly()
                        .resizable()
                        .scaledToFill()
                }
                .scaleEffect(frameIn)

                Text("VIP MEMBERSHIP")
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .foregroundStyle(accent)
                    .tracking(2.5)
                Text(s.tierName ?? "Standard")
                    .font(.dmSans(normalize(20), weight: .bold))
                    .foregroundStyle(.colorTextDark)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.6)) { frameIn = 1 }
            withAnimation(.easeOut(duration: 0.95)) { heroBloom = 1 }
        }
    }

    private func lifetimeCard(_ s: VipStatusData, accent: Color) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("LIFETIME POINTS")
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextMutedDark2)
                    .tracking(1)
                Text(formatToShortNumber("\(s.lifetimePoints ?? 0)"))
                    .font(.system(size: normalize(22), weight: .black, design: .monospaced))
                    .foregroundStyle(accent)
                    // Prestige — lifetime points digit-roll (kalıcı statü canlı sayar).
                    .contentTransition(.numericText())
                    .animation(.easeInOut(duration: 0.4), value: s.lifetimePoints)
                    .shadow(color: accent.opacity(0.45), radius: normalize(8))
            }
            Spacer()
            Image(systemName: "crown.fill")
                .font(.system(size: normalize(22), weight: .bold))
                .foregroundStyle(accent.opacity(0.8))
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(14))
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .fill(accent.opacity(0.1))
                .overlay(RoundedRectangle(cornerRadius: normalize(14)).strokeBorder(accent.opacity(0.35), lineWidth: 1))
        )
        .padding(.horizontal, normalizeWidth(16))
    }

    private func ladderBar(_ s: VipStatusData, next: VipNextTierDTO, accent: Color) -> some View {
        let into = Double(s.pointsIntoTier ?? 0)
        let band = Double(max(1, s.pointsForNextTier ?? 1))
        return VStack(spacing: normalizeHeight(5)) {
            HStack {
                Text("NEXT: \(next.name.uppercased())")
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .foregroundStyle(accent)
                Spacer()
                Text("\(formatToShortNumber("\(next.pointsNeeded)")) pts to go")
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .foregroundStyle(.colorTextMutedDark2)
            }
            ProgressView(value: min(1.0, into / band))
                .progressViewStyle(SpacedLinearProgressStyle(
                    height: normalizeHeight(5),
                    filledColor: accent,
                    backgroundColor: Color.colorSurfaceDark
                ))
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    private func maxTierBanner(accent: Color) -> some View {
        Text("MAX TIER REACHED")
            .font(.system(size: normalize(10), weight: .black, design: .monospaced))
            .foregroundStyle(accent)
            .tracking(2)
            .padding(.vertical, normalizeHeight(8))
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(accent.opacity(0.1))
                    .overlay(RoundedRectangle(cornerRadius: normalize(12)).strokeBorder(accent.opacity(0.3), lineWidth: 1))
            )
            .padding(.horizontal, normalizeWidth(16))
    }

    @ViewBuilder
    private func perksCard(_ s: VipStatusData, accent: Color) -> some View {
        let active = s.activePerksEnabled ?? false
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: 6) {
                Image(systemName: active ? "checkmark.seal.fill" : "lock.fill")
                    .font(.system(size: normalize(11), weight: .bold))
                    .foregroundStyle(active ? Color.brandGreen : .colorTextMutedDark2)
                Text(active ? "PERKS ACTIVE" : "PERKS INACTIVE")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(active ? Color.brandGreen : .colorTextMutedDark2)
                    .tracking(1.5)
            }

            if let stipend = s.monthlyStipendGold, stipend > 0 {
                perkRow(icon: "gift.fill", text: "Monthly stipend: +\(formatToShortNumber("\(stipend)")) Gold", accent: accent, on: active)
            }
            perkRow(icon: "seal.fill", text: "Leaderboard frame & color", accent: accent, on: active)

            if !active {
                GradientButton(
                    title: "Activate with Membership",
                    gradientColors: [accent, accent.opacity(0.6)]
                ) {
                    hapticFeedback()
                    SFXManager.shared.playEnhanced(ActionSound.select)
                    router.pushPurchase(tab: .subscriptions)
                }
                .padding(.top, normalizeHeight(4))
                Text("Your VIP rank is permanent — perks activate while your membership is active.")
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(.colorTextMutedDark2)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(14))
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .fill(Color.deepNavy.opacity(0.44))
                .overlay(RoundedRectangle(cornerRadius: normalize(14)).strokeBorder(accent.opacity(0.25), lineWidth: 1))
        )
        .padding(.horizontal, normalizeWidth(16))
    }

    private func perkRow(icon: String, text: String, accent: Color, on: Bool) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: icon)
                .font(.system(size: normalize(11), weight: .bold))
                .foregroundStyle(on ? accent : .colorTextMutedDark2)
            Text(text)
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(on ? .colorTextDark : .colorTextMutedDark2)
            Spacer()
        }
        .opacity(on ? 1 : 0.6)
    }

    private var guardrailNote: some View {
        Text("VIP is cosmetic & comfort — never pay-to-win. Leaderboard scores are earned in play, never bought.")
            .font(.inter(normalize(10), weight: .medium))
            .foregroundStyle(.colorTextMutedDark2.opacity(0.7))
            .multilineTextAlignment(.center)
            .padding(.horizontal, normalizeWidth(28))
            .padding(.top, normalizeHeight(4))
    }

    private var unavailableState: some View {
        VStack(spacing: normalizeHeight(10)) {
            Image(systemName: "crown")
                .font(.system(size: normalize(34), weight: .bold))
                .foregroundStyle(.colorTextMutedDark2.opacity(0.5))
            Text("VIP coming soon")
                .font(.dmSans(normalize(16), weight: .bold))
                .foregroundStyle(.colorTextDark)
            Text("Membership perks and status are on the way.")
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(40))
        }
    }
}
