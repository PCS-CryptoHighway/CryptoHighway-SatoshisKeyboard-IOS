//
//  PurchaseScreen.swift
//  CryptoHighway
//
//  Purchase-Screen — bağımsız sayfa.
//  Top-Navigator Gold-Count veya Side-Navigator Purchase butonu ile açılır.
//

import StoreKit
import SwiftUI

// MARK: - Tab Enum

enum PurchaseTab: String, CaseIterable {
    case subscriptions = "Subscriptions"
    case gold = "Gold"
    case packs = "Packs"
}

// MARK: - IAP Product IDs

enum SubscriptionProductID: String, CaseIterable {
    case basic    = "com.cryptohighway.sub.basic"
    case premium  = "com.cryptohighway.sub.premium"
    case pro      = "com.cryptohighway.sub.pro"
    case ultimate = "com.cryptohighway.sub.ultimate"
}

let starterPackProductID = "com.cryptohighway.pack.starter"

let allPurchaseProductIDs: [String] = SubscriptionProductID.allCases.map(\.rawValue) + [starterPackProductID]

// MARK: - Main View

struct PurchaseScreen: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var caravanTopupsVM: CaravanTopupsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var iapManager: IAPManager
    @Environment(\.dismiss) var dismiss

    @State var selectedTab: PurchaseTab
    @State private var showStoreGuide = false

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                // Tab Bar
                purchaseTabBar
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(20))

                // Content
                ScrollView(showsIndicators: false) {
                    switch selectedTab {
                    case .subscriptions:
                        SubscriptionsContent()
                    case .gold:
                        GoldContent()
                    case .packs:
                        PacksContent()
                    }
                }
                .padding(.horizontal, normalizeWidth(16))

                // Footer disclaimer
                Text("Subscriptions auto-renew monthly. Cancel anytime in Settings. Virtual items have no real-world value.")
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(.white.opacity(0.3))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(24))
                    .padding(.bottom, normalizeHeight(8))
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $showStoreGuide) {
            StoreGuideModal()
        }
        .task {
            await iapManager.loadProducts(ids: allPurchaseProductIDs)
        }
    }

    // MARK: - Header

    private var purchaseHeader: some View {
        HStack {
            Button {
                hapticFeedback()
                router.pop()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Subscriptions")
                        .font(.inter(normalize(18), weight: .bold))
                }
                .foregroundStyle(.white)
            }

            Spacer()

            HStack(spacing: normalizeWidth(12)) {
                Button {
                    hapticFeedback()
                    router.pushSettings()
                } label: {
                    Image(systemName: "gearshape")
                        .font(.system(size: 18))
                        .foregroundStyle(.white.opacity(0.6))
                }

                Button {
                    hapticFeedback()
                    showStoreGuide = true
                } label: {
                    Image(systemName: "info.circle")
                        .font(.system(size: 18))
                        .foregroundStyle(.brand)
                }
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.vertical, normalizeHeight(12))
    }

    // MARK: - Tab Bar

    private var purchaseTabBar: some View {
        HStack(spacing: 0) {
            ForEach(PurchaseTab.allCases, id: \.self) { tab in
                Button {
                    hapticFeedback()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                        selectedTab = tab
                    }
                } label: {
                    Text(tab.rawValue)
                        .font(.inter(normalize(12), weight: .semibold))
                        .foregroundStyle(selectedTab == tab ? .white : .white.opacity(0.4))
                        .padding(.vertical, normalizeHeight(10))
                        .frame(maxWidth: .infinity)
                        .background {
                            if selectedTab == tab {
                                Capsule()
                                    .fill(.brand.opacity(0.25))
                            }
                        }
                }
            }
        }
        .padding(4)
        .background(
            Capsule().fill(.white.opacity(0.06))
        )
    }
}

// MARK: - Subscriptions Content

private struct SubscriptionsContent: View {
    @EnvironmentObject var iapManager: IAPManager
    @State private var purchaseError: String?
    @State private var showError = false
    @State private var isPurchasing = false
    @State private var showSuccess = false

