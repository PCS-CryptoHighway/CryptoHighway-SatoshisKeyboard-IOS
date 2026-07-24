//
//  DailyReturnSceneHost.swift
//  CryptoHighway
//
//  FAZ-2 — "Günün Ödülü" tam-ekran sahnesi + leaf host.
//
//  Host kuralları (MainTabView tap re-render invariant'ı):
//  - MainTabView'e store observation EKLENMEZ; bu leaf kendi VM'ini observe eder.
//  - Auto-present koşulları (HEPSİ birden): server available && claimable
//    && bugün otomatik gösterilmedi (@AppStorage — SERVER dateKey yazılır,
//    cihaz saati değil; yalnız UX, yetki DEĞİL) && disclaimer kapalı
//    && coachmark pasif && Omegatsu modalı yok (overlay-exclusion zorunlu).
//  - Öncelik: disclaimer > coachmark > daily return.
//  - Flag kapalıyken (available:false) hiçbir koşul tutmaz → EmptyView,
//    SIFIR render (dark-launch garantisi server'dan gelir).
//

import SwiftUI

struct DailyReturnSceneHost: View {
    // KRİTİK PERFORMANS KURALI (2026-07-18 LFA kasma fix'i): bu host
    // lfaStore/disclaimerVM/coachmark OBSERVE ETMEZ — lfaStore tap
    // frekansında yayın yapar ve buradaki her observation LFA oyununda
    // kare başına invalidation üretir. Gate'ler deneme ANINDA imperatif
    // okunur (UserDefaults + router snapshot); router yalnız tab/nav
    // değişiminde yayınlar (nadir — kabul edilebilir).
    @EnvironmentObject var router: MainFlowRouter
    @ObservedObject private var vm = DailyReturnViewModel.shared
    @AppStorage("dailyReturnAutoShownDay") private var autoShownDay = ""
    /// Bloklu denemede sınırlı yeniden deneme sayacı (tek pending slot).
    @State private var retryBudget = 0

    var body: some View {
        ZStack {
            if vm.isScenePresented {
                DailyReturnSceneView()
                    .transition(.opacity.combined(with: .scale(scale: 1.03)))
                    .zIndex(1)
            }
        }
        .animation(.easeOut(duration: 0.25), value: vm.isScenePresented)
        .onAppear {
            vm.fetchIfStale()
            armAutoPresent(after: 0.8)
        }
        .onReceive(
            NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)
        ) { _ in
            vm.fetchIfStale()
            armAutoPresent(after: 1.0)
        }
        .onChange(of: vm.home) { _, _ in armAutoPresent(after: 0.6) }
        // Foreground'da UTC gece yarısını geçiren oturumlar için devrilme
        // kontrolü (60sn — maliyet önemsiz; devrilme yoksa no-op).
        .onReceive(Timer.publish(every: 60, on: .main, in: .common).autoconnect()) { _ in
            vm.refetchIfDayRolled()
        }
    }

    /// Denemeyi kurar ve bloklandıysa SINIRLI aralıklı yeniden dener —
    /// yüksek frekanslı store observation'ın yerini alan desen.
    private func armAutoPresent(after delay: TimeInterval) {
        retryBudget = 15 // ~30sn pencere (2sn aralık) — sonra Activity kartı devralır
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            tryAutoPresent()
        }
    }

    private func tryAutoPresent() {
        guard
            let home = vm.home,
            home.available,
            home.today?.claimable == true,
            let dateKey = home.today?.dateKey,
            autoShownDay != dateKey,
            !vm.isScenePresented
        else { return } // kalıcı engel/gerek yok — retry kurulmaz

        // Anlık (imperatif) gate'ler — observation YOK:
        // 1) LFA tabındayken ASLA otomatik açılmaz (oyun bölünmez).
        // 2) Omegatsu Chain Complete modalı / coachmark spotlight aktifken
        //    bekle (CelebrationExclusion aynası — modal GLOBAL overlay'dir,
        //    tab değişse de görünür kalır; tab gate'i tek başına yetmez).
        // 3) İlk-kurulum disclaimer'ı henüz kabul edilmediyse bekle.
        let onLfaTab = router.selectedBottomTab == .lfa
        let celebrationBusy = !CelebrationExclusion.quietForAutoPresent
        let disclaimerPending =
            !UserDefaults.standard.bool(forKey: "hasSeenFirstLaunchDisclaimer")

        if onLfaTab || celebrationBusy || disclaimerPending {
            guard retryBudget > 0 else { return }
            retryBudget -= 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                tryAutoPresent()
            }
            return
        }

        autoShownDay = dateKey
        vm.requestPresentation(source: "auto")
    }
}

// MARK: - Sahne

/// Tam-ekran "Günün Ödülü" — RDL; tüm takvim TAM görünür (loot box yok).
/// 120Hz: repeatForever sıfır; kutlama tek geçişli (~0.8s) koreografi.
struct DailyReturnSceneView: View {
    @ObservedObject private var vm = DailyReturnViewModel.shared
    /// Burst yalnız 1.4s canlı — sahne açık kaldıkça (claimedAt non-nil)
    /// TimelineView'ın boş 60Hz tick'lerini akıtmasın diye süre dolunca unmount.
    @State private var showBurst = false

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            StarfieldBackdrop(
                starCount: 70,
                height: normalizeHeight(200),
                accent: .brandGold
            )
            .frame(maxHeight: .infinity, alignment: .top)

