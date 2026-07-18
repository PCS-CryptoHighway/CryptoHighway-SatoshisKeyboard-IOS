//
//  FounderPeakCardHost.swift
//  CryptoHighway
//
//  MONEY IN peak-end hunisi — ilk KÂRLI kapanışın duygusal zirvesinde,
//  PnL kutlaması söndükten sonra ALTTAN kayan Founder kartı.
//
//  Kurallar:
//  - Host yüksek-frekans store OBSERVE ETMEZ (LFA tap invariant'ı);
//    founderVM/peakVM yayınları nadir. Gate'ler deneme ANINDA imperatif.
//  - Dark pattern YOK: "Maybe later" + backdrop-tap + swipe-down üçü de
//    kapatır; pencere sayacı GERÇEK (server-authoritative).
//  - founderFirstWinNudgeShown bayrağı yalnız kart FİİLEN sunulunca yakılır
//    (bloklu deneme hakkı sonraki kârlı kapanışa devreder).
//

import SwiftUI

struct FounderPeakCardHost: View {
    @EnvironmentObject var router: MainFlowRouter
    @ObservedObject private var peakVM = FounderPeakViewModel.shared
    @ObservedObject private var founderVM = FounderOfferViewModel.shared
    @State private var retryBudget = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            if peakVM.isPresented {
                // Backdrop — tap ile kapanır.
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                    .onTapGesture { peakVM.dismiss(reason: "backdrop") }
                    .transition(.opacity)

                FounderPeakCardView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(1)
            }
        }
        .animation(.spring(response: 0.42, dampingFraction: 0.85), value: peakVM.isPresented)
        .onReceive(
            NotificationCenter.default.publisher(for: .founderFirstWinCandidate)
        ) { _ in
            guard !UserDefaults.standard.bool(forKey: "founderFirstWinNudgeShown") else { return }
            founderVM.fetchIfStale()
            retryBudget = 15
            schedulePresentAttempt(after: 0.8)
        }
    }

    private func schedulePresentAttempt(after delay: TimeInterval) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            tryPresent()
        }
    }

    private func tryPresent() {
        guard !UserDefaults.standard.bool(forKey: "founderFirstWinNudgeShown"),
              !peakVM.isPresented
        else { return }

        // Kalıcı uygunluk: teklif gerçekten açık ve pencere canlı mı?
        guard let offer = founderVM.offer, offer.available, let pack = offer.pack,
              (founderVM.remainingSeconds() ?? 1) > 0
        else {
            // Teklif henüz fetch'lenmemiş olabilir — bütçeyle yeniden dene.
            retryScheduleIfBudget()
            return
        }

        // Anlık ortam gate'leri (imperatif — observation YOK):
        let disclaimerPending =
            !UserDefaults.standard.bool(forKey: "hasSeenFirstLaunchDisclaimer")
        let busy = !CelebrationExclusion.quietForAutoPresent
        let dailySceneOpen = DailyReturnViewModel.shared.isScenePresented
        let onLfaTab = router.selectedBottomTab == .lfa

        if disclaimerPending || busy || dailySceneOpen || onLfaTab {
            retryScheduleIfBudget()
            return
        }

        UserDefaults.standard.set(true, forKey: "founderFirstWinNudgeShown")
        peakVM.present(pack: pack)
    }

    private func retryScheduleIfBudget() {
        guard retryBudget > 0 else { return }
        retryBudget -= 1
        schedulePresentAttempt(after: 2.0)
    }
}

// MARK: - Kart

private struct FounderPeakCardView: View {
    @ObservedObject private var peakVM = FounderPeakViewModel.shared
    @ObservedObject private var founderVM = FounderOfferViewModel.shared

