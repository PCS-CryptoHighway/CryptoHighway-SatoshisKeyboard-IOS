//
//  WelcomeCarouselHost.swift
//  CryptoHighway
//
//  MONEY IN peak-end hunisi — post-auth Welcome Carousel (3 panel):
//  güven ("P1X asla satılmaz") → kalp (LFA) → tempo (abonelik teaser'ı).
//
//  YALNIZ YENİ KULLANICI görür: pending bayrağı pre-auth Onboarding
//  bitişinde yazılır (RootView) — mevcut kullanıcılar o yoldan geçmediği
//  için carousel yapısal olarak görünmez (kendi kendine dark-launch).
//
//  Öncelik zinciri: disclaimer > carousel > coachmark > peak/daily sahneleri.
//  `welcomeCarouselBlocking` SUNUMDAN ÖNCE set edilir — coachmark/daily
//  yarışı deterministik kapanır. Host yüksek-frekans store OBSERVE ETMEZ.
//

import SwiftUI

struct WelcomeCarouselHost: View {
    @EnvironmentObject var router: MainFlowRouter
    // Dalga 4 P1 (eleştirmen, doğrulanmış bug): retry penceresi ~30.6s —
    // disclaimer'ı dikkatli okuyan oyuncu pencereyi aşınca carousel İLK
    // OTURUMDA hiç görünmüyordu (huni girişi kayıp). Dismiss OLAYINA
    // bağlanıyoruz; retry zinciri fallback olarak kalır. DisclaimerViewModel
    // düşük-frekans (modal aç/kapa) — tap-frekans invariant'ı bozulmaz.
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel
    @AppStorage("welcomeCarouselPending") private var pending = false
    @AppStorage("welcomeCarouselShown") private var shown = false
    @State private var isPresented = false
    @State private var retryBudget = 0

    var body: some View {
        ZStack {
            if isPresented {
                WelcomeCarouselView(
                    onFinish: { method, page in finish(method: method, page: page) },
                    onSeePlans: { method, page in
                        finish(method: method, page: page)
                        router.pushPurchase(tab: .subscriptions)
                    }
                )
                .transition(.opacity.combined(with: .scale(scale: 1.03)))
                .zIndex(1)
            }
        }
        .animation(.easeOut(duration: 0.3), value: isPresented)
        .onAppear {
            guard pending, !shown else { return }
            // Sunumdan ÖNCE blokla — daily-return/coachmark beklesin.
            CelebrationExclusion.welcomeCarouselBlocking = true
            retryBudget = 15
            scheduleAttempt(after: 0.6)
        }
        // P1 — disclaimer kapanış OLAYI: retry bütçesini tazele ve hemen
        // dene. Yavaş okuyucunun ilk oturumu artık kaybolmaz.
        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, showing in
            if !showing, pending, !shown, !isPresented {
                CelebrationExclusion.welcomeCarouselBlocking = true
                retryBudget = 15
                scheduleAttempt(after: 0.6)
            }
        }
    }

    private func scheduleAttempt(after delay: TimeInterval) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { tryPresent() }
    }

    private func tryPresent() {
        guard pending, !shown, !isPresented else { return }
        let disclaimerPending =
            !UserDefaults.standard.bool(forKey: "hasSeenFirstLaunchDisclaimer")
        // Kendi bayrağımız set — quietForAutoPresent'e BAKAMAYIZ (self-block);
        // yalnız omegatsu + coachmark'ı kontrol et.
        let busy = CelebrationExclusion.omegatsuActive || CelebrationExclusion.coachmarkActive

        if disclaimerPending || busy {
            guard retryBudget > 0 else {
                // Pencere kaçtı — blokajı bırak, carousel bir SONRAKİ
                // launch'ta yine dener (pending duruyor).
                CelebrationExclusion.welcomeCarouselBlocking = false
                return
            }
            retryBudget -= 1
            scheduleAttempt(after: 2.0)
            return
        }

        isPresented = true
        AnalyticsManager.shared.track("onboarding_carousel_view")
        SFXManager.shared.playEnhanced(ActionSound.login, haptic: .light)
    }

    private func finish(method: String, page: Int) {
        shown = true
        pending = false
        isPresented = false
        CelebrationExclusion.welcomeCarouselBlocking = false
        AnalyticsManager.shared.track(
            "onboarding_carousel_complete",
            props: ["method": method, "page": "\(page)"]
        )
    }
}

// MARK: - Carousel

private struct WelcomeCarouselView: View {
    let onFinish: (String, Int) -> Void
    let onSeePlans: (String, Int) -> Void

    @State private var currentPage = 0
    private let totalPages = 3