    private func purchase(_ productID: SubscriptionProductID) {
        guard !isPurchasing else { return }
        isPurchasing = true
        Task {
            guard let product = iapManager.products.first(where: { $0.id == productID.rawValue }) else {
                purchaseError = "Product not available. Please try again later."
                showError = true
                isPurchasing = false
                return
            }
            do {
                guard let transaction = try await iapManager.purchase(product) else {
                    isPurchasing = false
                    return // User cancelled
                }
                // Notify backend about the subscription purchase
                try await PurchaseService.shared.purchaseSubscriptionAsync(
                    storeProductId: productID.rawValue,
                    transactionId: String(transaction.id)
                )
                showSuccess = true
                isPurchasing = false
            } catch {
                purchaseError = error.localizedDescription
                showError = true
                isPurchasing = false
            }
        }
    }

    var body: some View {
        VStack(spacing: normalizeHeight(16)) {
            SubscriptionTierCard(
                tier: "BASIC",
                tierColor: .brand,
                streakBadge: "14-Day Streak",
                title: "Battle Entry Pack",
                price: iapManager.products.first(where: { $0.id == SubscriptionProductID.basic.rawValue })?.displayPrice ?? "$0.99",
                description: "Everything a new Operator needs. 14 days of daily grinding — delivered instantly.",
                firstPurchase: [
                    "3,000 P1X + 30 Gold",
                    "Every equipment in the game at +0 — 1x each",
                    "3x Boost Scroll (+5% forge success)",
                    "3x Copy Scroll (protects sacrifice up to +8)"
                ],
                everyMonth: [
                    "1,000 P1X + 10 Gold",
                    "Every equipment at +0 — 1x each"
                ],
                onSubscribe: { purchase(.basic) }
            )

            SubscriptionTierCard(
                tier: "PREMIUM",
                tierColor: Color(hex: "00BFFF"),
                streakBadge: "378-Day Streak",
                title: "Commander's Legacy",
                price: iapManager.products.first(where: { $0.id == SubscriptionProductID.premium.rawValue })?.displayPrice ?? "$1.99",
                description: "378 days of unbroken streaks. Nearly a year of grinding — or one subscription.",
                firstPurchase: [
                    "30 P1X + 300M Gold",
                    "Every Item at Paragon +0 — 1x each",
                    "3x Boost Scroll + 1x Copy Scroll"
                ],
                everyMonth: [
                    "500M P1X + 5M Gold",
                    "Every Item at +0 — 1x each",
                    "3x Boost Scroll + 1x Copy Scroll"
                ],
                onSubscribe: { purchase(.premium) }
            )

            SubscriptionTierCard(
                tier: "PRO",
                tierColor: Color(hex: "FF8C00"),
                streakBadge: "840-Day Streak",
                title: "Market Founder",
                price: iapManager.products.first(where: { $0.id == SubscriptionProductID.pro.rawValue })?.displayPrice ?? "$8.99",
                description: "840 days — almost 2 years. Every single Item at Paragon +1, including Market Capacity Pass.",
                firstPurchase: [
                    "Every Item at Paragon +1 — 1x each",
                    "Market Capacity Pass at +1",
                    "3x Boost Scroll + 3x Copy Scroll"
                ],
                everyMonth: [
                    "25 P1X + 25M Gold",
                    "Every Item at +1 — 1x each",
                    "5x Boost Scroll + 4x Copy Scroll"
                ],
                onSubscribe: { purchase(.pro) }
            )

            SubscriptionTierCard(
                tier: "ULTIMATE",
                tierColor: Color(hex: "FF0033"),
                streakBadge: "1260-Day Streak",
                title: "Satoshi's Sword",
                price: iapManager.products.first(where: { $0.id == SubscriptionProductID.ultimate.rawValue })?.displayPrice ?? "$44.99",
                description: "3.5 years of streaks. Every Item forged to Paragon 1000. Over a decade of grinding — exponential costs, 25% success rate. The endgame delivered.",
                firstPurchase: [
                    "Every Item at Paragon +500 — 1x each",
                    "The absolute ceiling of power in the game",
                    "10x Boost Scroll + 5x Pre-made Scrolls"
                ],
                everyMonth: [
                    "100 P1X + 100M Gold",
                    "Every Item at Paragon +500 — 1x each",
                    "10x Boost Scroll + 1x Copy Scroll"
                ],
                onSubscribe: { purchase(.ultimate) }
            )

            // LFA Drop Rates
            LFADropRatesSection()

            // Restore Purchases
            Button {
                hapticFeedback()
                Task {
                    try? await AppStore.sync()
                }
            } label: {
                Text("Restore Purchases")
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(.brand)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .stroke(.brand.opacity(0.3), lineWidth: 1)
                    )
            }
        }
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(24))
        .alert("Purchase Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(purchaseError ?? "Unknown error")
        }
        .alert("Success", isPresented: $showSuccess) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Subscription activated successfully!")
        }
    }
}

