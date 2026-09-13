//
//  DojoHandoffHost.swift
//  CryptoHighway
//
//  MONEY IN — DÖNGÜ KAPANIŞI (Ryu). Vizyonun kalbi: LFA'da eğitil →
//  CryptoMarket'te test → ACI → dojo'ya dön. Satın alınan LFA buff'ı
//  (subscription Premium/Pro/Ultimate first-grant) teslim töreninden
//  (PackRevealHost) SONRA havada asılı kalmasın: oyuncuyu edge'i FİİLEN
//  hissedeceği tek yere — dojo'ya (LFA tab) — çağıran TEK, non-blocking,
//  kolay-yok-say navigasyon nudge'ı.
//
//  DÜRÜSTLÜK: yalnız FİİLEN LFA buff grant eden alımda açılır — PackRevealHost
//  teslim töreni bitince `.dojoHandoff` post eder (truth-gate kaynakta:
//  PackRevealPayload.grantsLFABuff). Basic / founder pack buff VERMEZ →
//  hand-off HİÇ yok. Gerçek bir olguyu söyler ("your edge is live"); sahte
//  aciliyet/geri-sayım/rigged reveal YOK. Saf navigasyon + copy — LFA
//  mekaniğine (tap-zone/gesture/combo) SIFIR temas (LFA donuk).
//
//  Tek-atış: spring slide-in, ~6.5s sonra auto-dismiss (kolay-yok-say),
//  swipe-down ile de kapanır. Full-screen DEĞİL (küçük alt CTA) → sting/
//  shake/flash yok → çift kutlama YARATMAZ; yine de quietForAutoPresent (+
//  coronation/achievement) gate'ler (başka kutlama/reveal üstüne asla açılmaz).
//  Zaten dojo kökündeyse (LFA tab + boş path) hiç açılmaz. Leaf host —
//  MainTabView'e yüksek-frekans store observation EKLENMEZ (router yalnız
//  nav'da yayınlar; DailyReturnSceneHost/FounderPeakCardHost emsali).
//

import SwiftUI

extension Notification.Name {
    /// LFA buff grant eden teslim töreni (PackRevealHost) kapanınca post edilir.
    /// object yok — truth-gate kaynakta (PackRevealPayload.grantsLFABuff).
    static let dojoHandoff = Notification.Name("dojoHandoff")
}

struct DojoHandoffHost: View {
    // Router yalnız tab/nav değişiminde yayınlar (nadir) — kabul edilebilir
    // desen (DailyReturnSceneHost). lfaStore OBSERVE EDİLMEZ.
    @EnvironmentObject var router: MainFlowRouter
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""

    @State private var visible = false
    /// Bloklu denemede sınırlı yeniden deneme (tek pending slot; ~24s pencere).
    @State private var retryBudget = 0
    @State private var dismissWork: DispatchWorkItem? = nil

    /// Kuşanılan doktrin accent'i; kuşanmasız → nötr brandCyan (brandGold ASLA).
    private var accent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? .brandCyan }

    var body: some View {
        ZStack(alignment: .bottom) {
            if visible {
                handoffPill
                    .padding(.horizontal, normalizeWidth(20))
                    .padding(.bottom, normalizeHeight(64))
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .dojoHandoff)) { _ in
            retryBudget = 12
            schedulePresent(after: 0.35)
        }
        // Denetim fix (simetri) — host sökülürse statik bayrak sızmasın.
        .onDisappear {
            if visible {
                CelebrationExclusion.dojoHandoffActive = false
                visible = false
            }
        }
    }

    // MARK: - Present / dismiss (imperatif gate — observation YOK)

    private func schedulePresent(after delay: TimeInterval) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { tryPresent() }
    }

    private func tryPresent() {
        guard !visible else { return }
        // Zaten dojo kökündeyse hand-off gereksiz — "return" derken oradaysan hayır.
        if router.selectedBottomTab == .streak && router.streakPath.isEmpty { return }
        // Ortam sakin mi? Başka kutlama / coronation / reveal / achievement /
        // AÇIK Daily Return sahnesi (denetim fix — kardeş gate) üstüne asla.
        let busy = !CelebrationExclusion.quietForAutoPresent
            || CelebrationExclusion.purchaseAscensionActive
            || CelebrationExclusion.achievementActive
            || DailyReturnViewModel.shared.isScenePresented
        if busy {
            guard retryBudget > 0 else { return }
            retryBudget -= 1
            schedulePresent(after: 2.0)
            return
        }
        // Denetim fix — exclusion artık ÇİFT yönlü: pill kendini de İLAN eder
        // (dojoHandoffActive → quietForAutoPresent) → başka auto-present üstüne binmez.
        CelebrationExclusion.dojoHandoffActive = true
        withAnimation(.spring(response: 0.42, dampingFraction: 0.85)) { visible = true }
        SFXManager.shared.haptic(.light)
        // Kolay-yok-say: otomatik kapanır (dark-pattern yok).
        let work = DispatchWorkItem { dismiss() }
        dismissWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 6.5, execute: work)
    }

    private func dismiss() {
        dismissWork?.cancel()
        dismissWork = nil
        CelebrationExclusion.dojoHandoffActive = false
        withAnimation(.easeIn(duration: 0.28)) { visible = false }
    }

    // MARK: - Navigasyon (saf routing — mevcut selectedBottomTab kanalı)

    private func route() {
        dismiss()
        hapticFeedback()
        SFXManager.shared.playEnhanced(ActionSound.tab)
        // Dojo kökünü garanti et (deep push varsa oyuna dön), sonra LFA tab.
        // Görünür LFA gameplay tab'ı `.streak` (showLfaTab=false → `.lfa` tag yok).
        router.streakPath.removeAll()
        router.selectedBottomTab = .streak
        router.activeTab = .streak
    }

    // MARK: - Pill

    private var handoffPill: some View {
        let a = accent
        return Button {
            route()
        } label: {
            HStack(spacing: normalizeWidth(12)) {
                Image(systemName: "scope")
                    .font(.system(size: normalize(20), weight: .bold))
                    .foregroundStyle(a)
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    // Denetim fix — "YOUR EDGE IS LIVE" tier'a göre yanlış iddia
                    // olabilirdi (buff aktivasyonu tier'a bağlı); "PROVISIONS LANDED"
                    // her buff-grant'te %100 server-truth (teslim backend-onaylı).
                    Text(LocalizedStringKey("handoff.provisions.title"))
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                        .foregroundStyle(a)
                        .tracking(2)
                    Text(LocalizedStringKey("handoff.provisions.body"))
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(.white)
                }
                Spacer(minLength: normalizeWidth(8))
                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(13), weight: .heavy))
                    .foregroundStyle(a.opacity(0.8))
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.vertical, normalizeHeight(12))
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.deepNavy.opacity(0.97))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .strokeBorder(
                                LinearGradient(
                                    colors: [a.opacity(0.5), a.opacity(0.12)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(color: a.opacity(0.18), radius: 14, y: 6)
            )
        }
        .buttonStyle(ScaleButtonStyle())
        .gesture(
            DragGesture(minimumDistance: 20)
                .onEnded { v in
                    if v.translation.height > 30 {
                        SFXManager.shared.haptic(.light)
                        dismiss()
                    }
                }
        )
    }
}
