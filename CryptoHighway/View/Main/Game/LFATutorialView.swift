//
//  LFATutorialView.swift
//  CryptoHighway
//

import SwiftUI

struct LFATutorialView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var router: MainFlowRouter

    // 2026-05-03 — LFA evrenine açılan sayfalar (info butonu sheet'inin
    // başında nav grid'i olarak gösterilir). Tap → sheet dismiss + delayed
    // push (Sidebar pattern: 0.3s gecikme dismiss animation'ı tamamlasın
    // sonra navigation push).
    private struct LFAPageEntry {
        let title: String
        let subtitle: String
        let icon: String
        let accentHex: String
        let push: (MainFlowRouter) -> Void
    }

    private var lfaPages: [LFAPageEntry] {
        [
            LFAPageEntry(
                title: "LFA Hub",
                subtitle: "Streak Protocol & drop analysis",
                icon: "flame.fill",
                accentHex: "F59E0B",
                push: { $0.pushStreakHub() }
            ),
            LFAPageEntry(
                title: "LFA Equipment",
                subtitle: "Badge slots & loadout",
                icon: "scope",
                accentHex: "2DD4A8",
                push: { $0.pushLFACoreSettings() }
            ),
            LFAPageEntry(
                title: "LFA Laser",
                subtitle: "Masters' yield — harvest hub",
                icon: "bolt.fill",
                accentHex: "60A5FA",
                push: { $0.pushLFALaser() }
            ),
            LFAPageEntry(
                title: "Quantum Forge",
                subtitle: "Item upgrade & forge",
                icon: "sparkles",
                accentHex: "8B5CF6",
                push: { $0.pushQuantumForge() }
            )
        ]
    }

    // tutorialImages array kaldırıldı — Assets.xcassets'te `lfa_tutorial_1..4`
    // resimleri YOKTU; carousel her açılışta 4 boş frame + console'a "No image
    // named lfa_tutorial_X" warn'u atıyordu. Tutorial zaten 7 sectionlu detaylı
    // anlatımla yeterli; carousel placeholder'sız Apple/Stripe-grade minimalism.

    // Plan §60 PASS 8 (2026-04-27) — Text polish: tüm description'lar
    // kısaltıldı, tekrar/gereksiz uzunluk temizlendi. Tutorial netliği
    // korunur; kelime sayısı yarıya iner. Brand: kısa, mono-friendly.
    private let sections: [TutorialSection] = [
        TutorialSection(
            title: "Basics",
            subtitle: "The fundamentals",
            items: [
                TutorialItem(icon: "hand.tap.fill", color: "2DD4A8", title: "Tap", description: "Tap to attack. +1 combo."),
                TutorialItem(icon: "hand.draw.fill", color: "3B82F6", title: "Swipe", description: "Swipe to dash. +3 combo."),
                TutorialItem(icon: "bolt.fill", color: "F59E0B", title: "Build Combo", description: "Stack combo as high as you can.")
            ]
        ),
        TutorialSection(
            title: "Chain Attacks",
            subtitle: "Master the chain",
            items: [
                TutorialItem(icon: "bolt.trianglebadge.exclamationmark.fill", color: "F59E0B", title: "Ultimate", description: "Left button glows 1.9 s. Tap to fire Ultimate — consumes combo."),
                TutorialItem(icon: "scope", color: "8B5CF6", title: "Omegatsu", description: "Right button glows after Ultimate. Tap to enter the 3.7 s boss phase."),
                TutorialItem(icon: "timer", color: "EF4444", title: "Timing", description: "Windows last 1.9 s. Miss it, restart the chain.")
            ]
        ),
        TutorialSection(
            title: "Special Moves",
            subtitle: "Boost your score",
            items: [
                TutorialItem(icon: "bolt.circle.fill", color: "8B5CF6", title: "Onegetsu", description: AppLocale.t("lfa.tutorial.onegetsu.desc")),
                TutorialItem(icon: "star.fill", color: "FFD700", title: "Drops", description: "Omegatsu can drop rare items. Higher combo = better odds."),
                TutorialItem(icon: "chart.line.uptrend.xyaxis", color: "2DD4A8", title: "Score", description: "Combo + actions + timing."),
                // K2 L3 — ekranın en dikkat çekici sayacının el kitabındaki adı.
                // >35 APS eşiği zaten Chain Mechanics'te beyan ediliyordu; burada
                // sayacın KENDİSİ isimlendirilir.
                TutorialItem(icon: "speedometer", color: "2DD4A8", title: "APS — Attacks Per Second", description: "The live counter top-right of the chamber. Human hands only — chains above 35 APS don't rank.")
            ]
        ),
        TutorialSection(
            title: "The Flow",
            subtitle: "Put it together",
            items: [
                TutorialItem(icon: "1.circle.fill", color: "2DD4A8", title: "Step 1 — Combo", description: "Tap and swipe to stack."),
                TutorialItem(icon: "2.circle.fill", color: "F59E0B", title: "Step 2 — Ultimate", description: "Hit the glowing left button."),
                TutorialItem(icon: "3.circle.fill", color: "8B5CF6", title: "Step 3 — Omegatsu", description: "Right button glows. Tap fast."),
                TutorialItem(icon: "4.circle.fill", color: "FFD700", title: "Step 4 — Collect", description: "Earn score, collect drops, repeat.")
            ]
        ),
        TutorialSection(
            title: "Chain Mechanics",
            subtitle: "Why each chain matters",
            items: [
                TutorialItem(icon: "link", color: "2DD4A8", title: "Each Chain = Attempt", description: "Every Omegatsu = +1 chain. Skip a day, chain resets. Effort accumulates."),
                TutorialItem(icon: "chart.bar.xaxis", color: "F59E0B", title: "Feeds Drop Odds", description: "Streak multiplies your Omegatsu taps. Bigger combos, better drop odds — at day 60 every tap hits ×60."),
                TutorialItem(icon: "bolt.fill", color: "EF4444", title: "Multiplies Combos", description: "Omegatsu tap gain × streak day count. ×60 at 60-day streak."),
                TutorialItem(icon: "trophy.fill", color: "FBBF24", title: "Climbs Leaderboard", description: "Biological score ranks. Anti-cheat flags >35 APS — those chains don't rank.")
            ]
        ),
        TutorialSection(
            // G28 — WHY THIS HURTS: el kitabı mekaniği anlatıyordu, TEZİ
            // anlatmıyordu. Copy didaktik değil — yaşananı İSİMLENDİRİR
            // (pedagoji kararı); kapanış cümlesi 1. Kural'ın kendisi [K].
            title: AppLocale.t("lfa.tutorial.hurts.title"),
            subtitle: AppLocale.t("lfa.tutorial.hurts.sub"),
            items: [
                TutorialItem(icon: "waveform.path.ecg", color: "EF4444", title: AppLocale.t("lfa.tutorial.hurts.i1.t"), description: AppLocale.t("lfa.tutorial.hurts.i1.d")),
                TutorialItem(icon: "eye.fill", color: "2DD4A8", title: AppLocale.t("lfa.tutorial.hurts.i2.t"), description: AppLocale.t("lfa.tutorial.hurts.i2.d")),
                TutorialItem(icon: "seal.fill", color: "F59E0B", title: AppLocale.t("lfa.tutorial.hurts.i3.t"), description: "It is going to hurt more. That is the point.")
            ]
        ),
        TutorialSection(
            title: "Drop Rates",
            subtitle: "Omegatsu reward odds",
            items: [
                // Hüküm süpürmesi: merdiven backend gerçeğiyle (lfa.config.ts)
                // birebir hizalandı — iki tier tek satırdaydı, oranlar sapmıştı.
                TutorialItem(icon: "circle.fill", color: "FFD700", title: "Common drop — Gold, Scrolls", description: "100%."),
                TutorialItem(icon: "diamond.fill", color: "3B82F6", title: "Normal drop — Standard item", description: "0.0999%."),
                TutorialItem(icon: "sparkles", color: "8B5CF6", title: "Paragon drop — Paragon item", description: "0.0099%."),
                TutorialItem(icon: "crown.fill", color: "EF4444", title: "Ancient drop — Ancient item", description: "0.0009%."),
                TutorialItem(icon: "crown.fill", color: "FF0000", title: "Primal drop — Primal Ancient item", description: "0.00009%.")
            ]
        ),
        TutorialSection(
            title: "Quantum Forge",
            subtitle: "There is always a 100% path",
            items: [
                TutorialItem(icon: "percent", color: "2DD4A8", title: "Probability First", description: "Forge shows the exact rate before you commit. Cost fixed per level."),
                TutorialItem(icon: "checkmark.seal.fill", color: "2DD4A8", title: "Guaranteed Path", description: "Equal-level sacrifice + 5 Boost Scrolls = 100%."),
                TutorialItem(icon: "arrow.up.forward.circle", color: "F59E0B", title: "Grinding Works", description: "Every upgrade reachable through gameplay. No purchase required.")
            ]
        ),
        TutorialSection(
            title: "Virtual Only",
            subtitle: "Nothing converts to real money",
            items: [
                TutorialItem(icon: "lock.fill", color: "94A3B8", title: "P1X is Gameplay-Only", description: "Earned in play. Cannot be purchased, traded, or exchanged."),
                TutorialItem(icon: "circle.grid.cross.fill", color: "F59E0B", title: "Gold is Virtual", description: "Earnable or purchasable. Used for Forge and marketplace."),
                TutorialItem(icon: "shield.lefthalf.filled", color: "2DD4A8", title: "No Real-World Value", description: "All currencies and items stay inside the game.")
            ]
        )
    ]

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                // Header
                HStack {
                    Text(AppLocale.t("How to Play"))
                        .font(.dmSans(normalize(22), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: normalize(24)))
                            .foregroundStyle(.colorTextDark.opacity(0.5))
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(8))

                // Single scrollable page (carousel kaldırıldı — asset yoktu)
                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(24)) {
                        // 2026-05-03 — LFA universe nav grid (info butonu
                        // sheet'i artık tutorial + tüm LFA sayfalarına shortcut).
                        lfaPagesSection

                        // K2 L3 — COMBO MERDİVENİ: on basamağın tam haritası.
                        // ForEach(ComboTier.allCases) — hiçbir sayı elle
                        // yazılmaz (aralıklar ComboTier.range'den gelir; kaynak
                        // forCombo). Drift imkânsız, LFA mekaniği temassız.
                        comboLadderSection

                        // All sections — direct go to content, no broken hero
                        ForEach(sections, id: \.title) { section in
                            sectionView(section)
                        }

                        // ADIM-6 [39] — okuma bitti, iş başlasın: el kitabının
                        // sonunda oyuna köprü (LFAGame PLAY deseni). YALNIZ
                        // dismiss: el kitabı LFA yüzeylerinin ÜSTÜNDE açılır;
                        // pushLFAPlay çağırmak sekme köküne İKİNCİ LFAPlay
                        // yığardı — Activity'nin iki-ev çökmesiyle aynı sınıf.
                        Button {
                            SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                            dismiss()
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "scope")
                                    .font(.system(size: normalize(13), weight: .bold))
                                Text(AppLocale.t("lfa.tutorial.train"))
                                    .tracking(2)
                            }
                            .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.deepNavy)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(15))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .fill(Color.brandCyan)
                            )
                        }
                        .buttonStyle(LFAPressStyle())
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(12))
                    }
                    .padding(.top, normalizeHeight(8))
                    .padding(.bottom, normalizeHeight(40))
                }
            }
        }
    }

    // MARK: - LFA Universe Pages Section

    /// LFA evrenindeki sayfalara shortcut sunan üst grid. 2x2 layout, her
    /// tile LFALaser dilinde (deep navy gradient + cyan stroke + accent
    /// icon). Tap → sheet dismiss + 0.3s gecikmeyle ilgili push.
    private var lfaPagesSection: some View {
        let accent = Color.brandCyan
        return VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(AppLocale.t("lfa.tutorial.universe"))
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .foregroundStyle(accent)
                    .tracking(2.5)
                Spacer()
            }

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: normalizeWidth(10)),
                    GridItem(.flexible(), spacing: normalizeWidth(10))
                ],
                spacing: normalizeHeight(10)
            ) {
                ForEach(lfaPages.indices, id: \.self) { idx in
                    pageTile(lfaPages[idx])
                }
            }
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    @ViewBuilder
    private func pageTile(_ entry: LFAPageEntry) -> some View {
        let accent = Color(hex: entry.accentHex)
        Button {
            hapticFeedback()
            dismiss()
            // 0.3s — sheet dismiss animation tamamlansın, sonra navigation
            // push (Sidebar handleAction pattern'i ile birebir).
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                entry.push(router)
            }
        } label: {
            VStack(alignment: .leading, spacing: normalizeHeight(10)) {
                ZStack {
                    Circle()
                        .strokeBorder(accent.opacity(0.35), lineWidth: 0.5)
                        .frame(width: normalize(38), height: normalize(38))
                    Image(systemName: entry.icon)
                        .font(.system(size: normalize(16), weight: .semibold))
                        .foregroundStyle(accent)
                        .shadow(color: accent.opacity(0.5), radius: 2)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.title)
                        .font(.inter(normalize(13), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .lineLimit(1)
                    Text(AppLocale.t(entry.subtitle))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.55))
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(normalize(14))
            .background(
                RoundedRectangle(cornerRadius: normalize(14), style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.deepNavy, Color.bgDeepEnd],
                            startPoint: .bottomLeading,
                            endPoint: .topTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: normalize(14), style: .continuous)
                    .strokeBorder(accent.opacity(0.22), lineWidth: 0.5)
            )
        }
        .buttonStyle(LFAPressStyle())
    }

    // MARK: - Combo Ladder (K2 L3)

    /// On basamağın tablosu — tek gerçek ComboTier enum'u (label/range/glow).
    /// Oyun içindeki "1/10" çipinin tam açılımı; merdiveni gören tırmanır.
    private var comboLadderSection: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text(AppLocale.t("Combo Ladder"))
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Text(AppLocale.t("Ten rungs. The chip in the chamber shows yours."))
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
            }

            VStack(spacing: normalizeHeight(4)) {
                ForEach(ComboTier.allCases.filter { $0 != .idle }, id: \.rawValue) { tier in
                    HStack(spacing: normalizeWidth(10)) {
                        Text(tier.rung)
                            .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                            .foregroundStyle(.colorTextDark.opacity(0.45))
                            .frame(width: normalizeWidth(34), alignment: .leading)
                        Text(tier.label)
                            .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                            .foregroundStyle(tier.glow.opacity(0.9))
                            .tracking(1)
                        Spacer()
                        Text(tier.range)
                            .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                            .foregroundStyle(.colorTextDark.opacity(0.55))
                    }
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(6))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .fill(Color.colorBackgroundDark.opacity(0.4))
                    )
                }
            }
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    // MARK: - Section View

    private func sectionView(_ section: TutorialSection) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                // C3 fix (Adım 1) — tutorial yüzeyi TAMAMEN İngilizceydi
                // (NSLocalizedString sayısı: 0; TR cihaz varsayılanı tr iken).
                // Anahtar = İngilizce kaynak metin (repo deseni: "Every name
                // here was typed…"); TR karşılıkları Localizable'da lock-step.
                Text(AppLocale.t(section.title))
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Text(AppLocale.t(section.subtitle))
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
            }

            ForEach(section.items, id: \.title) { item in
                tutorialItemRow(item)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
    }

    // MARK: - Item Row

    private func tutorialItemRow(_ item: TutorialItem) -> some View {
        HStack(alignment: .top, spacing: normalizeWidth(14)) {
            ZStack {
                Circle()
                    .fill(Color(hex: item.color).opacity(0.15))
                    .frame(width: normalizeWidth(44), height: normalizeWidth(44))
                Image(systemName: item.icon)
                    .font(.system(size: normalize(20), weight: .semibold))
                    .foregroundStyle(Color(hex: item.color))
            }

            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text(AppLocale.t(item.title))
                    .font(.inter(normalize(15), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Text(AppLocale.t(item.description))
                    .font(.inter(normalize(13), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.65))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(normalize(14))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .fill(Color.colorBackgroundDark.opacity(0.4))
        )
    }
}

// MARK: - Models

private struct TutorialSection {
    let title: String
    let subtitle: String
    let items: [TutorialItem]
}

private struct TutorialItem {
    let icon: String
    let color: String
    let title: String
    let description: String
}

#Preview {
    LFATutorialView()
        .environmentObject(MainFlowRouter())
}