// MARK: - Subscription Tier Card

private struct SubscriptionTierCard: View {
    let tier: String
    let tierColor: Color
    let streakBadge: String
    let title: String
    var price: String = ""
    let description: String
    let firstPurchase: [String]
    let everyMonth: [String]
    var onSubscribe: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            // Tier header
            HStack {
                Text(tier)
                    .font(.inter(normalize(18), weight: .black))
                    .foregroundStyle(tierColor)

                Spacer()

                Text(streakBadge)
                    .font(.inter(normalize(10), weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        Capsule().fill(tierColor.opacity(0.3))
                    )
            }

            // Title & description
            Text(title)
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(.white)

            Text(description)
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.white.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)

            // First Purchase
            SectionLabel(icon: "🎁", text: "FIRST PURCHASE")
            ForEach(firstPurchase, id: \.self) { item in
                BulletRow(text: item, color: .brand)
            }

            // Every Month
            SectionLabel(icon: "📅", text: "EVERY MONTH")
            ForEach(everyMonth, id: \.self) { item in
                BulletRow(text: item, color: .orange)
            }

            // Subscribe button
            Button {
                hapticFeedback()
                onSubscribe()
            } label: {
                Text(price.isEmpty ? "Subscribe" : "Subscribe — \(price)/mo")
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTabBar)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(tierColor)
                    )
            }
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(.white.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(tierColor.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

// MARK: - Gold Content

private struct GoldContent: View {
    @EnvironmentObject var caravanTopupsVM: CaravanTopupsViewModel
    @EnvironmentObject var userVM: UserViewModel

    var body: some View {
        VStack(spacing: normalizeHeight(12)) {
            ForEach(Array(goldTiers.enumerated()), id: \.offset) { index, tier in
                GoldTierRow(
                    name: tier.name,
                    amount: tier.amount,
                    price: tier.price
                ) {
                    guard index < caravanTopupsVM.gold.count else { return }
                    caravanTopupsVM.buyItem(caravanTopupsVM.gold[index]) {
                        userVM.getUserWallet(forceRefresh: true)
                        userVM.getUserItems(forceRefresh: true)
                    }
                }
            }

            // What is Gold?
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "info.circle")
                        .font(.system(size: 14))
                        .foregroundStyle(.brand)
                    Text("WHAT IS GOLD?")
                        .font(.inter(normalize(12), weight: .bold))
                        .foregroundStyle(.white.opacity(0.6))
                }

                Text("Gold is the secondary currency. Used as Forge refinement cost and as the currency for buying/selling items in the P2P Marketplace. P1X cannot be purchased — it is earned only through gameplay.")
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(.white.opacity(0.4))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, normalizeHeight(16))
        }
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(24))
    }

    private var goldTiers: [(name: String, amount: String, price: String)] {
        [
            ("Gold Tier 1", "1,000 GOLD", "$0.99"),
            ("Gold Tier 2", "5,000 GOLD", "$4.99"),
            ("Gold Tier 3", "25,000 GOLD", "$9.99")
        ]
    }
}

// MARK: - Gold Tier Row

private struct GoldTierRow: View {
    let name: String
    let amount: String
    let price: String
    let action: () -> Void