            VStack(spacing: 0) {
                header

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(16)) {
                        streakSection

                        if let track = vm.home?.track {
                            DailyReturnCalendarGrid(
                                track: track,
                                justClaimedDay: vm.justClaimedDay
                            )
                            .padding(.horizontal, normalizeWidth(20))
                        }

                        todayFocusCard

                        if let error = vm.errorMessage {
                            errorCard(error)
                        }

                        footer
                    }
                    .padding(.top, normalizeHeight(8))
                    .padding(.bottom, normalizeHeight(16))
                }

                ctaSection
            }

            // Claim anı altın patlaması — stateless, one-shot, milestone'la
            // yükselir (gün 28 = nirvana yağmuru). 1.4s sonra unmount → boş
            // TimelineView tick'i zamanında sökülür (idle 60Hz sızıntısı biter).
            if let claimedAt = vm.claimedAt, let day = vm.justClaimedDay, showBurst {
                DailyReturnGoldBurst(startedAt: claimedAt, intensity: burstIntensity(day))
            }
        }
        .task(id: vm.claimedAt) {
            guard vm.claimedAt != nil else { showBurst = false; return }
            showBurst = true
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            showBurst = false
        }
    }

    private func burstIntensity(_ day: Int) -> Int {
        switch day {
        case 28: return 4
        case 21: return 3
        case 7, 14: return 2
        default: return 1
        }
    }

    /// Kuşanılan doktrin — imperatif okuma (observation YOK; sahne yalnız
    /// vm observe eder, DailyReturnActivityCard deseni). Aidiyet sesi:
    /// günlük dönüş = "Order'ın / ustan seni bekliyordu" anı.
    private var wornSet: IdentitySet? {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
    }

    /// Ryu Etkisi — dünyanın oyuncunun NE YAPTIĞINI bildiği an: statik
    /// "The STORMBORN Returns" yerine GERÇEK ardışık-dönüş nöbet günüyle
    /// spesifik selam. streak.current server-authoritative (kozmetik seri;
    /// ödül matematiğine girmez, streakSection ile aynı kaynak). Guard >= 2:
    /// tek/sıfır günde henüz "nöbet" yolculuğu yok → jenerik selam korunur
    /// (uydurma/anlamsız gün YOK).
    private var headerTitle: String {
        guard let worn = wornSet else { return "Today's Return" }
        let vigil = vm.home?.streak?.current ?? 0
        if vigil >= 2 {
            return "Day \(vigil) of your vigil, \(worn.title)"
        }
        return "The \(worn.title) Returns"
    }

    /// BİRİKİM — kalıcı dönüş hafızası (Return Tenure Ledger). streak KOPSA da
    /// yaşar: header'ın "Day 1" cezasını oyuncunun TÜM sadakat geçmişiyle telafi
    /// eder — dünya kaç kez döndüğünü bilir + hatırlar (ANLATI). n < 2 → henüz
    /// hikâye yolculuğu yok, jenerik dönüş-yarını korunur (uydurma sayı YOK,
    /// koşullu render). streakSection'daki BEST(longest) ile duplikasyon yok:
    /// bu ardışık current DEĞİL, en-uzun-run DEĞİL — tüm-zamanlar TOPLAM dönüş.
    private var returnMemoryLine: String {
        let n = vm.lifetimeReturns
        guard n >= 2 else {
            return wornSet != nil
                ? "Return tomorrow. Your Order holds your seat."
                : "Return tomorrow. The chain continues."
        }
        if let title = wornSet?.title {
            return "The \(title) has answered the call \(n) times."
        }
        return "You have answered the call \(n) times."
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: normalizeHeight(6)) {
            HStack {
                Spacer()
                Button {
                    vm.dismissScene()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: normalize(15), weight: .bold))
                        .foregroundStyle(.white.opacity(0.7))
                        .frame(width: normalize(36), height: normalize(36))
                        .background(Circle().fill(Color.white.opacity(0.08)))
                }
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(8))

            Text(wornSet != nil ? "◇  THE ORDER AWAITS  ◇" : "◇  DAILY RETURN  ◇")
                .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                .foregroundStyle(wornSet?.accent ?? Color.brandGold)
                .tracking(3)

            Text(headerTitle)
                .font(.dmSans(normalize(22), weight: .bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: Streak (kozmetik seri — ödül matematiğine girmez)

    private var streakSection: some View {
        HStack(spacing: normalizeWidth(10)) {
            StreakBadgeView(
                streak: vm.home?.streak?.current ?? 0,
                size: normalize(40),
                showHalo: true
            )

            VStack(alignment: .leading, spacing: 2) {
                Text("RETURN STREAK — DAY \(vm.home?.streak?.current ?? 0)")
                    .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                    .foregroundStyle(.white)
                    .tracking(1)
                    .contentTransition(.numericText())

                Text("BEST \(vm.home?.streak?.longest ?? 0)")
                    .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.brandGold.opacity(0.8))
                    .tracking(1)
            }
            Spacer()
        }
        .padding(.horizontal, normalizeWidth(20))
        .padding(.top, normalizeHeight(6))
    }

    // MARK: Bugün odak kartı

    @ViewBuilder
    private var todayFocusCard: some View {
        if let today = vm.home?.today,
           let slot = vm.home?.track?.first(where: { $0.day == today.cycleDay }) {
            VStack(spacing: normalizeHeight(8)) {
                if let item = slot.items.first {
                    ItemIcon(itemCode: item.itemCode, imageUrl: nil, size: normalize(44))
                    if slot.gold > 0 {
                        Text("+\(slot.gold) GOLD")
                            .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.brandGold)
                            .contentTransition(.numericText())
                    }
                } else {
                    Text("+\(slot.gold) GOLD")
                        .font(.system(size: normalize(24), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.brandGold)
                        .contentTransition(.numericText())
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(14))
            .holoFrame(accent: .orange, label: "DAY \(today.cycleDay)")
            .padding(.horizontal, normalizeWidth(20))
        }
    }

    // MARK: CTA

    @ViewBuilder
    private var ctaSection: some View {
        VStack(spacing: normalizeHeight(8)) {
            if let today = vm.home?.today {
                if today.claimable {
                    Button {
                        hapticFeedback()
                        vm.claim()
                    } label: {
                        Group {
                            if vm.isClaiming {
                                ProgressView().tint(Color(hex: "020E14"))
                            } else {
                                Text("CLAIM DAY \(today.cycleDay)")
                                    .font(.system(size: normalize(15), weight: .black, design: .monospaced))
                                    .tracking(1.5)
                            }
                        }
                        .foregroundStyle(Color(hex: "020E14"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(15))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(14))
                                .fill(
                                    LinearGradient(
                                        colors: [Color.brandGold, Color.brandAmber],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                    }
                    .buttonStyle(LFAPressStyle())
                    .disabled(vm.isClaiming)
                } else {
                    claimedState
                }
            }
        }
        .padding(.horizontal, normalizeWidth(20))
        .padding(.bottom, normalizeHeight(20))
        .padding(.top, normalizeHeight(8))
    }

    private var claimedState: some View {
        VStack(spacing: normalizeHeight(10)) {
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(Color.brandCyan)
                Text("Claimed — return tomorrow")
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(.white.opacity(0.85))
            }

            // Countdown pill — yalnız sahne görünürken tiklar (kozmetik;
            // claimability her zaman server alanından).
            TimelineView(.periodic(from: .now, by: 1)) { context in
                Text(vm.countdownText(now: context.date))
                    .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.brandGold)
                    .tracking(1.5)
                    .padding(.horizontal, normalizeWidth(14))
                    .padding(.vertical, normalizeHeight(6))
                    .background(Capsule().fill(Color.white.opacity(0.06)))
            }

            Button {
                SFXManager.shared.playEnhanced(.step, haptic: .light)
                vm.dismissScene()
            } label: {
                Text("CONTINUE")
                    .font(.system(size: normalize(14), weight: .black, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(Color(hex: "020E14"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(14))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(14))
                            .fill(Color.brandCyan)
                    )
            }
            .buttonStyle(LFAPressStyle())
        }
    }

    // MARK: Hata + Footer

    private func errorCard(_ message: String) -> some View {
        VStack(spacing: normalizeHeight(8)) {
            Text(message)
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(Color.brandRed.opacity(0.9))
                .multilineTextAlignment(.center)

            Button {
                hapticFeedback()
                vm.claim()
            } label: {
                Text("Try Again")
                    .font(.inter(normalize(12), weight: .bold))
                    .foregroundStyle(Color.brandCyan)
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(.horizontal, normalizeWidth(20))
    }

    private var footer: some View {
        VStack(spacing: normalizeHeight(4)) {
            // BİRİKİM — jenerik "return tomorrow" satırı yerine kalıcı dönüş
            // hafızası (Return Tenure Ledger). "Return tomorrow" nudge'ı zaten
            // claimedState + countdown pill'de var; bu slot artık geçmişi taşır.
            Text(returnMemoryLine)
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(.white.opacity(0.5))

            // Ryu — ustanın kendi sözü seni dönüşte karşılar (aidiyet;
            // kuşanılan doktrinin doctrineLine'ı, worn accent). Statik metin,
            // yeni efekt yok; aşağıdaki transparency satırı guardrail korunur.
            if let worn = wornSet {
                Text(worn.doctrineLine)
                    .font(.inter(normalize(10), weight: .semibold))
                    .foregroundStyle(worn.accent.opacity(0.75))
            }

            // Şeffaflık satırı — deterministik tablo, sürpriz yok (guardrail).
            Text("All 28 rewards are shown up front. No chance, no surprises.")
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(.white.opacity(0.35))
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, normalizeWidth(24))
        .padding(.top, normalizeHeight(4))
    }
}
