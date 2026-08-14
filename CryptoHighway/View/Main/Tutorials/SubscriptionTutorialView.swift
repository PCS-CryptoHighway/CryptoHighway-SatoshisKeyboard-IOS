//
//  SubscriptionTutorialView.swift
//  CryptoHighway
//
//  Subscription tier comparison + value proposition tutorial.
//  Players see Basic/Premium/Pro/Ultimate prices in PurchaseScreen but
//  the actual differences (item grants, monthly renewal yield, role
//  unlocks) need a dedicated explanation.
//
//  Plan §19.7 — tier-grant.config.ts canonical contents reflected here.
//  P1X never granted (compliance §27.6) — only Gold + scrolls + items.
//

import SwiftUI

struct SubscriptionTutorialView: View {
    @Environment(\.dismiss) private var dismiss

    private let tiers: [SubTier] = [
        SubTier(
            name: "Basic",
            color: "94A3B8",
            tagline: "First-10K early supporters: lifetime gift",
            firstGrant: ["1,000 Gold", "3 Boost Scrolls", "3 Copy Scrolls", "1× ITM_001 (Standard)"],
            monthlyGrant: ["200 Gold", "2 Boost Scrolls", "1 Copy Scroll"],
            note: "Early adopter Basic is permanent — never expires. New paid signups: monthly auto-renew."
        ),
        SubTier(
            name: "Premium",
            color: "60A5FA",
            tagline: "All base equipment + APS Master",
            firstGrant: ["10,000 Gold", "10 Boost Scrolls", "5 Copy Scrolls", "All 13 base equipment (Standard)", "1× APS Master (Standard)"],
            monthlyGrant: ["2,000 Gold", "5 Boost Scrolls", "3 Copy Scrolls", "All 13 base equipment (Standard)"],
            note: "Steady monthly equipment refresh — useful for sacrifice farming."
        ),
        SubTier(
            name: "Pro",
            color: "F97316",
            tagline: "Paragon-tier equipment + APS & Omegatsu Masters",
            firstGrant: ["100,000 Gold", "15 Boost Scrolls", "8 Copy Scrolls", "All 13 base + 6 function equipment (Paragon)", "1× APS + Omegatsu Master (Paragon)"],
            monthlyGrant: ["10,000 Gold", "8 Boost Scrolls", "5 Copy Scrolls", "All base equipment (Standard)", "1× APS Master"],
            note: "Real upgrade tempo. First grant alone unlocks meaningful Forge runs."
        ),
        SubTier(
            name: "Ultimate",
            color: "EF4444",
            tagline: "Top-tier package — Paragon equipment, all four Masters",
            firstGrant: ["10M Gold", "20 Boost Scrolls", "10 Copy Scrolls", "All 13 base + 6 function (Paragon)", "1× APS + Fire + Omegatsu + Ultimate Master (Paragon)"],
            monthlyGrant: ["1M Gold", "15 Boost Scrolls", "10 Copy Scrolls", "All 13 base + 6 function (Paragon)", "1× APS + Fire Master"],
            note: "Power tier. Unlimited Forge cycles + permanent Master upgrade pipeline."
        ),
    ]

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                header
                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        heroBlock
                        complianceBanner
                        ForEach(tiers, id: \.name) { tier in
                            tierCard(tier)
                                .padding(.horizontal, normalizeWidth(16))
                        }
                        autoRenewFooter
                            .padding(.horizontal, normalizeWidth(16))
                    }
                    .padding(.top, normalizeHeight(8))
                    .padding(.bottom, normalizeHeight(40))
                }
            }
        }
    }

    private var header: some View {
        HStack {
            Text("Subscriptions")
                .font(.dmSans(normalize(22), weight: .bold))
                .foregroundStyle(.colorTextDark)
            Spacer()
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: normalize(24)))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(8))
    }

    private var heroBlock: some View {
        VStack(spacing: normalizeHeight(10)) {
            Image(systemName: "crown.fill")
                .font(.system(size: normalize(60), weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.tierAncient, Color.brandRed],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .padding(.top, normalizeHeight(12))

            Text("Choose your tempo")
                .font(.inter(normalize(17), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text("Subs grant monthly equipment + scrolls — speeds you up, never gates content. Every upgrade is reachable via gameplay alone.")
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(20))
        }
    }

    private var complianceBanner: some View {
        HStack(spacing: normalizeWidth(10)) {
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: normalize(18), weight: .semibold))
                .foregroundStyle(Color.brandCyan)
            VStack(alignment: .leading, spacing: 2) {
                Text(AppLocale.t("subs.p1xRuleShort"))
                    .font(.inter(normalize(13), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Text("Subscriptions grant Gold, scrolls, and items — never P1X. P1X is gameplay-only.")
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(normalize(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.brandCyan.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(Color.brandCyan.opacity(0.3), lineWidth: 1)
                )
        )
        .padding(.horizontal, normalizeWidth(16))
    }

    private func tierCard(_ tier: SubTier) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            HStack(spacing: normalizeWidth(10)) {
                ZStack {
                    Circle()
                        .fill(Color(hex: tier.color).opacity(0.2))
                        .frame(width: normalize(40), height: normalize(40))
                    Text(tier.name.prefix(1))
                        .font(.dmSans(normalize(18), weight: .black))
                        .foregroundStyle(Color(hex: tier.color))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(tier.name)
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(Color(hex: tier.color))
                    Text(tier.tagline)
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }

            grantBlock(label: "FIRST PURCHASE / GIFT", lines: tier.firstGrant)
            grantBlock(label: "MONTHLY RENEWAL", lines: tier.monthlyGrant)

            Text(tier.note)
                .font(.inter(normalize(11), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.5))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, normalizeHeight(4))
        }
        .padding(normalize(14))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .fill(Color(hex: tier.color).opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(14))
                        .stroke(Color(hex: tier.color).opacity(0.25), lineWidth: 1)
                )
        )
    }

    private func grantBlock(label: String, lines: [String]) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(label)
                .font(.inter(normalize(9), weight: .black))
                .foregroundStyle(.colorTextDark.opacity(0.45))
                .tracking(1.2)
            ForEach(lines, id: \.self) { line in
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: normalize(11)))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                    Text(line)
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(.vertical, normalizeHeight(6))
    }

    private var autoRenewFooter: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text("HOW BILLING WORKS")
                .font(.inter(normalize(10), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(1.5)

            Text("Paid subs auto-renew monthly through Apple. Cancel in Settings → Apple ID → Subscriptions. Cancellation stops the next renewal — current month's grant stays.")
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(normalize(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.colorBackgroundDark.opacity(0.4))
        )
    }
}

private struct SubTier {
    let name: String
    let color: String
    let tagline: String
    let firstGrant: [String]
    let monthlyGrant: [String]
    let note: String
}

#Preview { SubscriptionTutorialView() }