    var body: some View {
        VStack(spacing: normalizeHeight(12)) {
            if founderVM.justPurchased {
                successContent
            } else if let pack = peakVM.packSnapshot {
                offerContent(pack)
            }
        }
        .padding(.horizontal, normalizeWidth(20))
        .padding(.top, normalizeHeight(18))
        .padding(.bottom, normalizeHeight(28))
        .frame(maxWidth: .infinity)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: normalize(24),
                topTrailingRadius: normalize(24)
            )
            .fill(Color.deepNavy)
            .overlay(
                UnevenRoundedRectangle(
                    topLeadingRadius: normalize(24),
                    topTrailingRadius: normalize(24)
                )
                .strokeBorder(
                    LinearGradient(
                        colors: [Color(hex: "FACC15").opacity(0.6), Color.brandAmber.opacity(0.3)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 1.4
                )
            )
        )
        .gesture(
            DragGesture(minimumDistance: 24)
                .onEnded { value in
                    if value.translation.height > 40 {
                        peakVM.dismiss(reason: "swipe")
                    }
                }
        )
        .onChange(of: founderVM.justPurchased) { _, purchased in
            guard purchased else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                founderVM.acknowledgePurchaseCelebration()
                peakVM.dismiss(reason: "purchased")
            }
        }
    }

    // MARK: Teklif içeriği

    @ViewBuilder
    private func offerContent(_ pack: FounderPackDTO) -> some View {
        // Tutamaç çizgisi (swipe ipucu)
        Capsule()
            .fill(Color.white.opacity(0.2))
            .frame(width: normalizeWidth(36), height: 4)

        HStack(spacing: normalizeWidth(6)) {
            Image(systemName: "crown.fill")
                .font(.system(size: normalize(16), weight: .black))
            Text("FIRST WIN — FOUNDER WINDOW OPEN")
                .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                .tracking(1.2)
        }
        .foregroundStyle(Color(hex: "FACC15"))

        Text(pack.name)
            .font(.dmSans(normalize(20), weight: .bold))
            .foregroundStyle(.white)

        Text(FounderOfferViewModel.contentsLine(pack))
            .font(.inter(normalize(12), weight: .medium))
            .foregroundStyle(.colorTextMutedDark2)
            .multilineTextAlignment(.center)

        // GERÇEK geri sayım — server-authoritative pencere.
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let remaining = founderVM.remainingSeconds(now: context.date) ?? 0
            HStack(spacing: normalizeWidth(4)) {
                Image(systemName: "hourglass")
                    .font(.system(size: normalize(10), weight: .bold))
                Text("\(FounderOfferViewModel.countdownText(remaining)) LEFT")
                    .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                    .tracking(1)
            }
            .foregroundStyle(Color.brandAmber)
            .onChange(of: remaining <= 0) { _, expired in
                if expired { peakVM.dismiss(reason: "expired") }
            }
        }

        if let error = founderVM.errorMessage {
            Text(error)
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(Color.brandRed.opacity(0.9))
                .multilineTextAlignment(.center)
        }

        // CTA
        Button {
            hapticFeedback()
            founderVM.buy()
        } label: {
            Group {
                if founderVM.isPurchasing {
                    ProgressView().tint(Color(hex: "020E14"))
                } else {
                    Text("CLAIM FOUNDER — \(founderVM.displayPrice)")
                        .font(.system(size: normalize(14), weight: .black, design: .monospaced))
                        .tracking(1)
                }
            }
            .foregroundStyle(Color(hex: "020E14"))
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(14))
            .background(
                RoundedRectangle(cornerRadius: normalize(14))
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "FBBF24"), Color.brandAmber],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            )
        }
        .buttonStyle(LFAPressStyle())
        .disabled(founderVM.isPurchasing)

        // Kolay çıkış — dark pattern yok.
        Button {
            peakVM.dismiss(reason: "later")
        } label: {
            Text("Maybe later")
                .font(.inter(normalize(13), weight: .semibold))
                .foregroundStyle(.white.opacity(0.55))
                .padding(.vertical, normalizeHeight(6))
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: Başarı sahnesi (tek geçişli — repeatForever yok)

    private var successContent: some View {
        VStack(spacing: normalizeHeight(10)) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: normalize(44), weight: .black))
                .foregroundStyle(Color(hex: "FACC15"))
                .transition(.scale(scale: 0.6).combined(with: .opacity))

            Text("WELCOME TO THE FIRST WAVE")
                .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                .tracking(1.5)
                .foregroundStyle(.white)

            Text("Founder Pack unlocked.")
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
        }
        .padding(.vertical, normalizeHeight(18))
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: founderVM.justPurchased)
    }
}