    var body: some View {
        ZStack(alignment: .top) {
            DoctrineAtmosphere()

            StarfieldBackdrop(
                starCount: 70,
                height: normalizeHeight(220),
                accent: .brandCyan
            )
            .frame(maxHeight: .infinity, alignment: .top)

            VStack(spacing: 0) {
                // Skip — yalnız son panel öncesi (dark pattern yok, çıkış hep kolay).
                HStack {
                    Spacer()
                    if currentPage < totalPages - 1 {
                        Button {
                            onFinish("skip", currentPage)
                        } label: {
                            Text("Skip")
                                .font(.inter(normalize(13), weight: .semibold))
                                .foregroundStyle(.white.opacity(0.5))
                                .padding(normalize(12))
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }
                }
                .padding(.top, normalizeHeight(8))
                .padding(.horizontal, normalizeWidth(8))

                TabView(selection: $currentPage) {
                    trustPanel.tag(0)
                    heartPanel.tag(1)
                    tempoPanel.tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.25), value: currentPage)

                // Nokta göstergesi (Onboarding deseni)
                HStack(spacing: normalizeWidth(8)) {
                    ForEach(0..<totalPages, id: \.self) { idx in
                        Circle()
                            .fill(idx == currentPage ? Color.brandCyan : .white.opacity(0.2))
                            .frame(width: normalize(8), height: normalize(8))
                            .scaleEffect(idx == currentPage ? 1.2 : 1.0)
                            .animation(.easeOut(duration: 0.18), value: currentPage)
                    }
                }
                .padding(.bottom, normalizeHeight(18))

                // CTA'lar
                VStack(spacing: normalizeHeight(10)) {
                    GradientButton(
                        // Hüküm süpürmesi: TR anahtarları hazırdı ama bağlı değildi —
                        // SEE PLANS abonelik hunisinin girişi TR cihazda EN kalıyordu.
                        title: currentPage == totalPages - 1
                            ? NSLocalizedString("carousel.cta.start", comment: "")
                            : NSLocalizedString("carousel.next", comment: ""),
                        gradientColors: [.brandCyan, .brandBlue]
                    ) {
                        hapticFeedback()
                        if currentPage < totalPages - 1 {
                            withAnimation(.easeInOut(duration: 0.25)) { currentPage += 1 }
                        } else {
                            onFinish("cta", currentPage)
                        }
                    }
                    .padding(.horizontal, normalizeWidth(20))

                    if currentPage == totalPages - 1 {
                        Button {
                            hapticFeedback()
                            onSeePlans("plans", currentPage)
                        } label: {
                            Text(LocalizedStringKey("carousel.cta.plans"))
                                .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                                .tracking(1.5)
                                .foregroundStyle(Color.brandAmber)
                                .padding(.vertical, normalizeHeight(6))
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }
                }
                .padding(.bottom, normalizeHeight(36))
            }
        }
    }

    // MARK: Paneller (RDL — statik glyph'ler, repeatForever yok)

    private func panel(
        icon: String,
        tint: Color,
        eyebrow: String,
        title: String,
        body bodyText: String
    ) -> some View {
        VStack(spacing: normalizeHeight(18)) {
            Spacer()

            ZStack {
                Circle()
                    .fill(RadialGradient(
                        colors: [tint.opacity(0.28), .clear],
                        center: .center, startRadius: 0, endRadius: normalize(70)
                    ))
                    .frame(width: normalize(130), height: normalize(130))
                Image(systemName: icon)
                    .font(.system(size: normalize(52), weight: .black))
                    .foregroundStyle(tint)
            }

            Text(eyebrow)
                .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                .foregroundStyle(tint)
                .tracking(3)

            Text(title)
                .font(.dmSans(normalize(24), weight: .bold))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)

            Text(bodyText)
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.horizontal, normalizeWidth(36))

            Spacer()
        }
    }

    /// Panel A — güven: iki para birimi, tek kural.
    /// P1X KANONU (inceleme kararı, build 232): kuyruk tek form — "earned in
    /// play." Dört varyant dolaşıyordu; serbest önek + tek kuyruk kuralı.
    private var trustPanel: some View {
        panel(
            icon: "lock.shield.fill",
            tint: .brandCyan,
            eyebrow: "◇  TWO CURRENCIES. ONE RULE.  ◇",
            title: NSLocalizedString("carousel.trust.title", comment: ""),
            body: NSLocalizedString("carousel.trust.body", comment: "")
        )
    }

    /// Panel B — kalp: LFA + doktrin (antrenman felsefesi tonu).
    private var heartPanel: some View {
        panel(
            icon: "scope",
            tint: .brandPurple,
            eyebrow: "◇  LFA — LASER FOCUS AGAIN  ◇",
            title: NSLocalizedString("carousel.heart.title", comment: ""),
            body: NSLocalizedString("carousel.heart.body", comment: "")
        )
    }

    /// Panel C — tempo: abonelik teaser'ı (baskısız).
    /// KARAR İHLALİ FIX'İ (build 232): "Skip the grind" konumlamanın tam
    /// tersiydi — bütün pazar zahmetsizlik satarken biz BEDELİ satıyoruz
    /// ("Gerçek disiplin. It is going to hurt more."). Zahmetsizlik İMA EDEN
    /// her cümle ihlaldir; tempo cümlesi vaadi hızlandırmaya bağlar,
    /// emeğin kendisini asla küçültmez.
    private var tempoPanel: some View {
        panel(
            icon: "crown.fill",
            tint: .brandAmber,
            eyebrow: "◇  YOUR TEMPO  ◇",
            title: NSLocalizedString("carousel.tempo.title", comment: ""),
            body: NSLocalizedString("carousel.tempo.body", comment: "")
        )
    }
}
