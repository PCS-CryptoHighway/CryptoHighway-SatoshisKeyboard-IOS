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

    // DİL (2026-08-16): `let tiers` → hesaplanmış. Sabit dizi ÖRNEK KURULURKEN
    // bir kez hesaplanır; `AppLocale.t` uygulamanın dil ayarını okuduğu için
    // ayar değişince dizi BAYAT kalırdı (F3.3'ün tuzağı, GraphicsSettings'te de
    // aynı düzeltme yapıldı).
    private var tiers: [SubTier] {
        func t(_ k: String) -> String { AppLocale.t("subsTut." + k) }
        return [
        SubTier(
            name: "Basic",
            color: Color.brandMutedHex,
            tagline: t("basic.tagline"),
            firstGrant: [t("basic.f1"), t("basic.f2"), t("basic.f3"), t("basic.f4")],
            monthlyGrant: [t("basic.m1"), t("basic.m2"), t("basic.m3")],
            note: t("basic.note")
        ),
        SubTier(
            name: "Premium",
            color: Color.brandBlueHex,
            tagline: t("premium.tagline"),
            firstGrant: [t("premium.f1"), t("premium.f2"), t("premium.f3"),
                         t("premium.f4"), t("premium.f5")],
            monthlyGrant: [t("premium.m1"), t("premium.m2"), t("premium.m3"), t("premium.m4")],
            note: t("premium.note")
        ),
        SubTier(
            name: "Pro",
            color: Color.tierAncientHex,
            tagline: t("pro.tagline"),
            firstGrant: [t("pro.f1"), t("pro.f2"), t("pro.f3"), t("pro.f4"), t("pro.f5")],
            monthlyGrant: [t("pro.m1"), t("pro.m2"), t("pro.m3"), t("pro.m4"), t("pro.m5")],
            note: t("pro.note")
        ),
        SubTier(
            name: "Ultimate",
            color: Color.brandRedHex,
            tagline: t("ultimate.tagline"),
            firstGrant: [t("ultimate.f1"), t("ultimate.f2"), t("ultimate.f3"),
                         t("ultimate.f4"), t("ultimate.f5")],
            monthlyGrant: [t("ultimate.m1"), t("ultimate.m2"), t("ultimate.m3"),
                           t("ultimate.m4"), t("ultimate.m5")],
            note: t("ultimate.note")
        ),
        ]
    }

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
            Text(AppLocale.t("subsTut.title"))
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(.colorTextDark)
            Spacer()
            // his:[YOK] — eğitim sheet'i kapatma.
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: normalize(24)))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
            }
            .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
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

            Text(AppLocale.t("subsTut.hero.title"))
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text(AppLocale.t("subsTut.hero.body"))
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
                .font(.system(size: normalize(16), weight: .semibold))
                .foregroundStyle(Color.brandCyan)
            VStack(alignment: .leading, spacing: 2) {
                Text(AppLocale.t("subs.p1xRuleShort"))
                    .font(.inter(normalize(13), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Text(AppLocale.t("subsTut.compliance.body"))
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
                        .font(.inter(normalize(16), weight: .black))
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

            grantBlock(label: AppLocale.t("subsTut.block.first"), lines: tier.firstGrant)
            grantBlock(label: AppLocale.t("subsTut.block.monthly"), lines: tier.monthlyGrant)

            Text(tier.note)
                .font(.inter(normalize(11), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.5))
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, normalizeHeight(4))
        }
        .padding(normalize(14))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color(hex: tier.color).opacity(0.06))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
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
            Text(AppLocale.t("subsTut.billing.title"))
                .font(.inter(normalize(10), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(1.5)

            Text(AppLocale.t("subsTut.billing.body"))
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
