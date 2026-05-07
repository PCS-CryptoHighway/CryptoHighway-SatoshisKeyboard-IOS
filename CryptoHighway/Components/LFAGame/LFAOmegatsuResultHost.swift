//
//  LFAOmegatsuResultHost.swift
//  CryptoHighway
//
//  Chain Complete sonuç overlay'i — minimalist refined design (Apple/Stripe/Linear
//  language). Generous whitespace, hairline borders, monospaced numerics, decisive
//  spring motion. Tier rare ise daha güçlü SFX + haptic kombinasyonu (rareKind).
//
//  Tasarım kararları:
//   • Bolt-icon header KALDIRILDI — tier indicator'ı tek görsel anchor
//   • Sayılar SF Mono (monospacedDigit) — aynı pozisyonda kalır, oynamaz
//   • Background: deep navy + 1px hairline tier renk strok, geniş ama yumuşak shadow
//   • Daily bonus: ince pill, "rozet" değil — bilgi
//   • Item drop: hairline border, tier rengi accent olarak sadece sol kenarda
//   • Entry: opacity 0 → 1 + scale 0.94 → 1 spring(response: 0.4, damping: 0.78)
//   • Exit: opacity 1 → 0 + scale 1 → 0.96 ease-out 0.22s
//

import SwiftUI

struct LFAOmegatsuResultHost: View {
    @EnvironmentObject var lfaStore: LFAStore
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel

    @State private var showOmegatsuResult: Bool = false
    @State private var showItemDrop: Bool = false
    @State private var dropItem: LFADropInfo? = nil
    @State private var dropTier: ItemTier = .standard

    // Plan §41 — tier-specific celebration intensity. Primal/Ancient drop
    // sırasında full-screen tier-renkli flash overlay (~280ms ease-out).
    // Paragon/Normal/Basic için flash YOK — celebration scaled to rarity.
    @State private var tierFlashColor: Color = .clear
    @State private var tierFlashOpacity: Double = 0

    // Plan §29.2 — first-ever streak celebration: extra pulse rendered
    // inside the result modal the very first time the player reaches
    // streak == 1. One-shot, persisted across launches.
    @AppStorage("firstStreakEverShown") private var firstStreakEverShown: Bool = false
    @State private var celebrateFirstStreak: Bool = false

    // Plan §42 + §58 — Try Again brand celebration entegre Chain Complete'in
    // İÇİNE. Plan §58'de sade rewrite: chain orbital ring + sustained glow
    // pulse + multi-layer center badge KALDIRILDI ("çok karışık" feedback).
    // Kalan @State: hero entry bouncy + counter reveal flicker + message.
    @State private var tryAgainMessage: String = ""
    @State private var tryAgainHeroScale: CGFloat = 0.6
    @State private var tryAgainHeroOpacity: Double = 0
    @State private var tryAgainCounterReveal: Bool = false

    // Frame-mogging entry choreography. Hepsi one-shot — sustained motion
    // YOK (Plan §58 dersi). Stroke saat yönünde top-center'dan çizilir,
    // top hairline merkez-dışa açılır, corner gem'ler en son düşer
    // (signature). Score/APS sayılar sayma efektiyle doldurulur.
    @State private var strokeTrim: CGFloat = 0
    @State private var topStripScaleX: CGFloat = 0
    @State private var cornerGemOpacity: Double = 0
    @State private var scoreDisplay: Double = 0
    @State private var apsDisplay: Double = 0

    /// 10 motivational messages — sequential rotation. User brand metnindeki
    /// ana cümlelerin distilled hali (Plan §42.6). Counter sürekli artar,
    /// mesaj listesi modulo ile döner.
    private static let tryAgainMessages: [String] = [
        "Every attempt adds to the chain.",
        "700 attempts. 701 wins. The chain remembers all of them.",
        "617 days of trying transforms reality.",
        "Accumulate effort. Collect the pain.",
        "Lose or win — the answer is the same.",
        "Pain is the essence of the universe — collect it like gold.",
        "Mind set: try again, even if you win.",
        "Laser Focus Again. Always again.",
        "Never give up.",
        "The chain knows.",
    ]

