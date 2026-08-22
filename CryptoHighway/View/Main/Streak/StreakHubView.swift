//
//  StreakHubView.swift
//  CryptoHighway
//
//  Main-Navigator en sağ tab — günlük LFA alışkanlık panosu.
//  Streak = günde en az 1 kez LFA Omegatsu tamamlamak.
//  Backend: GET /intel/progress (SignalViewModel.fetchSignalProgress).
//

import SwiftUI

// MARK: - Palet (LFACore ile uyumlu)

private enum StreakPalette {
    static let bgDeepStart = Color.deepNavy
    static let bgDeepEnd   = Color.bgDeepEnd
    static let laserCyan   = Color.brandCyan
    static let laserBlue   = Color.brandBlue
    static let focusHeat   = Color.brandAmber     // amber — canlı streak
    static let flameRed    = Color.brandRed     // kırık / risk
    static let flowPurple  = Color.brandPurple
    static let textBright  = Color.textBright
    static let textMuted   = Color.brandMuted
}

struct StreakHubView: View {
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var router: MainFlowRouter
    /// Bağlamsal tutorial — ilk Streak girişinde coachmark turu + header ⓘ replay.
    @EnvironmentObject var coachmark: TutorialCoordinator
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel
    // NOTE: LFAStore env-object kasten alınmıyor. WS lfa:state_update her
    // saniye rawCombo'yu güncelliyor → bu sayfa ile birleşince AttributeGraph
    // cycle + /intel/progress stampede oluyordu. Drop analysis artık sadece
    // streak çarpanını gösterir; live combo Activity tab'ında zaten görünür.

    /// Detaylı tutorial sheet — sağ üstteki info butonu açar.
    @State private var showTutorial: Bool = false
    @State private var streakPulse: Bool = false
    /// Seremoni ile kutlanmış EN YÜKSEK streak milestone.
    ///
    /// 2026-08-11 — İKİ ONARIM:
    /// (1) Eskiden `@State`di: uygulama yeniden açılınca sıfırlanıyordu, yani
    ///     tekrar-koruması uçucuydu.
    /// (2) Asıl hata tetikleyicideydi — streak SUNUCUDA, günün ilk isteğinde
    ///     artıyor; `/intel/progress`'in İLK cevabı zaten artmış değeri taşıyor
    ///     → `onChange`'de `old == nil` → `guard let oldVal = old, oldVal > 0`
    ///     düşüyor → seremoni HİÇ ateşlenmiyordu. Oyuncu 7., 30., 90. gününü
    ///     uygulamayı gece yarısı açık tutmadıkça asla göremiyordu.
    /// Çözüm: kutlama artık oturum-içi `old`a değil, KALICI olarak kutlanmış
    /// en yüksek basamağa karşı ölçülür.
    @AppStorage("streak.milestone.celebrated") private var lastMilestonePosted: Int = 0
    /// İlk gözlemde geçmişe dönük kutlama YAPILMAZ — yalnız zemin kaydedilir.
    /// (Kurulumdan sonraki ilk açılışta 500 günlük oyuncuya 365 seremonisi
    /// patlatmak sahte kutlamadır; kutlama ancak GERÇEK geçişte olur.)
    @AppStorage("streak.milestone.seeded") private var milestoneSeeded: Bool = false
    // Ryu Etkisi — ekran girişinde tek-atış chrome reveal: kuşanılan doktrin
    // accent'i header hairline'da belirir. Kuşanma yoksa katman hiç render
    // olmaz → mevcut çıplak görünüm BİREBİR korunur.
    // Streak sayıları/mekaniği/gesture'ı HİÇ değişmez; yalnız görsel chrome.
    @State private var chromeRevealed: Bool = false

    // Ryu Etkisi — kuşanılan doktrin LFA ritüelinin kalbinde konuşur:
    // streak halosu doktrin renginde yanar, kilometre taşı geçişi doktrin
    // sesiyle mühürlenir, felsefe satırı hero'nun altında durur. @AppStorage
    // equip frekansında yazılır (tap frekansı DEĞİL); kuşanma yoksa mevcut
    // amber davranış bit-for-bit korunur (self-gating).
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    // 15s polling ve WS rawCombo onChange'i kaldırıldı: birlikte network
    // stampede (/intel/progress 20+ paralel timeout) + AttributeGraph cycle
    // üretiyorlardı. Re-sync artık event-driven (gameActionPerformed).
    // syncPulse/lastSyncDate state'leri ile liveStatusFooter da bu refactor'da
    // kaldırıldı (silent footer ekrana minimum eklenti yapıyordu).

