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
            Color.colorTabBar
                .ignoresSafeArea()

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
    }

    // MARK: - Active Subscription Card

    private func activeSubscriptionCard(_ sub: ActiveSubscription) -> some View {
        let isEarlyAdopter = sub.isEarlyAdopterGrant
        return VStack(spacing: normalizeHeight(16)) {
            // Tier badge
            HStack(spacing: normalizeWidth(10)) {
                Image(systemName: "crown.fill")
                    .font(.system(size: normalize(24)))
                    .foregroundStyle(Color(hex: "FFD700"))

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
                HStack(alignment: .top, spacing: normalizeWidth(8)) {
                    Image(systemName: "infinity")
                        .font(.system(size: normalize(13), weight: .semibold))
                        .foregroundStyle(.brand)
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
        VStack(spacing: normalizeHeight(16)) {
            Image(systemName: "star.slash")
                .font(.system(size: normalize(40)))
                .foregroundStyle(.colorTextDark.opacity(0.3))

            Text("No Active Subscription")
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text("Subscribe to unlock premium features and boost your experience.")
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(16))

            Button {
                router.pushPurchase(tab: .subscriptions)
            } label: {
                Text("Subscribe Now")
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(14))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Color.brand)
                    )
            }
        }
        .padding(normalizeWidth(20))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.colorTextDark.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(Color.colorTextDark.opacity(0.08), lineWidth: 1)
                )
        )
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