    var body: some View {
        ZStack {
            // Plan §41 — full-screen tier flash overlay. Sadece
            // Primal/Ancient için tetiklenir (tierFlashOpacity > 0).
            // Diğer tier'lar için tamamen invisible (zero render cost).
            if tierFlashOpacity > 0 {
                tierFlashColor
                    .opacity(tierFlashOpacity)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .blendMode(.screen)
            }

            if showOmegatsuResult, let result = lfaStore.omegatsuResult {
                omegatsuResultOverlay(result)
                    .transition(
                        .scale(scale: 0.94)
                        .combined(with: .opacity)
                    )
            }

            if showItemDrop, let drop = dropItem {
                ItemDropPopup(
                    dropType: DropType.from(tier: dropTier),
                    itemName: drop.itemName,
                    tier: dropTier,
                    onDismiss: {
                        SFXManager.shared.play(.dismiss, haptic: .light)
                        withAnimation(.easeOut(duration: 0.22)) {
                            showItemDrop = false
                        }
                        dropItem = nil
                    }
                )
                .zIndex(100)
            }
        }
        .onChange(of: lfaStore.omegatsuResult) { _, result in
            guard let result else { return }

            // Plan §41 — tier-specific celebration intensity. Eski binary
            // (rare/normal) yerine 5 tier ayrı feedback. Primal/Ancient için
            // ayrıca full-screen flash overlay tetiklenir.
            playTierCelebration(tier: result.dropTier)

            // Plan §42 — Try Again counter advance + message rotation.
            // Counter UserDefaults'tan +1, mesaj sequential rotation.
            // Chain Complete pop-up İÇİNDE Try Again katmanı render eder.
            advanceTryAgainState()

            // Plan §42 — Tier-Normal/Basic veya drop-yok için ek SFX katmanı.
            // Rare drop'larda tier celebration zaten cinema-grade, Try Again
            // ek burst yok (overkill önle). Normal/Basic'te yumuşak iki
            // aşamalı: T+0.5 .combo+selection, T+0.85 .tap+light.
            let isRareTier = ["Primal", "Ancient", "Paragon"].contains(result.dropTier)
            if !isRareTier {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.50) {
                    SFXManager.shared.play(.combo, haptic: .selectionChange)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
                    SFXManager.shared.play(.tap, haptic: .light)
                }
            }

            withAnimation(.spring(response: 0.4, dampingFraction: 0.78)) {
                showOmegatsuResult = true
            }

            // Plan §42 — Try Again animation zinciri pop-up entry ile.
            // Hero bouncy spring overshoot + counter reveal flicker + glow
            // pulse sustained inhale/exhale. Chain ring infinite rotation.
            startTryAgainAnimations(result)

            // Plan §29.2 first-streak celebration trigger: only fires when
            // the player's currentStreak == 1 AND we haven't celebrated
            // before on this device.
            if let streak = result.currentStreak, streak == 1, !firstStreakEverShown {
                firstStreakEverShown = true
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                    celebrateFirstStreak = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        celebrateFirstStreak = false
                    }
                }
            }

            // Plan §29.4 retention hook — reschedule the 22 h streak reminder
            // local notification on every chain that advances the streak.
            // Also persist the chain timestamp so MainTabView can show the
            // "!" badge on the Streak tab when today's chain is missing.
            // Reminder gated by user toggle (NotificationsSettingsView →
            // Game Reminders). Defaults to enabled when the flag is unset.
            if let streak = result.currentStreak, streak > 0 {
                let remindersEnabled =
                    (UserDefaults.standard.object(forKey: "lfaStreakRemindersEnabled") as? Bool) ?? true
                if remindersEnabled {
                    LFAStreakReminderScheduler.schedule()
                }
                UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "lfaLastChainTs")
                UserDefaults.standard.set(streak, forKey: "lfaLastChainStreak")
            }

            // Backend cache refresh — chain count + streak için
            signalVM.fetchSignalProgress()

            DispatchQueue.main.asyncAfter(deadline: .now() + 3.2) {
                withAnimation(.easeOut(duration: 0.22)) {
                    showOmegatsuResult = false
                }
                lfaStore.omegatsuResult = nil
                // Drop'un terminal'de Owned olarak görünmesi + GOLD karşılığı
                // satılabilmesi için inventory + pair cache'i tazele.
                // refreshAfterAction wallet + userItems + global notification
                // yapıyor; marketplaceVM.getPairs sunucu tarafında drop için
                // yeni auto-create edilen TradePair'i çekiyor.
                userVM.refreshAfterAction()
                signalVM.fetchSignalProgress()
                marketplaceVM.getPairs()

                if let drop = result.drop {
                    let tier = TierDisplayInfo.from(internalLevel: drop.level).tier
                    self.dropItem = drop
                    self.dropTier = tier
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                        SFXManager.shared.play(.combo, haptic: .selectionChange)
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) {
                            self.showItemDrop = true
                        }
                    }
                }
                // Plan §42 — Try Again katmanı Chain Complete pop-up'ının
                // İÇİNE entegre, ayrı overlay yok. Counter + message
                // rotation pop-up presentation onChange'ında advance ediyor
                // (yukarı, present başlatma sırasında).
            }
        }
    }

    // MARK: - Result Overlay (minimalist refined)

    private func omegatsuResultOverlay(_ result: LFAOmegatsuResult) -> some View {
        let tierAccent = tierColor(result.dropTier)
        let intensity = frameIntensity(result.dropTier)

        return VStack(spacing: 0) {
            // MARK: Tier indicator strip — single hairline at top.
            // Frame-mog: scan-sweep entry (scaleX 0→1 from center). One-shot,
            // 0.55s easeOut at T+0.05. Static after.
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [tierAccent.opacity(0.0), tierAccent, tierAccent.opacity(0.0)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 1.5)
                .frame(maxWidth: normalizeWidth(180))
                .scaleEffect(x: topStripScaleX, y: 1, anchor: .center)

            VStack(spacing: normalizeHeight(20)) {
                // MARK: Tier label + chain # (compact header)
                VStack(spacing: normalizeHeight(6)) {
                    HStack(spacing: normalizeWidth(8)) {
                        Circle()
                            .fill(tierAccent)
                            .frame(width: normalize(6), height: normalize(6))
                        Text(result.dropTier.uppercased())
                            .font(.inter(normalize(11), weight: .black))
                            .foregroundStyle(tierAccent)
                            .tracking(2.5)
                    }

                    Text("CHAIN COMPLETE")
                        .font(.inter(normalize(22), weight: .black))
                        .foregroundStyle(.colorTextDark)
                        .tracking(1)

                    // Chain count duplicate header'dan kaldırıldı — Try Again
                    // band'da `chain #N` capsule olarak tek yerde gösterilir.
                    // UI senkron tek source: resolvedChainCount() helper.
                }
                .padding(.top, normalizeHeight(20))

                // Plan §42 — Try Again brand katmanı (Chain Complete'in
                // İÇİNE entegre). 8 chain link orbital ring + sustained
                // cyan glow pulse + bouncy "TRY AGAIN" hero + rotating
                // motivational message + lifetime attempts counter +
                // "LASER FOCUS AGAIN" tagline footer. Header'dan sonra,
                // stats'tan önce — kart hiyerarşisinin ortasında.
                tryAgainBand
                    .padding(.top, normalizeHeight(2))

                // Plan §29.2 — first-ever-streak celebration capsule.
                // Renders only on the very first streak == 1 result on this
                // device (firstStreakEverShown @AppStorage flag), then never.
                if celebrateFirstStreak {
                    HStack(spacing: normalizeWidth(8)) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: normalize(13), weight: .bold))
                            .foregroundStyle(Color(hex: "F59E0B"))
                            .shadow(color: Color(hex: "F59E0B").opacity(0.6), radius: 8)
                        Text("FIRST STREAK!")
                            .font(.inter(normalize(11), weight: .black))
                            .foregroundStyle(.colorTextDark)
                            .tracking(2)
                        Text("Show up tomorrow to keep it alive")
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                    }
                    .padding(.horizontal, normalizeWidth(14))
                    .padding(.vertical, normalizeHeight(8))
                    .background(
                        Capsule()
                            .fill(Color(hex: "F59E0B").opacity(0.12))
                            .overlay(
                                Capsule()
                                    .strokeBorder(Color(hex: "F59E0B").opacity(0.4), lineWidth: 0.5)
                            )
                    )
                    .transition(.scale.combined(with: .opacity))
                }

                // MARK: Stats row — monospaced, generous spacing.
                // SCORE & PEAK APS are driven by Animatable count-up (0→final
                // over 0.7s easeOut at T+0.35). STREAK is a day count, not a
                // running tally — count-up metaphor would read as life rolling
                // away, so it stays static. If a backend value can't be parsed
                // numerically we fall back to verbatim string (no animation).
                HStack(spacing: 0) {
                    if parsedStatNumber(result.displayScore) != nil {
                        animatedStatColumn(
                            label: "SCORE",
                            value: scoreDisplay,
                            formatter: formatScoreNumber,
                            accent: .colorTextDark
                        )
                    } else {
                        statColumn(
                            label: "SCORE",
                            value: result.displayScore,
                            accent: .colorTextDark
                        )
                    }
                    statDivider
                    if parsedStatNumber(result.peakAPS) != nil {
                        animatedStatColumn(
                            label: "PEAK APS",
                            value: apsDisplay,
                            formatter: formatAPSNumber,
                            accent: Color(hex: "F97316")
                        )
                    } else {
                        statColumn(
                            label: "PEAK APS",
                            value: result.peakAPS,
                            accent: Color(hex: "F97316")
                        )
                    }
                    if let streak = result.currentStreak, streak > 0 {
                        statDivider
                        statColumn(
                            label: "STREAK",
                            value: "\(streak)d",
                            accent: Color(hex: "F59E0B")
                        )
                    }
                }
                .padding(.horizontal, normalizeWidth(16))

                // MARK: Daily streak bonus pill
                if result.isFirstChainOfDay,
                   let reward = result.dailyP1xReward,
                   reward != "0",
                   let rewardNum = Double(reward), rewardNum > 0 {
                    HStack(spacing: normalizeWidth(6)) {
                        Image(systemName: "sparkle")
                            .font(.system(size: normalize(10), weight: .semibold))
                            .foregroundStyle(Color(hex: "2DD4A8"))
                        Text("daily streak bonus")
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.55))
                            .tracking(0.5)
                        Text("+\(formatP1xReward(rewardNum)) P1X")
                            .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                            .foregroundStyle(Color(hex: "2DD4A8"))
                    }
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(6))
                    .background(
                        Capsule()
                            .fill(Color(hex: "2DD4A8").opacity(0.10))
                    )
                }

                // MARK: Item drop card — hairline accent, compact.
                // Accent strip moved from inside the HStack to a background
                // `.overlay(alignment: .leading)` so the HStack snaps to its
                // natural intrinsic height. The previous `.frame(maxHeight:
                // .infinity)` on a sibling Rectangle was propagating up and
                // ballooning the card vertically (visible as a tall empty
                // rounded area behind the drop in screenshots).
                if let drop = result.drop {
                    let itemTier = TierDisplayInfo.from(internalLevel: drop.level).tier
                    HStack(spacing: normalizeWidth(12)) {
                        TierFrameView(tier: itemTier, size: .small) {
                            AsyncImage(url: URL(string: drop.imageUrl)) { image in
                                image.resizable().scaledToFit()
                            } placeholder: {
                                Image(systemName: "shield.fill")
                                    .foregroundStyle(itemTier.nameColor.opacity(0.6))
                            }
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(formatItemName(drop.itemName, level: drop.level))
                                .font(.inter(normalize(13), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                                .lineLimit(1)
                            Text(drop.tierDisplay)
                                .font(.system(size: normalize(10), weight: .semibold, design: .monospaced))
                                .foregroundStyle(itemTier.nameColor.opacity(0.85))
                        }

                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, normalizeHeight(10))
                    .padding(.leading, normalizeWidth(14))
                    .padding(.trailing, normalizeWidth(14))
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .fill(Color.white.opacity(0.02))
                            .overlay(alignment: .leading) {
                                Rectangle()
                                    .fill(itemTier.nameColor)
                                    .frame(width: 2)
                            }
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(10))
                                    .strokeBorder(itemTier.nameColor.opacity(0.18), lineWidth: 0.5)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: normalize(10)))
                    )
                    .padding(.horizontal, normalizeWidth(16))
                }

                // Plan §42 — Brand tagline footer. Kartın en altında,
                // mütevazı, brand identity vurgusu.
                Text("LASER FOCUS AGAIN")
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .foregroundStyle(.colorTextDark.opacity(0.35))
                    .tracking(3)
                    .padding(.top, normalizeHeight(8))

                Color.clear.frame(height: normalizeHeight(4))
            }
            .padding(.bottom, normalizeHeight(20))
        }
        .frame(maxWidth: normalizeWidth(320))
        .background(
            RoundedRectangle(cornerRadius: normalize(18))
                .fill(Color(hex: "0A1128"))
                .overlay(
                    // Frame-mog: tier-color vertical gradient stroke that
                    // draws itself in clockwise from the top-left corner
                    // over 1s. `lineWidth: 0.7` is a hair thicker than the
                    // previous 0.5 — the gradient handles falloff so flat
                    // opacity restraint is no longer needed.
                    RoundedRectangle(cornerRadius: normalize(18))
                        .trim(from: 0, to: strokeTrim)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    tierAccent.opacity(intensity.strokeTop),
                                    tierAccent.opacity(0.08)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 0.7
                        )
                )
                .overlay(
                    cornerGems(accent: tierAccent, show: intensity.showsGems)
                )
                .shadow(color: tierAccent.opacity(0.18), radius: 40, y: 8)
                .shadow(color: .black.opacity(0.5), radius: 20, y: 4)
        )
        .padding(.horizontal, normalizeWidth(28))
        // User: "tıklama alanına erişim asla kapanmamalı". Modal 320pt
        // ekran ortasında 3.2s görünür; bu süre içinde altındaki LFA
        // tap zone'a tap'ler kart tarafından yutuluyordu. Tüm modal
        // pass-through; auto-dismiss zaten var, manuel dismiss kaybı
        // kabul (tap erişimi > manuel dismiss).
        .allowsHitTesting(false)
    }

    /// Outer-card corner signature — 4 small diamond gems, 7pt inset from
    /// each corner, fades in last (T+1.10) as a ceremonial stamp. Only
    /// renders for Paragon/Ancient/Primal (TierFrameView'ın gem dilini
    /// birebir takip — sade tier'lar restraint). Static after appear.
    @ViewBuilder
    private func cornerGems(accent: Color, show: Bool) -> some View {
        if show {
            let gem: CGFloat = normalize(5)
            let inset: CGFloat = normalize(7)
            ZStack {
                VStack {
                    HStack {
                        FrameMogCornerGem(color: accent, size: gem)
                        Spacer()
                        FrameMogCornerGem(color: accent, size: gem)
                    }
                    Spacer()
                    HStack {
                        FrameMogCornerGem(color: accent, size: gem)
                        Spacer()
                        FrameMogCornerGem(color: accent, size: gem)
                    }
                }
                .padding(inset)
            }
            .opacity(cornerGemOpacity)
            .allowsHitTesting(false)
        }
    }

    // MARK: - Plan §58 — Try Again Band (sadeleştirilmiş, pixel-art space-age)

    /// Plan §58 — User feedback: "çok karışık, minimalist ol, milyarder
    /// şirketleri örnek al, uzay çağında pixel-art". Mevcut chain orbital
    /// ring (8 link rotation 10s) + sustained glow pulse + 4-layer center
    /// badge KALDIRILDI — pop-up'ı boğuyordu. Yerine sade pixel-art
    /// hierarchy: hero + mantra + counter + 1px hairline divider.
    private var tryAgainBand: some View {
        let cyan = Color(hex: "2DD4A8")

        return VStack(spacing: normalizeHeight(10)) {
            // Pixel-art hairline divider — sharp 1px cyan line, geometrik
            // dikdörtgen. Space-age CRT/HUD kimliği.
            Rectangle()
                .fill(cyan.opacity(0.55))
                .frame(width: normalizeWidth(40), height: 1)

            // "◇ TRY AGAIN ◇" header — kompakt mono caps
            Text("◇  TRY AGAIN  ◇")
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(cyan)
                .tracking(3)

            // Hero "TRY AGAIN" — 24pt mono (28→24 sadeleştirme), tek shadow
            Text("TRY AGAIN")
                .font(.system(size: normalize(24), weight: .black, design: .monospaced))
                .foregroundStyle(.colorTextDark)
                .tracking(3)
                .shadow(color: cyan.opacity(0.45), radius: 6)
                .scaleEffect(tryAgainHeroScale)
                .opacity(tryAgainHeroOpacity)

            // Rotating motivational message
            Text(tryAgainMessage.isEmpty
                 ? "Every attempt adds to the chain."
                 : tryAgainMessage)
                .font(.system(size: normalize(11), weight: .medium, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(28))
                .opacity(tryAgainHeroOpacity)

            // Chain count counter — UI tek source of truth (Plan §42.11).
            // Pixel-art compact capsule, sharp border 1px.
            HStack(spacing: normalizeWidth(5)) {
                Image(systemName: "link")
                    .font(.system(size: normalize(9), weight: .bold))
                    .foregroundStyle(cyan.opacity(0.75))
                Text("chain #\(resolvedChainCount())")
                    .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                    .foregroundStyle(cyan)
                    .tracking(1)
                    .contentTransition(.numericText())
            }
            .padding(.horizontal, normalizeWidth(10))
            .padding(.vertical, normalizeHeight(4))
            .background(
                Capsule()
                    .fill(cyan.opacity(0.10))
                    .overlay(
                        Capsule()
                            .strokeBorder(cyan.opacity(0.4), lineWidth: 0.5)
                    )
            )
            .scaleEffect(tryAgainCounterReveal ? 1.0 : 0.85)
            .opacity(tryAgainCounterReveal ? 1.0 : 0.0)
        }
    }

    // MARK: - Stat column (reusable)

    private func statColumn(label: String, value: String, accent: Color) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.inter(normalize(9), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(1.5)
            Text(value)
                .font(.system(size: normalize(20), weight: .black, design: .monospaced))
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity)
    }

    private var statDivider: some View {
        Rectangle()
            .fill(.colorTextDark.opacity(0.06))
            .frame(width: 0.5, height: normalize(28))
    }

    /// Stat column with continuous count-up. Driven by an Animatable
    /// `CountingText` so the displayed number interpolates frame-by-frame
    /// during the entry animation, not just at start/end.
    private func animatedStatColumn(
        label: String,
        value: Double,
        formatter: @escaping (Double) -> String,
        accent: Color
    ) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.inter(normalize(9), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(1.5)
            CountingText(
                value: value,
                formatter: formatter,
                font: .system(size: normalize(20), weight: .black, design: .monospaced),
                color: accent
            )
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Helpers

    /// Daily streak P1X bonus için kompakt format (1.5K, 12K, 1.2M).
    private func formatP1xReward(_ value: Double) -> String {
        if value >= 1_000_000 {
            return String(format: "%.1fM", value / 1_000_000)
        } else if value >= 1_000 {
            return String(format: "%.0fK", value / 1_000)
        } else {
            return String(format: "%.0f", value)
        }
    }

    private func tierColor(_ tier: String) -> Color {
        switch tier {
        case "Primal":  return Color(hex: "EF4444")  // refined red
        case "Ancient": return Color(hex: "F97316")  // refined orange
        case "Paragon": return Color(hex: "FBBF24")  // refined gold
        case "Normal":  return Color(hex: "94A3B8")  // refined silver
        case "Basic":   return Color(hex: "64748B")  // muted slate
        default:        return Color(hex: "8B5CF6")  // purple fallback
        }
    }

    /// Frame-mogging tier intensity. Stroke gradient top opacity + corner
    /// gem opacity scale with rarity. Bottom-of-stroke opacity stays 0.08
    /// across all tiers — restraint anchor. Normal/Basic get NO corner
    /// gems (showsGems=false) — TierFrameView dilini birebir takip ediyoruz.
    private func frameIntensity(_ tier: String) -> (strokeTop: Double, gemOpacity: Double, showsGems: Bool) {
        switch tier {
        case "Primal":  return (0.70, 0.95, true)
        case "Ancient": return (0.60, 0.90, true)
        case "Paragon": return (0.55, 0.85, true)
        case "Normal":  return (0.40, 0.0, false)
        case "Basic":   return (0.30, 0.0, false)
        default:        return (0.40, 0.0, false)
        }
    }

    /// Parses a backend-formatted stat string ("1,234", "13", "42.5") into a
    /// Double. Returns nil if the result has no digits — caller falls back
    /// to verbatim string display in that case.
    private func parsedStatNumber(_ s: String) -> Double? {
        let cleaned = s.filter { $0.isNumber || $0 == "." }
        guard !cleaned.isEmpty else { return nil }
        return Double(cleaned)
    }

    /// SCORE format — thousand separator, no decimals. Locale fixed to
    /// en_US_POSIX so the comma separator is consistent regardless of
    /// device locale (rest of the modal copy is English).
    private func formatScoreNumber(_ v: Double) -> String {
        let n = Int(v.rounded())
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.locale = Locale(identifier: "en_US_POSIX")
        return nf.string(from: NSNumber(value: n)) ?? "\(n)"
    }

    /// PEAK APS format — plain integer. Backend sends small values (single
    /// or double digit), no grouping needed.
    private func formatAPSNumber(_ v: Double) -> String {
        return "\(Int(v.rounded()))"
    }

    // MARK: - Plan §41 — Tier-Specific Celebration

    /// Tier'a göre 5 ayrı SFX + haptic + flash kompozisyonu. Primal'da
    /// triple-burst haptic ve cinema-grade red flash; Basic'te sadece
    /// soft tap. Player rarity'yi sayı görmeden önce hisseder.
    private func playTierCelebration(tier: String) {
        switch tier {
        case "Primal":
            // Cinema-grade — triple haptic burst + .rare SFX + red flash
            SFXManager.shared.play(.rare, haptic: .heavy)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                SFXManager.shared.haptic(.heavy)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                SFXManager.shared.haptic(.successPop)
            }
            triggerTierFlash(color: Color(hex: "EF4444"), peak: 0.42)

        case "Ancient":
            // Heavy + late successPop + orange flash
            SFXManager.shared.play(.rare, haptic: .heavy)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
                SFXManager.shared.haptic(.successPop)
            }
            triggerTierFlash(color: Color(hex: "F97316"), peak: 0.32)

        case "Paragon":
            // .rare SFX + clean successPop (önceki davranışa yakın)
            SFXManager.shared.play(.rare, haptic: .successPop)

        case "Normal":
            SFXManager.shared.play(.success, haptic: .medium)

        default:  // "Basic" veya bilinmeyen
            SFXManager.shared.play(.success, haptic: .light)
        }
    }

    /// Full-screen tier-renkli flash. ~80ms ease-in peak, ~320ms ease-out
    /// fade. Total 400ms — modal entry'sini ezmez (ki o 400ms spring).
    private func triggerTierFlash(color: Color, peak: Double) {
        tierFlashColor = color
        withAnimation(.easeIn(duration: 0.08)) {
            tierFlashOpacity = peak
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
            withAnimation(.easeOut(duration: 0.32)) {
                tierFlashOpacity = 0
            }
        }
    }

    // MARK: - Plan §42 — Try Again State Advance + Animation

    /// Mesaj rotation pointer +1, sequential dolaş. Lifetime attempt
    /// counter kavramı KALDIRILDI — kullanıcı UI'ın her yerinde aynı
    /// chain count görsün diye (TopNavigatorBar + StreakHub + pop-up
    /// tek source of truth). Pop-up counter chain count'a aligned.
    private func advanceTryAgainState() {
        let indexKey = "lfaTryAgainMessageIndex"
        let nextIndex = UserDefaults.standard.integer(forKey: indexKey) + 1
        UserDefaults.standard.set(nextIndex, forKey: indexKey)
        tryAgainMessage = Self.tryAgainMessages[nextIndex % Self.tryAgainMessages.count]
    }

    /// Chain count single source of truth. Önce WS payload'tan
    /// (`result.currentChainCount`) dener (anti-cheat flagged user için
    /// nil olabilir); fallback: backend HTTP cache `signalVM.signalProgress`.
    /// Bu pop-up + TopNavigatorBar + StreakHub aynı sayıyı gösterir.
    private func resolvedChainCount() -> Int {
        if let result = lfaStore.omegatsuResult,
           let chain = result.currentChainCount, chain > 0 {
            return chain
        }
        return signalVM.signalProgress?.currentChainCount ?? 0
    }

    /// Plan §58 — Sade rewrite: sustained pulse + chain ring rotation
    /// kaldırıldı. Sadece hero bouncy spring + counter reveal flicker.
    /// 120fps korumalı (sustained `repeatForever` animation kalmadı).
    ///
    /// Frame-mogging extend: top hairline scan-sweep, outer stroke draw-in,
    /// score/APS count-up, corner gem signature. Hepsi one-shot, delay
    /// chain'i pop-up'ın spring entry'sinin üstüne katmanlanır.
    private func startTryAgainAnimations(_ result: LFAOmegatsuResult) {
        // Reset (önceki pop-up state'i taşmasın)
        tryAgainHeroScale = 0.6
        tryAgainHeroOpacity = 0
        tryAgainCounterReveal = false
        strokeTrim = 0
        topStripScaleX = 0
        cornerGemOpacity = 0
        scoreDisplay = 0
        apsDisplay = 0

        // T+0.05: top hairline scaleX 0→1 (merkez-dışa)
        withAnimation(.easeOut(duration: 0.55).delay(0.05)) {
            topStripScaleX = 1
        }
        // T+0.10: outer stroke trim 0→1 (saat yönünde top-center'dan)
        withAnimation(.easeOut(duration: 1.0).delay(0.10)) {
            strokeTrim = 1
        }
        // T+0.30: Hero bouncy spring entry — overshoot
        withAnimation(.spring(response: 0.42, dampingFraction: 0.55).delay(0.30)) {
            tryAgainHeroScale = 1.0
            tryAgainHeroOpacity = 1.0
        }
        // T+0.35: SCORE / PEAK APS count-up — Animatable Double interpolasyonu
        let scoreFinal = parsedStatNumber(result.displayScore) ?? 0
        let apsFinal = parsedStatNumber(result.peakAPS) ?? 0
        withAnimation(.easeOut(duration: 0.7).delay(0.35)) {
            scoreDisplay = scoreFinal
            apsDisplay = apsFinal
        }
        // T+0.55: chain #N counter reveal flicker
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6).delay(0.55)) {
            tryAgainCounterReveal = true
        }
        // T+1.10: corner gem signature lands last (Paragon+ only)
        let intensity = frameIntensity(result.dropTier)
        if intensity.showsGems {
            withAnimation(.easeOut(duration: 0.35).delay(1.10)) {
                cornerGemOpacity = intensity.gemOpacity
            }
        }
    }
}

// CountingText + FrameMogCornerGem moved to
// Components/Common/FrameMogPrimitives.swift — shared across all LFA
// "frame mogged" pop-ups (drop locked banner, item drop refined card,
// achievement celebration). Same visual language, single source.