    var body: some View {
        ZStack(alignment: .top) {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")
                    .overlay(alignment: .trailing) {
                        CoachmarkReplayButton(screen: .streak)
                            .padding(.trailing, normalizeWidth(12))
                    }

                // 2026-05-04 — LFA pages cross-page sticky pair-card.
                LFAModeStickyHeader(currentMode: .hub)

                // 2026-05-04 — Terminal pattern parite: StarfieldBackdrop ve
                // sarmalayan ZStack(.top) kaldırıldı.
                ScrollViewReader { proxy in
                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        // Page header — HUD title + info button
                        streakPageHeader
                            .padding(.top, normalizeHeight(8))

                        streakHero
                            .padding(.top, normalizeHeight(8))
                            .coachmarkAnchor("streak.hero")

                        // Gün sınırı hero'nun HEMEN ALTINDA: oyuncunun "bugün
                        // ne kadar vaktim kaldı" sorusu ekranın tepesinde
                        // cevaplanır (referans analizi G40 — geri sayım
                        // checklist'in tepesinde duruyor, dibinde değil).
                        dayBoundaryLine

                        chainsAndBonusRow

                        dropAnalysisCard
                            .id("streak.drop")
                            .coachmarkAnchor("streak.drop")

                        streakFramesShowcase

                        statsRow

                        howToCard

                        playButton
                            .padding(.top, normalizeHeight(8))
                            .id("streak.play")
                            .coachmarkAnchor("streak.play")

                        Spacer(minLength: normalizeHeight(40))
                    }
                    .padding(.horizontal, normalizeWidth(16))
                }
                .refreshable {
                    triggerSyncedRefresh()
                }
                .onChange(of: coachmark.scrollToken) { _, _ in
                    guard coachmark.activeScreen == .streak,
                          let sid = coachmark.currentStep?.scrollID else { return }
                    withAnimation(.easeInOut(duration: 0.35)) {
                        proxy.scrollTo(sid, anchor: .center)
                    }
                }
                }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            triggerSyncedRefresh()
            // Plan §59 — Page title sol-üst Top-Navigator'un yukarısında.
            router.pageTitle = "LFA Hub"
            // Ryu Etkisi — chrome accent'i oturumda TEK kez içeri açılır (yalnız
            // doktrin kuşanılmışsa). Guard !chromeRevealed → tab yeniden
            // göründüğünde tekrar tetiklenmez. Mekaniğe/sayıya temas yok.
            if worn != nil && !chromeRevealed {
                withAnimation(.easeOut(duration: 0.7)) {
                    chromeRevealed = true
                }
            }
            if !disclaimerVM.showFirstLaunchModal {
                coachmark.startIfNeeded(.streak)
            }
        }
        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, showing in
            if !showing { coachmark.startIfNeeded(.streak) }
        }
        // Event-driven re-sync — Omegatsu / streak claim sonrası tek fetch.
        // 15s polling YOK, WS rawCombo dependency YOK (cycle + stampede risk).
        .onReceive(NotificationCenter.default.publisher(for: .gameActionPerformed)) { _ in
            triggerSyncedRefresh()
        }
        .onChange(of: signalVM.signalProgress?.currentStreak) { old, new in
            guard let new, new > 0, old != new else { return }
            // Şiddet-ölçekleme (PnLCelebration DNA): kilometre taşı (tier
            // eşiği / anlamlı gün) +1 günden AĞIR mühürlenir; normal gün
            // mevcut yumuşak fısıltıda kalır. Milestone'da doktrin sesi.
            // Kanonik merdiven TEK KAYNAKTAN (StreakTier.milestones) okunur —
            // bu dosyada iki kez elle yazılan [7,30,100,316,640,1000] dizisi
            // signalLevel'in KOZMETİK eşiklerini (316/640) kutluyordu.
            let milestones = StreakTier.milestones
            // Ulaşılmış en yüksek basamak; `old`a bağlı DEĞİL.
            let reachedNow = milestones.last(where: { new >= $0 })
            let crossed = (reachedNow ?? 0) > lastMilestonePosted
            withAnimation(.spring(response: 0.25, dampingFraction: 0.5)) {
                streakPulse = true
            }
            if crossed {
                // Celebration Hierarchy — streak KİLOMETRE TAŞI artık 0.25s pulse
                // değil, TAM AchievementCelebrationHost seremonisinden geçer (burst
                // ışınları + worn.sting + uzun dwell + MILESTONE eyebrow). Yalnız
                // GERÇEK in-session geçişte (old>0) — ilk yüklemede false-fire yok.
                // Ses/haptik AUTHORITY seremonidedir; local sting/haptic ÇİFTLENMEZ.
                if !milestoneSeeded {
                    // İlk gözlem: zemini kaydet, geçmişe dönük kutlama yapma.
                    milestoneSeeded = true
                    lastMilestonePosted = reachedNow ?? 0
                } else if let reached = reachedNow, reached > lastMilestonePosted {
                    lastMilestonePosted = reached   // kalıcı re-post guard
                    let payload = AchievementUnlockPayload(
                        id: "streak-milestone-\(reached)",
                        title: "\(reached)-DAY STREAK",
                        description: AppLocale.t("streak.sustainedFocus"),
                        categoryColor: worn?.accentHex ?? "35E0FF",
                        icon: "flame.fill",
                        headerLabel: AppLocale.t("streak.header.milestone"),
                        isMilestone: true
                    )
                    NotificationCenter.default.post(name: .achievementUnlocked, object: payload)
                } else {
                    // Seremoni yolu yok (ilk-yükleme veya tekrar) — sade local geri bildirim.
                    SFXManager.shared.haptic(.heavy)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                        if let worn {
                            SFXManager.shared.playEnhanced(worn.sting, haptic: .successPop)
                        } else {
                            SFXManager.shared.haptic(.successPop)
                        }
                    }
                }
            } else {
                SFXManager.shared.haptic(.medium)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    streakPulse = false
                }
            }
        }
        .sheet(isPresented: $showTutorial) {
            StreakTutorialSheet()
        }
    }

    // MARK: - Page Header (title + info button)

    private var streakPageHeader: some View {
        HStack(alignment: .center, spacing: normalizeWidth(8)) {
            Image(systemName: "flame.fill")
                .font(.system(size: normalize(13), weight: .bold))
                .foregroundStyle(StreakPalette.focusHeat)

            Text(AppLocale.t("streak.hub.protocol"))
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(StreakPalette.focusHeat)
                .tracking(2.5)

            Spacer()

            Button {
                hapticFeedback()
                showTutorial = true
            } label: {
                Image(systemName: "info.circle")
                    .font(.system(size: normalize(18), weight: .regular))
                    .foregroundStyle(StreakPalette.textMuted)
                    .frame(width: normalize(28), height: normalize(28))
                    .background(
                        Circle()
                            .fill(StreakPalette.bgDeepEnd.opacity(0.5))
                            .overlay(
                                Circle()
                                    .strokeBorder(StreakPalette.textMuted.opacity(0.15), lineWidth: 0.5)
                            )
                    )
            }
            .buttonStyle(LFAPressStyle())
        }
        // Ryu Etkisi — HUD başlığının altında kuşanılan doktrin accent'i ince
        // bir çizgi olarak SOLDAN sağa açılır (tek-atış scaleEffect, GPU-only).
        // Kuşanma yoksa çizgi hiç render olmaz → başlık BİREBİR mevcut amber
        // görünümünde kalır. Kopya/layout değişmez, üstüne katman.
        .overlay(alignment: .bottomLeading) {
            if let worn {
                Capsule()
                    .fill(worn.accent)
                    .frame(width: normalizeWidth(54), height: normalize(2))
                    .shadow(color: worn.accent.glowShadow(), radius: chromeRevealed ? 5 : 0)
                    .scaleEffect(x: chromeRevealed ? 1 : 0, anchor: .leading)
                    .opacity(chromeRevealed ? 0.85 : 0)
                    .offset(y: normalizeHeight(9))
                    .allowsHitTesting(false)
            }
        }
    }

    /// SignalProgress fetch — onAppear + gameActionPerformed event'inde.
    private func triggerSyncedRefresh() {
        signalVM.fetchSignalProgress()
    }

    // MARK: - Hero: Current Streak

    private var streakHero: some View {
        let streak = signalVM.signalProgress?.currentStreak ?? 0
        // Ryu Etkisi — streak halosu kuşanılan doktrinin renginde yanar
        // (disiplinin en görünür artefaktı senin doktrinin); yoksa amber.
        let color: Color = streak > 0 ? (worn?.accent ?? StreakPalette.focusHeat) : StreakPalette.textMuted

        return VStack(spacing: normalizeHeight(10)) {
            // ZERO LAW (Doktrin 2. Kural) — oyundaki EN BÜYÜK sıfır buradaydı:
            // yeni oyuncu bu ekranı açtığında ortada 80pt siyah mono bir "0"
            // duruyordu, yani vazgeçmenin glifi. Sayaç henüz başlamadıysa
            // rakam değil KELİME basılır.
            // Veri uydurma YOK: streak gerçekten 0 iken "1" yazılmaz —
            // "DAY ONE" der, ki bu bir skor iddiası değil bir eşik bildirimi.
            // Tipografi: kelime 34pt + tracking ile rakam kadar ağır durur;
            // sabit yükseklikli kap (96pt) 0→1 geçişinde layout sıçratmaz.
            Group {
                if streak > 0 {
                    Text("\(streak)")
                        .font(.system(size: normalize(80), weight: .black, design: .monospaced))
                        .contentTransition(.numericText())
                } else {
                    Text(ZeroLaw.dayOne)
                        .font(.system(size: normalize(34), weight: .black, design: .monospaced))
                        .tracking(normalize(7))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
            }
            .frame(height: normalize(96))
            .foregroundStyle(StreakPalette.textBright)
            .shadow(color: color.opacity(streak > 0 ? 0.35 : 0.0), radius: streakPulse ? 28 : 14)
            .scaleEffect(streakPulse ? 1.08 : 1.0)
            .accessibilityLabel(ZeroLaw.daysVoice(streak))

            // 2026-05-05 — Streak tier badge: 1d→T7 entry, 76d+→T1 legendary.
            // Hero page'de büyük (48pt) + halo, achievement signature.
            //
            // ═══ 2026-08-11 — SIFIRDA ROZET ÇİZİLMEZ (ölçümle görüldü) ═══
            //
            // `StreakTier.forStreak` `..<7` dalında `.t7` döndürüyor ve bu
            // dal 0'ı DA kapsıyor: hiç oynamamış oyuncu, "DAY ONE" yazısının
            // hemen altında 48pt bir rank rozeti + halo görüyordu.
            //
            // `StreakBadge.swift`in yorumu bunu "UI placeholder" diye
            // gerekçelendiriyor. O gerekçenin ASIL derdi LAYOUT: 0→1
            // geçişinde ekran sıçramasın. Ama bir rank rozeti bir boşluk
            // dolgusu değil, KAZANILMIŞ bir işarettir. İkisi ayrılır:
            // **yer korunur, işaret çizilmez.**
            //
            // Skil hükmü (`referans/24 §8` — "bir arayüz kararı bir eşiği
            // hareket ettiriyorsa motor konuşur"): kazanılmamış rozet
            // KESİNLİK eşiğini düşürür. `13-esikler`in üçüncü hatası bu
            // sınıftır — *"metnin kendi hatalarıyla seviyeleri kazara
            // DÜŞÜRMEK: eksik yapmak değil, ZARAR vermektir."* Rozet bedava
            // verilirse sonraki HER rozet değersizleşir ve merdivenin
            // tamamı anlamını yitirir.
            //
            // Bu, hemen üstteki ZeroLaw kararının birebir ikizidir: orada
            // "vazgeçmenin glifi" (80pt 0) söküldü; burada "kazanılmamışın
            // glifi" sökülüyor. Aynı doktrin, aynı ekran.
            Group {
                if streak > 0 {
                    StreakBadgeView(streak: streak, size: normalize(48), showHalo: true)
                } else {
                    // Yer korunur (layout sıçramaz), işaret yok.
                    Color.clear
                }
            }
            .frame(height: normalize(48))

            // ZERO LAW — hero kelimeye düştüğünde alt başlık "DAY ONE / DAY
            // STREAK" tekrarına düşmesin; eşik dili konuşur.
            Text(streak > 0 ? "day streak" : "the chain starts here")
                .font(.inter(normalize(13), weight: .semibold))
                .foregroundStyle(StreakPalette.textMuted)
                .tracking(2)
                .textCase(.uppercase)

            activityStateLabel
                .padding(.top, normalizeHeight(8))

            // Tomorrow's reward preview — motivasyon. Backend formula:
            //   firstChainOfDay → P1X grant = streak × 1000
            // Yarın streak +1 olacağı için (streak + 1) × 1000.
            tomorrowRewardPreview(currentStreak: streak)
                .padding(.top, normalizeHeight(6))

            // Ryu Etkisi — kuşanılan doktrinin felsefesi ritüelin kalbinde
            // (Ryu'nun monk felsefesi); kuşanma yoksa satır render olmaz.
            if let sl = worn {
                Text(sl.doctrineLine)
                    .font(.system(size: normalize(9), weight: .medium, design: .monospaced))
                    .foregroundStyle(sl.accent.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(4))
            }
        }
        .frame(maxWidth: .infinity)
        .authenticCard()
    }

    // MARK: - Activity state label (today / yesterday / broken)

    @ViewBuilder
    private var activityStateLabel: some View {
        let phase = computeActivityPhase()
        HStack(spacing: normalizeWidth(6)) {
            Circle()
                .fill(phase.color)
                .frame(width: 8, height: 8)
            Text(LocalizedStringKey(phase.label))
                .font(.inter(normalize(12), weight: .semibold))
                .foregroundStyle(phase.color)
        }
    }

    private struct ActivityPhase {
        /// Nokta-ANAHTAR (ham dize değil) — SE karne turunda görüldü: bu dört
        /// etiket tek kartta üç Türkçe cümlenin yanında İngilizce duruyordu.
        let label: String
        let color: Color
        // Authenticity D1 (yasa 1,4) — broken faz işareti: ödül önizlemesi
        // bu bayraktan dürüst hesap yapar (backend streak henüz resetlenmemiş
        // olabilir; broken'da gerçek yarınki ödül 1K'dır).
        var broken: Bool = false
    }

    @ViewBuilder
    private func tomorrowRewardPreview(currentStreak: Int) -> some View {
        // ÖDENMEYECEK PARA VAAT EDİLMEZ (2026-08-12, ADIM 5 — denetimin en
        // ağır güven bulgusu: eşik 2 vs 9).
        //
        // Bu satır her açılışta "Yarınki zincir: +NK P1X" yazıyordu — MİSAFİRE
        // ve BAĞLI-AMA-DOĞRULANMAMIŞ hesaba da. Oysa ödeme hattı o iki hâlde
        // `dailyP1xReward = '0'` bırakıyor (mission.progress.service.ts:187-196):
        // seri ilerler, para ÖDENMEZ. Yani ekran, sunucunun ödemeyeceği bir
        // parayı HER GÜN vaat ediyordu. Her gün tekrarlanan bir vaat, her gün
        // tekrarlanan bir kırılmadır.
        //
        // Karar istemcide TÜRETİLMEZ — sunucu `dailyRewardEligible` ile söyler.
        // Alan yoksa (eski sunucu) vaat BASILMAZ: susmak, yanlış vaatten iyidir.
        let eligible = signalVM.signalProgress?.dailyRewardEligible
        // Authenticity D1 (yasa 1,4) — streak kırıkken (currentStreak+1)×1K
        // vaadi gerçek dışıydı; broken fazda nextStreak=1 ile hesapla.
        let broken = computeActivityPhase().broken
        let nextStreak = broken ? 1 : currentStreak + 1
        let rewardK = nextStreak // streak × 1000 P1X → K cinsinden = streak
        HStack(spacing: normalizeWidth(4)) {
            Image(systemName: "sparkles")
                .font(.system(size: normalize(10), weight: .bold))
                .foregroundStyle(StreakPalette.laserCyan.opacity(0.7))
            if eligible == true {
                Text(LocalizedStringKey(broken ? "streak.reward.restart" : "streak.reward.tomorrow"))
                    .font(.dmSans(normalize(11), weight: .medium))
                    .foregroundStyle(StreakPalette.textMuted)
                Text(verbatim: "+\(rewardK)K P1X")
                    .font(.inter(normalize(11), weight: .bold))
                    .foregroundStyle(StreakPalette.laserCyan)
            } else {
                // Uygun DEĞİL ya da bilinmiyor: zincirin saydığı DOĞRU, ödemenin
                // beklediği DOĞRU — sayı yok, çünkü sayı bu hesaba ödenmeyecek.
                Text(LocalizedStringKey("streak.reward.pending"))
                    .font(.dmSans(normalize(11), weight: .medium))
                    .foregroundStyle(StreakPalette.textMuted)
            }
        }
    }

    private func computeActivityPhase() -> ActivityPhase {
        guard let dateString = signalVM.signalProgress?.lastActiveDate,
              let lastActive = Self.iso8601Formatter.date(from: dateString)
                  ?? Self.fallbackDateFormatter.date(from: dateString) else {
            // ZERO LAW — "Never active" bir yokluk damgasıdır ("hiç"), doktrin
            // dilinde vazgeçmenin akrabası. Eşik dili: henüz başlamadın.
            return ActivityPhase(label: "streak.phase.dayOne", color: StreakPalette.textMuted)
        }

        // K1 (2026-08-12) — GÜN FARKI SUNUCUNUN TAKVİMİNDEN OKUNUR.
        //
        // Eskiden `Self.gregorian` (CİHAZIN yerel saat dilimi) kesiyordu;
        // sunucu ise günü 00:00 UTC'de kesiyor. Türkiye'de 3 saatlik fark
        // iki yönde de yanlış cevap veriyordu ve biri SERİ KAYBETTİRİYORDU:
        // 02:00 TRT'de oynayan oyuncu (UTC'de DÜN) ertesi gün boyunca
        // "Active today" görüyor, güvenip oynamıyor, serisi kırılıyor.
        // Gerekçenin tamamı `DayClock.utcDayDifference` başlığında.
        let days = DayClock.utcDayDifference(from: lastActive)

        if days == 0 {
            return ActivityPhase(label: "streak.phase.activeToday", color: StreakPalette.laserCyan)
        } else if days == 1 {
            return ActivityPhase(label: "streak.phase.playToday", color: StreakPalette.focusHeat)
        } else {
            // Authenticity D1 (yasa 1) — broken bayrağı ödül önizlemesini besler.
            return ActivityPhase(label: "streak.phase.broken", color: StreakPalette.flameRed, broken: true)
        }
    }

    // Render-per-evaluation'da yeni DateFormatter/Calendar alloc'u yapmamak için cache.
    private static let gregorian = Calendar(identifier: .gregorian)
    private static let iso8601Formatter = ISO8601DateFormatter()
    private static let fallbackDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        return f
    }()

    // MARK: - Chains + Bonus Drop Rate row (aktif streak boyunca)

    private var chainsAndBonusRow: some View {
        let chains = signalVM.signalProgress?.currentChainCount ?? 0
        let longestChains = signalVM.signalProgress?.longestChainCount ?? 0
        let bestPeakAps = signalVM.signalProgress?.bestPeakAps ?? 0

        // ZERO LAW (Doktrin 2. Kural) — chains 0 → "NOT YET", ölçüm alınmadıysa
        // "UNMEASURED", rekor işaretlenmediyse "UNMARKED". Eski "—" de bir
        // yokluk işaretiydi; kelime hem dürüst hem de vazgeçme glifi taşımıyor.
        return HStack(spacing: normalizeWidth(10)) {
            metricTile(
                label: AppLocale.t("streak.metric.chains"),
                value: ZeroLaw.count(chains),
                hint: longestChains > 0 ? String(format: AppLocale.t("streak.metric.best"), longestChains) : ZeroLaw.unmarked,
                voice: ZeroLaw.countVoice(chains, label: AppLocale.t("a11y.noun.chains"))
            )
            metricTile(
                label: AppLocale.t("streak.metric.effort"),
                value: formatPeakAps(bestPeakAps),
                hint: bestPeakAps > 0 ? "APS MR" : ZeroLaw.unmarked,
                voice: ZeroLaw.measureVoice(bestPeakAps, label: AppLocale.t("a11y.noun.peakEffort"))
            )
        }
    }

    /// Single mono-cyan metric tile — minimalist sci-fi.
    /// Tek renk paleti (cyan) — gökkuşağı gürültüsü yerine sessiz HUD görünümü.
    /// ZERO LAW: değer kelimeye düştüğünde punto küçülür + tracking açılır;
    /// sabit yükseklikli satır (34pt) kelime→rakam geçişinde sıçrama yapmaz.
    private func metricTile(label: String, value: String, hint: String, voice: String? = nil) -> some View {
        let isWord = ZeroLaw.isWord(value)
        return VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(label)
                .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                .foregroundStyle(StreakPalette.textMuted)
                .tracking(2)
            Text(value)
                .font(.system(size: normalize(isWord ? 15 : 28), weight: .black, design: .monospaced))
                .foregroundStyle(StreakPalette.textBright)
                .tracking(isWord ? 1.5 : 0)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(height: normalize(34), alignment: .leading)
                .contentTransition(.numericText())
            Text(hint)
                .font(.system(size: normalize(9), weight: .medium, design: .monospaced))
                .foregroundStyle(StreakPalette.textMuted.opacity(0.6))
                .tracking(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .authenticCard()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(voice ?? "\(label) \(value)")
    }

    /// Peak APS formatı — int-stable display (örn. 47, 153). Anti-cheat cap = 35.
    /// ZERO LAW: ölçüm hiç alınmadıysa "—" değil UNMEASURED.
    private func formatPeakAps(_ value: Double) -> String {
        ZeroLaw.measure(value)
    }

    // MARK: - Stats Row (longest, total executions, level)

    /// GÜN NE ZAMAN BİTİYOR — 43-ekran analizinin en kritik bulgusunun cevabı.
    ///
    /// Sunucu günü 00:00 UTC'de kesiyor (`getToday()` → `Date.UTC`), yani
    /// Türkiye'de saat 03:00. Bu kural bugüne dek HİÇBİR EKRANDA yazmıyordu:
    /// oyuncu serisini kaybediyor ve neden kaybettiğini bilmiyordu. Kaybın
    /// kendisi doktrinin parçası; kaybın SEBEBİNİN gizli olması değil.
    ///
    /// TimelineView — `repeatForever` YOK. Saat oyuncunun KENDİ diliminde
    /// yazılır; sabit dize değildir.
    ///
    /// KADANS (PK-teknik-21): burası günün büyük kısmında reset'ten SAATLER
    /// uzakta duruyor ve Streak Hub uzun bakılan bir ekran — sabit 1Hz'in en
    /// pahalı sitesiydi. Kadans artık kalan süreden türer. Kritik incelik:
    /// `DayClock.isFinalHour` tam 3.600'de dönüyor ve adım bir sonraki eşiğe
    /// KIRPILDIĞI için (CountdownCadence.step) "son saat" amber vurgusu geç
    /// değil TAM zamanında yanar; son 5 dakikada tik yine saniyeliktir.
    private var dayBoundaryLine: some View {
        TimelineView(.countdown(deadline: DayClock.nextResetUTC())) { context in
            let final = DayClock.isFinalHour(from: context.date)
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: "clock")
                    .font(.system(size: normalize(9), weight: .bold))
                Text(
                    String(
                        format: AppLocale.t("streak.dayBoundary"),
                        DayClock.localResetClock(now: context.date)
                    )
                )
                .font(.system(size: normalize(9), weight: .semibold, design: .monospaced))
                Spacer(minLength: 0)
                Text(DayClock.countdownText(from: context.date))
                    .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                    .monospacedDigit()
            }
            .foregroundStyle(final ? Color.brandAmber.opacity(0.95) : StreakPalette.textMuted)
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(8))
            .background(
                RoundedRectangle(cornerRadius: normalize(10))
                    .fill(.white.opacity(0.04))
            )
            .accessibilityElement(children: .combine)
            .accessibilityLabel(
                String(
                    format: AppLocale.t("streak.dayBoundary.voice"),
                    DayClock.localResetClock(now: context.date)
                )
            )
        }
    }

    private var statsRow: some View {
        // ZERO LAW (Doktrin 2. Kural) — LONGEST bir all-time rekordur
        // (UNMARKED), TOTAL PLAYS bir ilerleme sayacıdır (NOT YET).
        //
        // KAZANILMAMIŞ İŞARET SÖKÜLDÜ (2026-08-12, ADIM 5 · K-E): üçüncü kutu
        // "LEVEL" idi ve o sayı SATIN ALINABİLİR — `signalLevel` doğrudan
        // `paidTier`dan türüyor ve Ultimate abonesi ANINDA max seviye alıyor,
        // streak şartı YOK (mission.progress.service.ts:55-62).
        // Yani oyunun tek satın ALINAMAZ ekseninin sayfasında, iki kazanılmış
        // sayının yanında bir satın alınmış sayı duruyordu. Bu sayfada bir
        // sayının orada olması "bunu sen yaptın" demektir.
        //
        // Yerine gelen sayı da kazanılmıştır ve bu sayfanın işini yapar:
        // kendi rekorunu kırmana kaç gün kaldı.
        let longest = signalVM.signalProgress?.longestStreak ?? 0
        let plays = signalVM.signalProgress?.totalExecutions ?? 0
        let current = signalVM.signalProgress?.currentStreak ?? 0
        let toRecord: String = {
            if longest <= 0 { return ZeroLaw.notYet }        // henüz rekor yok
            if current >= longest { return ZeroLaw.record(current) } // rekordasın
            return "\(longest - current + 1)"
        }()
        return HStack(spacing: normalizeWidth(10)) {
            compactStatTile(label: AppLocale.t("streak.stat.longest"), value: ZeroLaw.record(longest),
                            voice: ZeroLaw.recordVoice(longest, label: AppLocale.t("a11y.noun.longestStreak")))
            compactStatTile(label: AppLocale.t("streak.stat.totalPlays"), value: ZeroLaw.count(plays),
                            voice: ZeroLaw.countVoice(plays, label: AppLocale.t("a11y.noun.plays")))
            compactStatTile(label: AppLocale.t("streak.stat.toRecord"), value: toRecord)
        }
    }

    /// Mono-cyan compact stat tile — eski multi-color (cyan/blue/purple)
    /// gökkuşağı yerine sessiz, tek-renk HUD strip.
    /// ZERO LAW: kelimeye düşen değer küçük puntoda basılır, satır yüksekliği
    /// sabit (28pt) → rakam geldiğinde layout sıçraması olmaz.
    private func compactStatTile(label: String, value: String, voice: String? = nil) -> some View {
        let isWord = ZeroLaw.isWord(value)
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(label)
                .font(.system(size: normalize(8), weight: .bold, design: .monospaced))
                .foregroundStyle(StreakPalette.textMuted)
                .tracking(1.8)
            Text(value)
                .font(.system(size: normalize(isWord ? 11 : 22), weight: .black, design: .monospaced))
                .foregroundStyle(StreakPalette.textBright)
                .tracking(isWord ? 1 : 0)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(height: normalize(28), alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .authenticCard()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(voice ?? "\(label) \(value)")
    }

    // MARK: - Drop Rate Analysis (detaylı bonus drop tier breakdown)

    /// Backend'deki LFAWaterfallService.BASE_DROP_RATES ile birebir.
    /// Streak multiplier formula: 1 + currentStreak (her gün ×1 ek katkı, OmegatsuMaster pasif gibi).
    private struct DropTierInfo {
        let name: String
        let baseRate: Double      // % cinsinden (0.00009 → 0.00009%)
        let color: Color
        let order: Int
    }

    private static let dropTiers: [DropTierInfo] = [
        DropTierInfo(name: "Primal",  baseRate: 0.00009, color: Color(hex: "FF0000"), order: 0),
        DropTierInfo(name: "Ancient", baseRate: 0.0009,  color: Color(hex: "FF4500"), order: 1),
        DropTierInfo(name: "Paragon", baseRate: 0.0099,  color: Color.brandGold, order: 2),
        DropTierInfo(name: "Normal",  baseRate: 0.0999,  color: Color(hex: "C0C0C0"), order: 3),
        DropTierInfo(name: "Basic",   baseRate: 1.00,    color: Color(hex: "808080"), order: 4),
    ]

    private var dropAnalysisCard: some View {
        // KAYNAKSIZ SAYI SÖKÜLDÜ (2026-08-12, ADIM 5 — planın adıyla andığı
        // TEK "sayı kalemi"). Kart her tier'ın oranını `baseRate × streak`
        // ile çarpıp SONUCU oyuncunun gerçek şansı olarak basıyordu.
        // Sunucuda böyle bir çarpım YOK:
        //
        //   drop  = base × combo × 0.0001 + base      [lfa.waterfall.ts:43-45]
        //   combo = phaseBaseMul × streakMul × itemMul  [lfa.redis.ts:112-115]
        //           (streakMul YALNIZ Omegatsu fazında, per-tap kazancına)
        //
        // Yani streak drop'u DOLAYLI etkiler — combo'yu hızlandırarak — ve
        // katsayısı 0.0001'dir. `base × streak` bambaşka bir sayıdır:
        // 30 günlük seride oyuncuya Ancient şansını 30 KAT gösteriyordu.
        //
        // Mekaniğe DOKUNULMADI ([[feedback-lfa-locked]]): tablo artık
        // sunucunun kendi taban oranlarını (`lfa.config.ts:16-22` ile birebir)
        // gösteriyor ve o oranı NEYİN oynattığını söylüyor.
        VStack(alignment: .leading, spacing: normalizeHeight(14)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(LocalizedStringKey("streak.drop.title"))
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(StreakPalette.laserCyan)
                    .tracking(2)
                Spacer()
                Text(LocalizedStringKey("streak.drop.badge.perTap"))
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .foregroundStyle(StreakPalette.textMuted)
                    .tracking(1.5)
            }

            VStack(spacing: normalizeHeight(10)) {
                ForEach(Self.dropTiers, id: \.order) { tier in
                    dropTierRow(tier: tier)
                }
            }

            // Gerçek zincir, tek cümlede — çarpan vaadi yok, mekanizma var.
            Text(LocalizedStringKey("streak.drop.chain"))
                .font(.system(size: normalize(10), weight: .medium, design: .monospaced))
                .foregroundStyle(StreakPalette.textMuted.opacity(0.6))
                .tracking(0.5)
                .padding(.top, normalizeHeight(2))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .authenticCard()
    }

    private func dropTierRow(tier: DropTierInfo) -> some View {
        // Taban oran — sunucunun `BASE_DROP_RATES` tablosuyla birebir.
        // İstemci burada HİÇBİR hesap yapmaz (uydurma çarpım sökülmüştü).
        let effective = tier.baseRate
        let progress = min(effective / 100.0, 1.0)

        return HStack(spacing: normalizeWidth(10)) {
            // Tier dot — saturation düşürülmüş, "balon" hissi yerine sessiz nokta
            Circle()
                .fill(tier.color.opacity(0.85))
                .frame(width: normalize(6), height: normalize(6))

            Text(tier.name.uppercased())
                .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                .foregroundStyle(tier.color.opacity(0.95))
                .frame(width: normalizeWidth(60), alignment: .leading)
                .tracking(1)

            // Progress bar — GeometryReader cycle kaynağıydı; fixed-frame
            // ZStack ile fraction-width Capsule. Animasyon sadece Capsule
            // width transition (parent .animation(.snappy) zinciri yok).
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(StreakPalette.bgDeepStart.opacity(0.55))
                    .frame(height: normalize(4))

                GeometryReader { geo in
                    Capsule()
                        .fill(tier.color.opacity(0.85))
                        .frame(width: max(2, geo.size.width * progress), height: normalize(4))
                }
                .frame(height: normalize(4))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text(formatTierRate(effective))
                .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                .foregroundStyle(StreakPalette.textBright)
                .frame(width: normalizeWidth(58), alignment: .trailing)
        }
    }

    /// Multiplier formatı: ×1, ×42, ×1.2K, ×3.4M, ×1.2B
    /// ÇAĞRISIZ (2026-08-12) — tek tüketicisi drop kartındaki `baseRate ×
    /// streak` çarpanıydı; o çarpım kaynaksız olduğu için söküldü. Biçim
    /// bilgisi burada mühürlü kalır (silinmez): streak çarpanı ileride
    /// SUNUCUDAN gelen bir alanla geri döndüğünde basılacağı yer burasıdır.
    private func formatMultiplier(_ value: Double) -> String {
        // SAYI POLİTİKASI §7b.5 (2026-08-20): mühür KORUNDU (silinmez), ama
        // gövde kanonik floor geçidine devredildi — diriltildiği gün HALF-UP
        // ile dirilmesin. Kusurlu biçimi mühürlemek, kusuru mühürlemektir.
        formatToShortNumber(value)
    }

    /// Tier rate formatı: 0.001% → 1.5K% → 1M%
    /// Cap %1.000.000; 100 üstü değerler "guaranteed" anlamı taşır ama büyüklük gösterilir.
    private func formatTierRate(_ value: Double) -> String {
        if value >= 1_000_000 { return "1M%" }
        // §7b.5: floor geçidi + "%" — yerel "%.1fK%%" HALF-UP idi (2_950 → "3.0K%").
        if value >= 1_000 { return formatToShortNumber(value) + "%" }
        if value >= 100 { return String(format: "%.0f%%", value) }
        if value >= 1 { return String(format: "%.1f%%", value) }
        if value >= 0.01 { return String(format: "%.2f%%", value) }
        if value >= 0.0001 { return String(format: "%.4f%%", value) }
        return "<0.0001%"
    }

    // MARK: - Streak Frames Showcase

    /// Streak level frame'leri — kullanıcı ilerlerken görsel kimlik kazanır.
    ///
    /// 2026-08-11 — EŞİKLER KANONİK MERDİVENE HİZALANDI. Eskiden 0/316/640/1000
    /// idi: 316 ve 640 aslında `signalLevel`in eşikleri (ve signalLevel LFA'ya
    /// HİÇ dokunmuyor, ayrıca paidTier=4 ile ANINDA satın alınabiliyor), 1000
    /// ise hiçbir kod kaynağı olmayan uydurma bir sayıydı. Aynı ekranda iki
    /// farklı streak merdiveni duruyordu — kutlama 7/30/90/365/730/1280'de,
    /// çerçeveler 316/640/1000'de.
    /// Artık dördü de `StreakTier`in kanonik eşiklerinden seçilmiştir:
    ///   Bronze  0    — giriş        (T7)
    ///   Silver  30   — alışkanlık   (T5, 1 ay)
    ///   Gold    365  — bağlılık     (T3, 1 yıl)
    ///   Diamond 1280 — efsane       (T1, Reader'ın Rank 1 hedefi)
    private struct StreakFrame {
        let level: Int
        let name: String
        let threshold: Int
        let primary: Color
        let secondary: Color
        let icon: String
    }

    private static let streakFrames: [StreakFrame] = [
        // 2026-08-11 — Bronze eşiği **0 → 1**. Eskiden 0'dı: hiç oynamamış
        // oyuncuda `isUnlocked` ve `highlight` ikisi de true oluyor, Bronze
        // dolgulu çerçeve + glow ile KAZANILMIŞ gibi duruyordu. Kod bu
        // çelişkiyi zaten biliyordu ve YAMALAMIŞTI: etiket
        // `frame.threshold == 0 ? "Day 1+"` yazıyor — yani ekranda "Day 1+"
        // diyor ama kapıyı 0'da açıyordu. Eşik etiketin söylediği yere
        // getirildi; yama gereksizleşti ama zararsız olduğu için bırakıldı
        // (eşik bir daha 0'a düşerse yine doğru metni basar).
        StreakFrame(level: 1, name: "Bronze",  threshold: 1,    primary: Color(hex: "CD7F32"), secondary: Color(hex: "8B5A2B"), icon: "leaf"),
        StreakFrame(level: 2, name: "Silver",  threshold: 30,  primary: Color(hex: "C0C0C0"), secondary: Color(hex: "8E8E93"), icon: "scope"),
        StreakFrame(level: 3, name: "Gold",    threshold: 365,  primary: Color.brandGold, secondary: Color.brandAmber, icon: "bolt.fill"),
        StreakFrame(level: 4, name: "Diamond", threshold: 1280, primary: Color.brandBlue, secondary: Color.brandCyan, icon: "sparkle"),
    ]

    private var streakFramesShowcase: some View {
        let streak = signalVM.signalProgress?.currentStreak ?? 0
        // Kullanıcının ulaştığı en yüksek frame = current. Diğerleri unlocked/locked.
        // `?? 1` YERİNE `?? 0`: Bronze eşiği 1 olunca streak 0'da hiçbir
        // frame eşleşmez — eski fallback yine Bronze'u vurgulayarak fix'i
        // sessizce etkisiz bırakırdı. 0 = "henüz hiçbiri", ve `frame.level`
        // 1'den başladığı için hiçbir kart `highlight` almaz.
        let currentFrameLevel = Self.streakFrames
            .last(where: { streak >= $0.threshold })?
            .level ?? 0

        return VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "rectangle.3.group.fill")
                    .font(.system(size: normalize(14), weight: .semibold))
                    .foregroundStyle(StreakPalette.flowPurple)
                Text("Streak Frames")
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(StreakPalette.textBright)
            }

            HStack(spacing: normalizeWidth(8)) {
                ForEach(Self.streakFrames, id: \.level) { frame in
                    frameCard(frame: frame, currentStreak: streak, currentFrameLevel: currentFrameLevel)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .authenticCard()
    }

    private func frameCard(frame: StreakFrame, currentStreak: Int, currentFrameLevel: Int) -> some View {
        let isUnlocked = currentStreak >= frame.threshold
        let highlight = frame.level == currentFrameLevel

        return VStack(spacing: normalizeHeight(6)) {
            ZStack {
                // Frame border — gradient on highlight, muted otherwise
                RoundedRectangle(cornerRadius: normalize(10))
                    .strokeBorder(
                        // Plan §58 PASS 4 — 2-stop LinearGradient border +
                        // 2-stop background gradient → tek-renk solid
                        // (tier-aligned). Gradient overlap "balon" hissi
                        // kalktı, pixel-art space-age clean. 120fps korumalı.
                        highlight
                            ? frame.primary
                            : (isUnlocked
                                ? frame.primary.opacity(0.5)
                                : StreakPalette.textMuted.opacity(0.25)),
                        lineWidth: highlight ? 2 : 1
                    )
                    .background(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .fill(highlight ? frame.primary.opacity(0.14) : Color.clear)
                    )

                Image(systemName: frame.icon)
                    .font(.system(size: normalize(20), weight: .semibold))
                    .foregroundStyle(
                        isUnlocked
                            ? frame.primary
                            : StreakPalette.textMuted.opacity(0.4)
                    )
                    .shadow(color: highlight ? frame.primary.opacity(0.5) : .clear, radius: 8)
            }
            .frame(height: normalizeHeight(54))

            Text(frame.name)
                .font(.inter(normalize(10), weight: .black))
                .foregroundStyle(
                    isUnlocked ? frame.primary : StreakPalette.textMuted.opacity(0.5)
                )
                .tracking(0.5)

            Text(String(format: AppLocale.t("streak.frame.dayPlus"), max(1, frame.threshold)))
                .font(.dmSans(normalize(8), weight: .bold))
                .foregroundStyle(StreakPalette.textMuted.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - How-to Card

    private var howToCard: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(10)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "scope")
                    .font(.system(size: normalize(16), weight: .semibold))
                    .foregroundStyle(StreakPalette.laserCyan)
                Text(LocalizedStringKey("streak.how.title"))
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .foregroundStyle(StreakPalette.laserCyan)
                    .tracking(2)
            }

            // 2026-08-12 — bu paragraf DOĞRU ve olduğu gibi kalır: zinciri
            // "streak → daha büyük combo → daha iyi drop" diye anlatıyor ki
            // sunucudaki gerçek yol da budur (lfa.redis.ts:112-115 →
            // lfa.waterfall.ts:43-45). Yalan paragrafta değil, drop kartının
            // `baseRate × streak` çarpımındaydı; o söküldü.
            // (Eski yorum sökülen çarpımı tarif ediyordu — güncellendi.)
            Text(LocalizedStringKey("streak.how.body"))
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(StreakPalette.textMuted)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .authenticCard()
    }

    // MARK: - Play Button → LFA

    private var playButton: some View {
        // 2026-08-11 — sıfırda "CONTINUE" demek, olmayan bir şeyin devamını
        // vaat etmektir. Aynı ekranın hero'su "DAY ONE / the chain starts
        // here" derken buton "seriyi SÜRDÜR" diyordu: tek ekranda iki farklı
        // gerçek. ZeroLaw'ın eşik dili butona da uygulanır.
        let hasChain = (signalVM.signalProgress?.currentStreak ?? 0) > 0
        return Button {
            hapticFeedback()
            router.pushLFA()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "scope")
                    .font(.system(size: normalize(13), weight: .bold))
                Text(hasChain ? "PLAY TO CONTINUE STREAK" : "PLAY TO BEGIN THE CHAIN")
                    .tracking(2)
            }
            .font(.system(size: normalize(13), weight: .black, design: .monospaced))
            .foregroundStyle(Color.deepNavy)
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(15))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(StreakPalette.laserCyan)
            )
        }
        .buttonStyle(LFAPressStyle())
    }
}

#Preview {
    StreakHubView()
        .environmentObject(SignalViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(MainFlowRouter())
        .environmentObject(RealTimeViewModel())
        .environmentObject(UserViewModel())
}
