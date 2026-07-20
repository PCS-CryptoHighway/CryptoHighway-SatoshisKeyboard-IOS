//
//  Onboarding.swift
//  CryptoHighway
//
//  Multi-page first-launch onboarding flow. Each page teaches one core
//  concept so a fresh player can grasp the game in ~30 seconds before
//  ever tapping Activity. Pages are swipeable + skip-able.
//
//  Plan §29 — onboarding/first-run experience polish. Goal: opener can
//  immediately understand "what is this game?" without trial-and-error.
//

import SwiftUI

struct Onboarding: View {
    var onFinished: () -> Void = {}

    @State private var currentPage: Int = 0
    private let totalPages = 5

    var body: some View {
        ZStack {
            // Brand backdrop
            Color.colorBackgroundDark.ignoresSafeArea()

            VStack(spacing: 0) {
                // Skip button (top-right) — always available so user isn't trapped
                HStack {
                    Spacer()
                    if currentPage < totalPages - 1 {
                        Button("Skip") {
                            onFinished()
                        }
                        .font(.dmSans(14, weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.55))
                        .padding(.trailing, normalizeWidth(20))
                        .padding(.top, normalizeHeight(16))
                    }
                }
                .frame(height: normalizeHeight(44))

                // Pageable carousel
                TabView(selection: $currentPage) {
                    welcomePage.tag(0)
                    lfaPage.tag(1)
                    streakPage.tag(2)
                    forgePage.tag(3)
                    finalPage.tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.25), value: currentPage)

                // Custom page indicator dots
                HStack(spacing: normalizeWidth(8)) {
                    ForEach(0..<totalPages, id: \.self) { idx in
                        Circle()
                            .fill(idx == currentPage ? Color.brandCyan : .colorTextDark.opacity(0.25))
                            .frame(width: normalize(8), height: normalize(8))
                            .scaleEffect(idx == currentPage ? 1.2 : 1.0)
                            .animation(.easeOut(duration: 0.18), value: currentPage)
                    }
                }
                .padding(.bottom, normalizeHeight(20))

                // CTA — Next / Get Started
                GradientButton(
                    title: currentPage == totalPages - 1 ? "Get Started" : "Next",
                    gradientColors: [.brandCyan, .brandBlue]
                ) {
                    if currentPage < totalPages - 1 {
                        // Vizyon sayfası ilerletme — yumuşak adım (feeling).
                        SFXManager.shared.playEnhanced(.step, haptic: .light)
                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentPage += 1
                        }
                    } else {
                        // Oyuna ilk giriş eşiği — enerji sting'i + başarı (winner feeling).
                        SFXManager.shared.playEnhanced(.login, haptic: .successPop)
                        onFinished()
                    }
                }
                .padding(.horizontal, normalizeWidth(20))
                .padding(.bottom, normalizeHeight(40))
            }
        }
    }

    // MARK: - Page 1: Welcome

    private var welcomePage: some View {
        VStack(spacing: normalizeHeight(24)) {
            Spacer()

            Image("cryptohighway")
                .resizable()
                .scaledToFit()
                .frame(width: normalizeHeight(220), height: normalizeHeight(220))

            VStack(spacing: normalizeHeight(8)) {
                Text("SIMULATED FOCUS TRAINING")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.brandCyan.opacity(0.85))
                    .tracking(2.5)

                Text("CryptoHighway")
                    .font(.dmSans(34, weight: .bold))
                    .foregroundStyle(Color.brandCyan)

                // Plan §60 PASS 11 — Localizable.strings line 372 ile sync
                // ("Build" not "Forge" — TR locale fallback English'i önler)
                Text("Train your focus. Build your streak.")
                    .font(.dmSans(18, weight: .medium))
                    .foregroundStyle(.colorTextDark)
                    .multilineTextAlignment(.center)
            }

            Text("A simulated sci-fi focus-training game.\nNothing here is real money — just deep play.")
                .font(.dmSans(14, weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.55))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(28))
                .fixedSize(horizontal: false, vertical: true)

            Spacer()
        }
        .padding(.horizontal, normalizeWidth(20))
    }

    // MARK: - Page 2: LFA Core

    private var lfaPage: some View {
        VStack(spacing: normalizeHeight(20)) {
            Spacer()

            Image(systemName: "scope")
                .font(.system(size: normalize(80), weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.brandCyan, Color.tierParagon],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(spacing: normalizeHeight(8)) {
                Text("THE HEART OF THE GAME")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.brandCyan.opacity(0.85))
                    .tracking(2.5)

                Text("Laser Focus Again")
                    .font(.dmSans(28, weight: .bold))
                    .foregroundStyle(.colorTextDark)

                Text("The heart of the game.")
                    .font(.dmSans(15, weight: .medium))
                    .foregroundStyle(Color.brandCyan)
            }

            VStack(alignment: .leading, spacing: normalizeHeight(14)) {
                onboardingPoint(icon: "hand.tap.fill", color: "2DD4A8", text: "Tap & swipe to build your combo")
                onboardingPoint(icon: "bolt.trianglebadge.exclamationmark.fill", color: "F59E0B", text: "Chain into Ultimate, then Omegatsu")
                onboardingPoint(icon: "star.fill", color: "FFD700", text: "Complete an Omegatsu — earn rewards")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, normalizeWidth(28))

            Spacer()
        }
        .padding(.horizontal, normalizeWidth(20))
    }

    // MARK: - Page 3: Streak

    private var streakPage: some View {
        VStack(spacing: normalizeHeight(20)) {
            Spacer()

            Image(systemName: "flame.fill")
                .font(.system(size: normalize(80), weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.tierAncient, Color.brandRed],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(spacing: normalizeHeight(8)) {
                Text("DISCIPLINE PROTOCOL")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.tierAncient.opacity(0.85))
                    .tracking(2.5)

                Text("Build Your Streak")
                    .font(.dmSans(28, weight: .bold))
                    .foregroundStyle(.colorTextDark)

                Text("One Omegatsu a day.")
                    .font(.dmSans(15, weight: .medium))
                    .foregroundStyle(Color.tierAncient)
            }

            VStack(alignment: .leading, spacing: normalizeHeight(14)) {
                onboardingPoint(icon: "calendar", color: "F97316", text: "Show up every day to keep the flame")
                onboardingPoint(icon: "chart.line.uptrend.xyaxis", color: "2DD4A8", text: "Streak compounds your Omegatsu drops")
                onboardingPoint(icon: "exclamationmark.triangle.fill", color: "EF4444", text: "Miss a day — back to zero. Discipline matters.")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, normalizeWidth(28))

            Spacer()
        }
        .padding(.horizontal, normalizeWidth(20))
    }

    // MARK: - Page 4: Forge

    private var forgePage: some View {
        VStack(spacing: normalizeHeight(20)) {
            Spacer()

            Image(systemName: "sparkles")
                .font(.system(size: normalize(80), weight: .light))
                // Yeni oyuncu henüz hiçbir şey kazanmamışken brandGold yakılmaz
                // (kazanılan-yalnız kanonu); token seremoni/relic katına rezerve.
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.tierAncient, Color.tierParagon],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(spacing: normalizeHeight(8)) {
                Text("THE LADDER")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.tierAncient.opacity(0.85))
                    .tracking(2.5)

                Text("Quantum Forge")
                    .font(.dmSans(28, weight: .bold))
                    .foregroundStyle(.colorTextDark)

                Text("Upgrade your gear.")
                    .font(.dmSans(15, weight: .medium))
                    .foregroundStyle(Color.tierAncient)
            }

            VStack(alignment: .leading, spacing: normalizeHeight(14)) {
                onboardingPoint(icon: "arrow.up.circle.fill", color: "F97316", text: "Standard → Paragon → Ancient → Primal Ancient")
                onboardingPoint(icon: "checkmark.seal.fill", color: "2DD4A8", text: "Always a 100% guaranteed path with max resources")
                onboardingPoint(icon: "percent", color: "60A5FA", text: "Probability shown before you commit — no surprises")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, normalizeWidth(28))

            Spacer()
        }
        .padding(.horizontal, normalizeWidth(20))
    }

    // MARK: - Page 5: Final / Dive In

    private var finalPage: some View {
        VStack(spacing: normalizeHeight(20)) {
            Spacer()

            Image(systemName: "bolt.heart.fill")
                .font(.system(size: normalize(80), weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.brandCyan, Color.brandBlue],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(spacing: normalizeHeight(8)) {
                Text("FIRST CHAIN AWAITS")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.brandCyan.opacity(0.85))
                    .tracking(2.5)

                Text("Ready to Begin?")
                    .font(.dmSans(28, weight: .bold))
                    .foregroundStyle(.colorTextDark)

                Text("Your first Omegatsu is waiting.")
                    .font(.dmSans(15, weight: .medium))
                    .foregroundStyle(Color.brandCyan)
            }

            VStack(alignment: .leading, spacing: normalizeHeight(14)) {
                // FIX (audit HIGH): 'Activity tab' artık gizli (showActivityTab=false). LFA
                // ana tab (LFAGame) olarak erişiliyor — gizli/olmayan tab'a yönlendirme kaldırıldı.
                onboardingPoint(icon: "1.circle.fill", color: "2DD4A8", text: "Open Laser Focus Again — your core focus game")
                onboardingPoint(icon: "2.circle.fill", color: "F59E0B", text: "Tap to start. Chase the chain.")
                onboardingPoint(icon: "3.circle.fill", color: "FFD700", text: "Complete one Omegatsu — your first streak day")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, normalizeWidth(28))

            Spacer()
        }
        .padding(.horizontal, normalizeWidth(20))
    }

    // MARK: - Helper: Bullet Point Row

    private func onboardingPoint(icon: String, color: String, text: String) -> some View {
        HStack(spacing: normalizeWidth(12)) {
            Image(systemName: icon)
                .font(.system(size: normalize(18), weight: .semibold))
                .foregroundStyle(Color(hex: color))
                .frame(width: normalize(28))
            Text(text)
                .font(.dmSans(14, weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.85))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}

#Preview {
    Onboarding()
}
