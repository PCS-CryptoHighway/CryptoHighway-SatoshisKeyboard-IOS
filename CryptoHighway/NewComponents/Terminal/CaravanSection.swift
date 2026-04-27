//
//  CaravanSection.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.11.2025.
//

import SwiftUI

struct CaravanSection: View {
    @EnvironmentObject var caravanVM: CaravanViewModel
    @EnvironmentObject var caravanTopupsVM: CaravanTopupsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var router: MainFlowRouter

    // Premium default tab. Gold tab = satılık (PurchaseScreen'e yönlendirir).
    // P1X tab = "earned in gameplay only" açıklayıcı (satılmaz).
    // Items tab = "Coming Soon" (post-launch Gold Auction House).
    @State private var selectedTab: CaravanTab = .premium

    var body: some View {
        CaravanTabs(selectedTab: $selectedTab)
            .padding(.top, normalizeHeight(12))

        Group {
            switch selectedTab {
            case .premium:
                premiumCTA
            case .gold:
                goldCTA
            case .usd:
                p1xEarnedOnlyPlaceholder
            case .items:
                comingSoonPlaceholder
            }
        }

        // IAP Disclaimer
        // Plan §60 PASS 8 — text polish
        Text("Virtual content only — no real-world value.")
            .font(.dmSans(normalize(9), weight: .medium))
            .foregroundStyle(.colorTextDark.opacity(0.3))
            .multilineTextAlignment(.center)
            .padding(.top, normalizeHeight(8))
            .padding(.horizontal, normalizeWidth(16))
    }

    private var comingSoonPlaceholder: some View {
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: "sparkles")
                .font(.system(size: normalize(40), weight: .semibold))
                .foregroundStyle(Color(hex: "2DD4A8").opacity(0.7))

            Text("Coming Soon")
                .font(.inter(normalize(18), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .tracking(1.5)

            Text("Marketplace coming soon. Earn items through drops — free for all.")
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .padding(.horizontal, normalizeWidth(32))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(32))
        .padding(.top, normalizeHeight(12))
    }

    // P1X satılmaz — yalnız gameplay ile kazanılır. Satın alma CTA'sı yok.
    private var p1xEarnedOnlyPlaceholder: some View {
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: "bolt.circle")
                .font(.system(size: normalize(40), weight: .semibold))
                .foregroundStyle(Color(hex: "2DD4A8").opacity(0.7))

            Text("Earned in Gameplay")
                .font(.inter(normalize(18), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .tracking(1.5)

            Text("P1X is earned by playing — never sold. Play daily to grow.")
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .padding(.horizontal, normalizeWidth(32))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(32))
        .padding(.top, normalizeHeight(12))
    }

    // MARK: - Gold CTA (PurchaseScreen → Gold tab'a yönlendirir)

    private var goldCTA: some View {
        Button {
            hapticFeedback()
            router.pushPurchase(tab: .gold)
        } label: {
            VStack(spacing: normalizeHeight(12)) {
                Image(systemName: "bag.fill")
                    .font(.system(size: normalize(36), weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "FACC15"), Color(hex: "F59E0B")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text("Gold")
                    .font(.inter(normalize(20), weight: .black))
                    .foregroundStyle(.colorTextDark)
                    .tracking(1.5)

                Text("Forge cost. Equal-level sacrifice + 5 Boost Scrolls = 100% guaranteed.")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.horizontal, normalizeWidth(24))

                HStack(spacing: normalizeWidth(6)) {
                    Text("Open Gold packs")
                        .font(.inter(normalize(13), weight: .bold))
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(12), weight: .bold))
                }
                .foregroundStyle(Color(hex: "F59E0B"))
                .padding(.top, normalizeHeight(4))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(28))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color(hex: "0A1128").opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "FACC15").opacity(0.4),
                                        Color(hex: "F59E0B").opacity(0.3),
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1.2
                            )
                    )
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(16))
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: - Premium CTA

    private var premiumCTA: some View {
        Button {
            hapticFeedback()
            router.pushPurchase()
        } label: {
            VStack(spacing: normalizeHeight(12)) {
                Image(systemName: "sparkles.rectangle.stack.fill")
                    .font(.system(size: normalize(36), weight: .semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "2DD4A8"), Color(hex: "60A5FA")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text("Premium")
                    .font(.inter(normalize(20), weight: .black))
                    .foregroundStyle(.colorTextDark)
                    .tracking(1.5)

                Text("Speed up your progress with a subscription. Tap to view plans.")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
                    .multilineTextAlignment(.center)
                    .lineSpacing(2)
                    .padding(.horizontal, normalizeWidth(24))

                HStack(spacing: normalizeWidth(6)) {
                    Text("Open plans")
                        .font(.inter(normalize(13), weight: .bold))
                    Image(systemName: "chevron.right")
                        .font(.system(size: normalize(12), weight: .bold))
                }
                .foregroundStyle(Color(hex: "2DD4A8"))
                .padding(.top, normalizeHeight(4))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(28))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color(hex: "0A1128").opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "2DD4A8").opacity(0.4),
                                        Color(hex: "60A5FA").opacity(0.3),
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1.2
                            )
                    )
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(16))
        }
        .buttonStyle(ScaleButtonStyle())
    }
}