    var body: some View {
        HStack {
            HStack(spacing: normalizeWidth(12)) {
                // Gold icon
                Text("$")
                    .font(.inter(normalize(20), weight: .black))
                    .foregroundStyle(.colorTabBar)
                    .frame(width: 40, height: 40)
                    .background(
                        Circle().fill(.yellow)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(.white)
                    Text(amount)
                        .font(.inter(normalize(11), weight: .semibold))
                        .foregroundStyle(.yellow.opacity(0.7))
                }
            }

            Spacer()

            Button(action: {
                hapticFeedback()
                action()
            }) {
                Text(price)
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTabBar)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(8))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .fill(.yellow)
                    )
            }
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .fill(.white.opacity(0.04))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(14))
                        .stroke(.yellow.opacity(0.15), lineWidth: 1)
                )
        )
    }
}

// MARK: - Packs Content

private struct PacksContent: View {
    @EnvironmentObject var iapManager: IAPManager
    @State private var purchaseError: String?
    @State private var showError = false
    @State private var isPurchasing = false
    @State private var showSuccess = false

    var body: some View {
        VStack(spacing: normalizeHeight(16)) {
            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                // Header
                HStack {
                    Text("STARTER PACK")
                        .font(.inter(normalize(18), weight: .black))
                        .foregroundStyle(.brand)

                    Spacer()

                    Text("ONE-TIME")
                        .font(.inter(normalize(10), weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            Capsule().fill(.brand.opacity(0.3))
                        )
                }

                Text("Everything you need to start forging and competing.")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.white.opacity(0.6))

                // Items list
                VStack(alignment: .leading, spacing: 8) {
                    PackItem(text: "Chaos Blade (ITM_001) at +0", color: .brand)
                    PackItem(text: "3x Boost Scroll (+5% forge success)", color: .orange)
                    PackItem(text: "3x Copy Scroll (sacrifice replacement)", color: .orange)
                    PackItem(text: "Instant head start for Quantum Forge", color: .brand)
                }

                // Price button
                Button {
                    hapticFeedback()
                    guard !isPurchasing else { return }
                    isPurchasing = true
                    Task {
                        guard let product = iapManager.products.first(where: { $0.id == starterPackProductID }) else {
                            purchaseError = "Product not available."
                            showError = true
                            isPurchasing = false
                            return
                        }
                        do {
                            guard let transaction = try await iapManager.purchase(product) else {
                                isPurchasing = false
                                return // User cancelled
                            }
                            // Notify backend — send Apple product ID as caravanItemId;
                            // backend resolves it via StoreProduct lookup
                            try await PurchaseService.shared.purchaseItemAsync(
                                caravanItemId: starterPackProductID,
                                transactionId: String(transaction.id)
                            )
                            showSuccess = true
                            isPurchasing = false
                        } catch {
                            purchaseError = error.localizedDescription
                            showError = true
                            isPurchasing = false
                        }
                    }
                } label: {
                    Text(iapManager.products.first(where: { $0.id == starterPackProductID })?.displayPrice ?? "$4.99")
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(.colorTabBar)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(14))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .fill(.orange)
                        )
                }
            }
            .padding(normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(.white.opacity(0.04))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .stroke(.brand.opacity(0.2), lineWidth: 1)
                    )
            )
        }
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(24))
        .alert("Purchase Error", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(purchaseError ?? "Unknown error")
        }
        .alert("Success", isPresented: $showSuccess) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Starter Pack purchased successfully! Items have been added to your inventory.")
        }
    }
}

private struct PackItem: View {
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(text)
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(.white.opacity(0.8))
        }
    }
}

// MARK: - LFA Drop Rates

private struct LFADropRatesSection: View {
    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text("LFA DROP RATES")
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(.white.opacity(0.6))

            Text("After every 3.7s Omegatsu sessions, items can drop:")
                .font(.inter(normalize(11), weight: .regular))
                .foregroundStyle(.white.opacity(0.4))

