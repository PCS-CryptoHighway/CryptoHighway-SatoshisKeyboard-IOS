//
//  SubscriptionStatus.swift
//  CryptoHighway
//

import SwiftUI

struct SubscriptionStatus: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var subscriptionVM = SubscriptionStatusViewModel()

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            ScrollView(showsIndicators: false) {
                VStack(spacing: normalizeHeight(16)) {
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                    Text("Subscription")
                        .padding(.top, normalizeHeight(20))
                        .font(.inter(normalize(22), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, normalizeWidth(16))

                    if subscriptionVM.isLoading {
                        ProgressView()
                            .tint(.brand)
                            .padding(.top, normalizeHeight(40))
                    } else if let sub = subscriptionVM.subscription, sub.isActive {
                        activeSubscriptionCard(sub)
                            .padding(.horizontal, normalizeWidth(16))
                    } else {
                        noSubscriptionCard
                            .padding(.horizontal, normalizeWidth(16))
                    }

                    if let error = subscriptionVM.errorMessage {
                        Text(error)
                            .font(.inter(normalize(13), weight: .medium))
                            .foregroundStyle(.colorError)
                            .padding(.horizontal, normalizeWidth(16))
                    }

                    Spacer()
                        .frame(height: normalizeHeight(32))
                }
            }
        }
        .onAppear {
            subscriptionVM.fetchActiveSubscription()
        }
        .pageTitle("Subscription")
    }

    // MARK: - Active Subscription Card

    private func activeSubscriptionCard(_ sub: ActiveSubscription) -> some View {
        let isEarlyAdopter = sub.isEarlyAdopterGrant
        return VStack(spacing: normalizeHeight(16)) {
            // Tier badge
            HStack(spacing: normalizeWidth(10)) {
                Image(systemName: "crown.fill")
                    .font(.system(size: normalize(24)))
                    .foregroundStyle(Color.brandGold)

                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    Text(sub.tierName)
                        .font(.inter(normalize(18), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    Text(isEarlyAdopter ? "Active — Early Supporter" : "Active")
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.brand)
                }

                Spacer()
            }

            Divider().background(.colorTextDark.opacity(0.1))

            if isEarlyAdopter {
                // Early adopter grant has no Apple transaction, no expiry,
                // and no auto-renew. Replace expiry/auto-renew rows with a
                // clear lifetime explanation so the user (and Apple
                // reviewer) does not get confused by an empty Manage path.
                // Ryu Etkisi — erken-destekçi ömür-boyu hediyesi bir RELIC
                // gibi konuşur. brandGold BURADA meşru: launch-only, sahiplikten
                // türeyen kazanım (satın-alınabilir değil) — kanona uygun.
                VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                    Text("FOUNDING SUPPORTER")
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                        .tracking(2)
                        .foregroundStyle(Color.brandGold)

                    HStack(alignment: .top, spacing: normalizeWidth(8)) {
                        Image(systemName: "infinity")
                            .font(.system(size: normalize(13), weight: .semibold))
                            .foregroundStyle(Color.brandGold)
                            .shadow(color: Color.brandGold.opacity(0.4), radius: 4)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Lifetime gift from launch")
                                .font(.inter(normalize(14), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                            Text("Granted to early supporters. Does not renew or expire — no Apple subscription is active.")
                                .font(.inter(normalize(12), weight: .regular))
                                .foregroundStyle(.colorTextDark.opacity(0.55))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(normalize(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(14))
                        .fill(Color.brandGold.opacity(0.06))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(14))
                                .strokeBorder(Color.brandGold.opacity(0.2), lineWidth: 1)
                        )
                )
            } else {
                // Paid IAP subscription — show expiry + auto-renew + Apple
                // subscription management deep-link.
                if let expiryDate = sub.expiryDate {
                    HStack {
                        Text("Expires")
                            .font(.inter(normalize(14), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                        Spacer()
                        Text(expiryDate, style: .date)
                            .font(.inter(normalize(14), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                    }
                }

                HStack {
                    Text("Auto-Renew")
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                    Spacer()
                    Text(sub.isAutoRenewing ? "On" : "Off")
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(sub.isAutoRenewing ? .brand : .colorTextDark.opacity(0.5))
                }

                Button {
                    openSubscriptionManagement()
                } label: {
                    HStack {
                        Image(systemName: "gearshape")
                            .font(.system(size: normalize(14), weight: .medium))
                        Text("Manage Subscription")
                            .font(.inter(normalize(14), weight: .semibold))
                    }
                    .foregroundStyle(.colorTextDark)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(14))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Color.brand.opacity(0.15))
                    )
                }
            }
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.colorTextDark.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color.brand.opacity(0.2), lineWidth: 1)
                )
        )
    }

    // MARK: - No Subscription Card

    private var noSubscriptionCard: some View {
        VStack(spacing: normalizeHeight(20)) {
            // Hero — sci-fi crown with orbital rings
            VStack(spacing: normalizeHeight(8)) {
                ZStack {
                    Circle()
                        .stroke(Color.tierAncient.accentBorder(), lineWidth: 0.8)
                        .frame(width: normalize(120), height: normalize(120))
                    Circle()
                        .stroke(Color.tierAncient.opacity(0.3), lineWidth: 1)
                        .frame(width: normalize(86), height: normalize(86))
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.tierAncient.opacity(0.4), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: normalize(40)
                            )
                        )
                        .frame(width: normalize(80), height: normalize(80))
                    Image(systemName: "crown.fill")
                        .font(.system(size: normalize(36), weight: .light))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.brandGold, Color.tierAncient],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: Color.tierAncient.opacity(0.6), radius: 8)
                }

                Text("TIER UPGRADE")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.tierAncient)
                    .tracking(2.5)

                Text("Speed up your progression")
                    .font(.inter(normalize(17), weight: .bold))
                    .foregroundStyle(.colorTextDark)

                Text("Subs grant monthly Gold + Boost Scrolls + equipment. Every upgrade is reachable via gameplay alone — subs only accelerate the climb.")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.55))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, normalizeWidth(8))
            }

            // Tier preview row
            HStack(spacing: normalizeWidth(8)) {
                tierPreview(name: "Basic", color: "94A3B8")
                tierPreview(name: "Premium", color: "60A5FA")
                tierPreview(name: "Pro", color: "F97316")
                tierPreview(name: "Ultimate", color: "EF4444")
            }

            // Compliance footnote — Apple review transparency
            HStack(spacing: 6) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: normalize(11)))
                    .foregroundStyle(Color.brandCyan)
                Text("P1X never sold — only Gold, scrolls, and items.")
                    .font(.inter(normalize(10), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
            }

            VStack(spacing: normalizeHeight(8)) {
                Button {
                    SFXManager.shared.playEnhanced(.action, haptic: .medium)
                    router.pushPurchase(tab: .subscriptions)
                } label: {
                    Text("View Subscriptions")
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(.colorBackgroundDark)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(13))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .fill(
                                    LinearGradient(
                                        colors: [Color.tierAncient, Color.brandGold],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                }

                Button {
                    router.pushTutorials()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "book.closed.fill")
                            .font(.system(size: normalize(11), weight: .semibold))
                        Text("Compare tiers in Tutorials")
                            .font(.inter(normalize(12), weight: .semibold))
                    }
                    .foregroundStyle(.colorTextDark.opacity(0.7))
                }
            }
        }
        .padding(normalizeWidth(18))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.colorTextDark.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color.colorTextDark.opacity(0.08), lineWidth: 1)
                )
        )
    }

    private func tierPreview(name: String, color: String) -> some View {
        VStack(spacing: 4) {
            Circle()
                .fill(Color(hex: color).opacity(0.2))
                .frame(width: normalize(28), height: normalize(28))
                .overlay(
                    Text(name.prefix(1))
                        .font(.dmSans(normalize(13), weight: .black))
                        .foregroundStyle(Color(hex: color))
                )
            Text(name)
                .font(.inter(normalize(9), weight: .bold))
                .foregroundStyle(Color(hex: color))
                .tracking(0.5)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Helpers

    private func openSubscriptionManagement() {
        if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
            UIApplication.shared.open(url)
        }
    }
}

#Preview {
    SubscriptionStatus()
        .environmentObject(AuthViewModel())
        .environmentObject(MainFlowRouter())
}
