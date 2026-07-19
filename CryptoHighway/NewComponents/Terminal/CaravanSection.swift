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
    // 2026-05-04 — Premium aktifse Terminal'deki promo CTA yerine "Premium
    // Active" muhteşem kart gösterilir. SubscriptionStatusVM Profile + Purchase
    // ekranlarında local @StateObject pattern kullanıyor; burada da aynı.
    @StateObject private var subscriptionVM = SubscriptionStatusViewModel()

    // Premium default tab. Gold tab = satılık (PurchaseScreen'e yönlendirir).
    // P1X tab = "earned in gameplay only" açıklayıcı (satılmaz).
    // Items tab = "Coming Soon" (post-launch Gold Auction House).
    @State private var selectedTab: CaravanTab = .premium

    // FAZ-1 — Genesis Founder rail. Görünürlük TAMAMEN server kararı
    // (OFFERS_ENABLED flag + pack.active + 72h pencere + alınmamış olma);
    // flag kapalıyken available:false gelir ve hiçbir şey render olmaz.
    // Shared instance: PnLCelebrationHost ilk-kâr dürtmesi aynı durumu okur.
    @ObservedObject private var founderVM = FounderOfferViewModel.shared

    var body: some View {
        founderOfferRail

        CaravanTabs(selectedTab: $selectedTab)
            .padding(.top, normalizeHeight(12))

        Group {
            switch selectedTab {
            case .premium:
                if subscriptionVM.hasActiveSubscription {
                    premiumActiveCard
                } else {
                    premiumCTA
                }
            case .gold:
                goldCTA
            case .usd:
                p1xEarnedOnlyPlaceholder
            case .items:
                comingSoonPlaceholder
            }
        }
        .onAppear {
            if subscriptionVM.subscription == nil {
                subscriptionVM.fetchActiveSubscription()
            }
            founderVM.fetchIfStale()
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

    // MARK: - Genesis Founder Rail (FAZ-1)
    //
    // Sınırlı pencereli kurucu paketi — amber founder kimliği (premium cyan'dan
    // ayrışır). Kartın kendisi tıklanmaz; yalnız CTA kapsülü satın alır
    // (yanlışlıkla IAP prompt'u açılmaz). Countdown server-authoritative
    // (FounderOfferViewModel.serverOffset), cihaz saati oynatmak işe yaramaz.
    @ViewBuilder
    private var founderOfferRail: some View {
        // Dalga 4 P2 — rail'den satın alımda kart sessizce KAYBOLMAZ:
        // grant-reveal sahnesi (2.2s), sonra acknowledge.
        if founderVM.justPurchased {
            PurchaseSuccessBadge(
                accent: Color(hex: "FACC15"),
                title: "WELCOME TO THE FIRST WAVE",
                subtitle: "Founder Pack unlocked."
            )
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.deepNavy.opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .strokeBorder(Color(hex: "FACC15").opacity(0.5), lineWidth: 1.2)
                    )
            )
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(14))
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                    founderVM.acknowledgePurchaseCelebration()
                }
            }
        } else if let offer = founderVM.offer, offer.available, let pack = offer.pack {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let remaining = founderVM.remainingSeconds(now: context.date)
                // Pencere istemci tarafında da kapandıysa kartı çiz bile.
                if remaining == nil || remaining! > 0 {
                    VStack(spacing: normalizeHeight(10)) {
                        HStack(spacing: normalizeWidth(12)) {
                            // Crown glyph — amber radial
                            ZStack {
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [Color(hex: "FACC15").opacity(0.30), .clear],
                                            center: .center,
                                            startRadius: 0,
                                            endRadius: normalize(24)
                                        )
                                    )
                                    .frame(width: normalize(44), height: normalize(44))
                                Image(systemName: "crown.fill")
                                    .font(.system(size: normalize(20), weight: .black))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [Color(hex: "FBBF24"), Color.brandAmber],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                            }

                            VStack(alignment: .leading, spacing: normalizeHeight(3)) {
                                Text(pack.name.uppercased())
                                    .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                                    .foregroundStyle(Color(hex: "FACC15"))
                                    .tracking(1.2)

                                Text(FounderOfferViewModel.contentsLine(pack))
                                    .font(.inter(normalize(11), weight: .medium))
                                    .foregroundStyle(.colorTextMutedDark2)
                                    .lineLimit(2)

                                if let remaining {
                                    HStack(spacing: normalizeWidth(4)) {
                                        Image(systemName: "hourglass")
                                            .font(.system(size: normalize(9), weight: .bold))
                                        Text("\(FounderOfferViewModel.countdownText(remaining)) LEFT")
                                            .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                                            .tracking(0.8)
                                    }
                                    .foregroundStyle(Color.brandAmber)
                                }
                            }

                            Spacer(minLength: normalizeWidth(8))

                            // CTA — yalnız bu kapsül satın alır.
                            Button {
                                hapticFeedback()
                                founderVM.buy()
                            } label: {
                                Group {
                                    if founderVM.isPurchasing {
                                        ProgressView()
                                            .tint(Color(hex: "020E14"))
                                    } else {
                                        Text(founderVM.displayPrice.isEmpty ? "GET" : founderVM.displayPrice)
                                            .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                                            .tracking(0.5)
                                    }
                                }
                                .foregroundStyle(Color(hex: "020E14"))
                                .padding(.horizontal, normalizeWidth(14))
                                .padding(.vertical, normalizeHeight(9))
                                .background(
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: [Color(hex: "FBBF24"), Color.brandAmber],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                )
                            }
                            .buttonStyle(ScaleButtonStyle())
                            .disabled(founderVM.isPurchasing)
                        }

                        if let error = founderVM.errorMessage {
                            Text(error)
                                .font(.inter(normalize(10), weight: .medium))
                                .foregroundStyle(Color.brandRed.opacity(0.9))
                                .multilineTextAlignment(.center)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(14))
                    .padding(.vertical, normalizeHeight(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .fill(Color.deepNavy.opacity(0.7))
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(16))
                                    .strokeBorder(
                                        LinearGradient(
                                            colors: [
                                                Color(hex: "FACC15").opacity(0.5),
                                                Color.brandAmber.opacity(0.3),
                                            ],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ),
                                        lineWidth: 1.2
                                    )
                            )
                    )
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(14))
                }
            }
        }
    }

    // İçerik satırı + geri sayım helper'ları FounderOfferViewModel'e taşındı
    // (Caravan rail + Founder Peak Card ortak kullanır).

    private var comingSoonPlaceholder: some View {
        VStack(spacing: normalizeHeight(12)) {
            Image(systemName: "sparkles")
                .font(.system(size: normalize(40), weight: .semibold))
                .foregroundStyle(Color.brandCyan.opacity(0.7))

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
                .foregroundStyle(Color.brandCyan.opacity(0.7))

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
                            colors: [Color(hex: "FACC15"), Color.brandAmber],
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
                .foregroundStyle(Color.brandAmber)
                .padding(.top, normalizeHeight(4))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(28))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.deepNavy.opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "FACC15").opacity(0.4),
                                        Color.brandAmber.opacity(0.3),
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

    // MARK: - Premium ACTIVE — "ele geçirme" deneyimi
    //
    // 2026-05-04 — User talebi: "premium aktifken muhteşem görsel deneyim,
    // Terminal'i ele geçirmeli". Multi-tier (Basic / Premium / Pro / Ultimate)
    // aktif subscription için zengin readout: tier-specific renk, crown icon
    // + radial glow, expiry countdown, auto-renew status, manage CTA.
    // Performans: hiç repeatForever animation YOK — static gradient + glow
    // (HoloFrame docstring uyarısı uyarınca AttributeGraph cycle riski sıfır).
    private var premiumActiveCard: some View {
        let sub = subscriptionVM.subscription
        let tierLevel = sub?.tierLevel ?? 0
        let tierName = sub?.tierName ?? "Premium"
        let isAutoRenew = sub?.isAutoRenewing ?? false
        let isGrant = sub?.isEarlyAdopterGrant ?? false

        // Tier renkleri — backend tierLevel'a göre cosmic accent.
        let (primary, secondary): (Color, Color) = {
            switch tierLevel {
            case 4:  return (Color.brandAmber, Color(hex: "FBBF24"))   // Ultimate — gold/amber
            case 3:  return (Color.brandPurple, Color(hex: "C084FC"))   // Pro — purple
            case 2:  return (Color.brandCyan, Color.brandBlue)   // Premium — teal/blue
            default: return (Color.brandMuted, Color(hex: "CBD5E1"))   // Basic / fallback — silver
            }
        }()

        return Button {
            hapticFeedback()
            router.pushSubscriptionStatus()
        } label: {
            VStack(spacing: normalizeHeight(14)) {
                // Hero glyph — büyük crown + concentric ring + radial glow
                ZStack {
                    Circle()
                        .stroke(primary.opacity(0.45), lineWidth: 1)
                        .frame(width: normalize(96), height: normalize(96))

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [primary.opacity(0.35), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: normalize(48)
                            )
                        )
                        .frame(width: normalize(80), height: normalize(80))

                    Image(systemName: "crown.fill")
                        .font(.system(size: normalize(40), weight: .black))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [secondary, primary],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: primary.opacity(0.6), radius: 10)
                }
                .frame(height: normalize(100))

                // HUD wordmark
                Text("PREMIUM ACTIVE")
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .foregroundStyle(primary)
                    .tracking(3)

                // Tier name — büyük HUD title
                Text(tierName.uppercased())
                    .font(.system(size: normalize(28), weight: .black, design: .monospaced))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [secondary, primary],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .tracking(2)

                // Status row: expiry / auto-renew / grant
                HStack(spacing: normalizeWidth(8)) {
                    if let expiryDate = sub?.expiryDate {
                        statusChip(
                            icon: "calendar",
                            text: formattedExpiry(expiryDate),
                            tint: primary
                        )
                    }
                    if isGrant {
                        statusChip(
                            icon: "gift.fill",
                            text: "Early Adopter",
                            tint: secondary
                        )
                    } else {
                        statusChip(
                            icon: isAutoRenew ? "arrow.triangle.2.circlepath" : "exclamationmark.circle",
                            text: isAutoRenew ? "Auto-renew On" : "Auto-renew Off",
                            tint: isAutoRenew ? primary : Color.brandAmber
                        )
                    }
                }
                .padding(.top, normalizeHeight(2))

                // Manage CTA
                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: normalize(11), weight: .bold))
                    Text("MANAGE SUBSCRIPTION")
                        .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                        .tracking(1.5)
                    Image(systemName: "arrow.right")
                        .font(.system(size: normalize(10), weight: .bold))
                }
                .foregroundStyle(Color(hex: "020E14"))
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(10))
                .background(
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [secondary, primary],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .shadow(color: primary.opacity(0.4), radius: 8)
                .padding(.top, normalizeHeight(6))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(28))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                ZStack {
                    // Deep gradient bg — tier'a özel cosmic readout
                    LinearGradient(
                        colors: [
                            primary.opacity(0.18),
                            Color(hex: "020E14").opacity(0.85),
                            primary.opacity(0.10),
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    // Radial accent glow
                    RadialGradient(
                        colors: [primary.opacity(0.20), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: normalize(180)
                    )
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: normalize(16)))
            .overlay(
                RoundedRectangle(cornerRadius: normalize(16))
                    .strokeBorder(
                        LinearGradient(
                            colors: [primary.opacity(0.6), secondary.opacity(0.4)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: primary.opacity(0.25), radius: 18, y: 4)
        }
        .buttonStyle(PrimaryCTAStyle())
    }

    /// Premium-active status chip — ikon + label, tier-tinted capsule.
    private func statusChip(icon: String, text: String, tint: Color) -> some View {
        HStack(spacing: normalizeWidth(4)) {
            Image(systemName: icon)
                .font(.system(size: normalize(9), weight: .bold))
            Text(text)
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .tracking(0.8)
        }
        .foregroundStyle(tint)
        .padding(.horizontal, normalizeWidth(8))
        .padding(.vertical, normalizeHeight(4))
        .background(
            Capsule()
                .fill(tint.opacity(0.12))
                .overlay(Capsule().strokeBorder(tint.opacity(0.4), lineWidth: 0.5))
        )
    }

    /// "expiry → '3 days left' / '21 Mart' okuma.
    private func formattedExpiry(_ date: Date) -> String {
        let interval = date.timeIntervalSinceNow
        let days = Int(interval / 86400)
        if days <= 0 {
            return "Expires today"
        } else if days <= 30 {
            return "\(days) day\(days == 1 ? "" : "s") left"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMM d"
            return "Until \(formatter.string(from: date))"
        }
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
                            colors: [Color.brandCyan, Color.brandBlue],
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
                .foregroundStyle(Color.brandCyan)
                .padding(.top, normalizeHeight(4))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(28))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.deepNavy.opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color.brandCyan.opacity(0.4),
                                        Color.brandBlue.opacity(0.3),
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