            VStack(spacing: 4) {
                DropRateRow(tier: "Common", subtitle: "Gold, Scrolls", chance: "100%", color: .gray)
                DropRateRow(tier: "Rare", subtitle: "Standard +0 Item", chance: "0.09%", color: Color(hex: "C0C0C0"))
                DropRateRow(tier: "Epic", subtitle: "Any Item at +3 base", chance: "0.009%", color: Color(hex: "FFD700"))
                DropRateRow(tier: "Legendary", subtitle: "Ancient / Primal Ancient", chance: "0.0009%", color: Color(hex: "FF4500"))
            }
            .padding(normalizeWidth(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(.white.opacity(0.03))
            )
        }
        .padding(.top, normalizeHeight(20))
    }
}

private struct DropRateRow: View {
    let tier: String
    let subtitle: String
    let chance: String
    let color: Color

    var body: some View {
        HStack {
            HStack(spacing: 6) {
                Circle().fill(color).frame(width: 8, height: 8)
                Text(tier)
                    .font(.inter(normalize(11), weight: .semibold))
                    .foregroundStyle(.white.opacity(0.7))
                Text("— \(subtitle)")
                    .font(.inter(normalize(10), weight: .regular))
                    .foregroundStyle(.white.opacity(0.4))
            }
            Spacer()
            Text(chance)
                .font(.inter(normalize(11), weight: .bold))
                .foregroundStyle(color)
        }
    }
}

// MARK: - Helpers

private struct SectionLabel: View {
    let icon: String
    let text: String

    var body: some View {
        HStack(spacing: 4) {
            Text(icon)
                .font(.system(size: 12))
            Text(text)
                .font(.inter(normalize(10), weight: .bold))
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.top, 4)
    }
}

private struct BulletRow: View {
    let text: String
    let color: Color

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .padding(.top, 4)
            Text(text)
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(.white.opacity(0.8))
        }
    }
}

// MARK: - Subscriptions Guide Modal

private struct StoreGuideModal: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Button("Done") {
                        dismiss()
                    }
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(.brand)
                    Spacer()
                    Text("Subscriptions Guide")
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                    // Balance spacer
                    Text("Done").opacity(0)
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: normalizeHeight(20)) {
                        guideSection(
                            title: "P1X (PRIMARY CURRENCY)",
                            items: [
                                "P1X is earned ONLY through gameplay (LFA combos, missions)",
                                "P1X CANNOT be purchased with real money",
                                "Used for Forge enhancement costs, market deployments"
                            ]
                        )

                        guideSection(
                            title: "GOLD (SECONDARY CURRENCY)",
                            items: [
                                "Gold can be purchased via Gold Packages",
                                "Used for Forge refinement cost + P2P Marketplace currency",
                                "Also drops from LFA sessions (common-daily)"
                            ]
                        )

                        guideSection(
                            title: "SUBSCRIPTIONS",
                            items: [
                                "Premium: 14-day streak rewards instantly + monthly items",
                                "Pro: 378-day streak rewards + Paragon items monthly",
                                "Ultimate: 1260-day streak rewards + Paragon 1000 items"
                            ]
                        )

                        guideSection(
                            title: "DROP SYSTEM",
                            items: [
                                "After every 3.7s Mugetsu session, items can drop",
                                "0.09% chance: Any Item at Standard +0",
                                "0.009%: Paragon 1000 item (legendary)",
                                "With a subscription, you skip the grind entirely. Every item delivered on day one."
                            ]
                        )

                        guideSection(
                            title: "QUANTUM FORGE",
                            items: [
                                "Upgrade items through 4 tiers: Standard > Paragon > Ancient",
                                "Requires Gold + P1X + sacrifice item + LFA Villain equipped",
                                "Boost Scrolls add +5% success chance (x +25%)",
                                "Copy Scrolls replace sacrifice items (sacrifice replacement)"
                            ]
                        )
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.bottom, normalizeHeight(32))
                }
            }
        }
    }

    @ViewBuilder
    private func guideSection(title: String, items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.inter(normalize(13), weight: .bold))
                .foregroundStyle(.white.opacity(0.5))

            ForEach(items, id: \.self) { item in
                HStack(alignment: .top, spacing: 8) {
                    Text("▸")
                        .font(.system(size: 12))
                        .foregroundStyle(.brand)
                    Text(item)
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(.white.opacity(0.7))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}
