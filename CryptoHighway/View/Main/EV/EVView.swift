//
//  EVView.swift
//  CryptoHighway
//
//  EV — yeni anatominin KÖK ekranı. Kaynak: anatomi-tuvali/Main.dc.html
//
//  NE OLDUĞU: Uygulamanın açıldığı yer. Dōjō'nun EŞİĞİ.
//  NE OLMADIĞI: Dashboard. Menü. Karşılama koridoru.
//  (EV'e quest/PnL/market kartı SIZMAZ — DOKUNULMAZ.)
//
//  TUVALDEKİ DİZİLİM (yukarıdan aşağı):
//    · doktrin atmosferi (altın radyal + vinyet)
//    · 3 halka amblemi — usta NEZARET EDİYOR (beklemiyor)
//    · kimlik şeridi: avatar(=çekmece) · unvan · streak · zil
//    · TME şeridi: WILL · oturum pipleri · ASK · ATTACK
//    · esneme boşluğu
//    · DOMİNANT oynanabilir kart (SPEC §4: `InstantComboView`)
//    · (tek tuş MainTabView'ın safeAreaInset'inde — her ekranda aynı yerde)
//
//  🔴 YENİDEN YAZILDI (2026-08-30): önceki gövde ekrana SIĞMIYORDU ve
//  taşan parçalar dokunuş almıyordu — tuşlar çiziliyor ama basılmıyordu.
//  Bu sürüm sığmayı ÖLÇÜLEBİLİR kılar: tek `VStack`, tek esneme, sabit
//  yükseklikli kart. Her eklenen parça gerçek parmak testiyle doğrulanır.
//

import SwiftUI

struct EVView: View {
    @EnvironmentObject private var router: MainFlowRouter
    @Binding var showSidebar: Bool

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    private var accent: Color { worn?.accent ?? .brandCyan }

#if DEBUG
    /// Kanıt sayacı — kapının eylemi GERÇEKTEN koşuyor mu (kare değil, sayı).
    @State private var dbgTap: Int = 0
#endif

    init(showSidebar: Binding<Bool> = .constant(false)) {
        self._showSidebar = showSidebar
    }

    var body: some View {
        ZStack {
            // 1 — DOKTRİN ATMOSFERİ (tuval: altın radyal + alt vinyet)
            Color.deepNavy.ignoresSafeArea()
            RadialGradient(
                colors: [accent.opacity(0.10), .clear],
                center: .init(x: 0.5, y: 0.0), startRadius: 0, endRadius: 420
            )
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 0) {
                identityStrip
                    .padding(.horizontal, 16)
                    .padding(.top, 6)

                Spacer(minLength: 0)

                playableCard
                    .padding(.horizontal, 16)

                Spacer(minLength: 0)
            }
        }
        .onAppear { router.pageTitle = "" }
        .ekranKimligi("ev.root")
    }

    // MARK: - Kimlik şeridi

    private var identityStrip: some View {
        HStack(spacing: 10) {
            Button {
                SFXManager.shared.playEnhanced(.tap, haptic: .light)
                withAnimation(RDLMotion.panel) { showSidebar = true }
            } label: {
                Circle()
                    .fill(Color.colorBlack.opacity(0.2))
                    .frame(width: 36, height: 36)
                    .overlay(Circle().stroke(accent.opacity(0.45), lineWidth: 1))
                    .overlay(
                        Image(systemName: "person")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(accent)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("ev.avatar")
            .accessibilityLabel(AppLocale.t("a11y.ev.drawer"))

            VStack(alignment: .leading, spacing: 1) {
                Text(worn?.title ?? "UNSWORN")
                    .font(.dmSans(13, weight: .semibold))
                    .kerning(1.4)
                    .foregroundStyle(worn == nil ? Color.brandMuted : accent)
                // KORUNAN EN — ThresholdGate'in kanonik kapı adı. Çevrilmez.
                Text(verbatim: "the highway remembers you")
                    .font(.dmSans(11, weight: .medium))
                    .foregroundStyle(Color.colorTextDark.opacity(0.6))
            }

            Spacer(minLength: 0)

            Button {
                SFXManager.shared.playEnhanced(.tap, haptic: .light)
                router.pushNotificationsScreen()
            } label: {
                Circle()
                    .fill(Color.colorBlack.opacity(0.2))
                    .frame(width: 34, height: 34)
                    .overlay(
                        Image(systemName: "bell")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Color.colorTextDark.opacity(0.85))
                    )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("ev.bell")
            .accessibilityLabel(AppLocale.t("a11y.ev.notifications"))
        }
    }

    // MARK: - Oynanabilir kart

    private var playableCard: some View {
        VStack(spacing: 10) {
            Text(verbatim: "◇ THE CHAMBER IS OPEN ◇")
                .font(.dmSans(12, weight: .bold))
                .kerning(2.2)
                .foregroundStyle(accent)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(verbatim: "tap to begin")
                .font(.dmSans(26, weight: .bold))
                .foregroundStyle(.white)
                .padding(.top, 8)

            Text(AppLocale.t("ev.card.sub"))
                .font(.dmSans(14, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.6))
                .padding(.bottom, 6)

            Rectangle()
                .fill(Color.white.opacity(0.10))
                .frame(height: 1)

            Button {
#if DEBUG
                dbgTap += 1
#endif
                SFXManager.shared.playEnhanced(.tap, haptic: .light)
                router.pushLFA()
            } label: {
                HStack(spacing: 6) {
#if DEBUG
                    Text(verbatim: "TAP=\(dbgTap) EV=\(router.evPath.count)")
                        .font(.dmSans(11, weight: .medium))
                        .foregroundStyle(Color.colorTextDark.opacity(0.5))
#else
                    Text(AppLocale.t("ev.enter.depth"))
                        .font(.dmSans(11, weight: .medium))
                        .foregroundStyle(Color.colorTextDark.opacity(0.5))
#endif
                    Spacer(minLength: 0)
                    Text(AppLocale.t("ev.enter.cta"))
                        .font(.dmSans(13, weight: .bold))
                        .kerning(1.2)
                        .foregroundStyle(Color.brand)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.brand)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("ev.enterRoom")
        }
        .padding(.horizontal, 18)
        .padding(.top, 22)
        .padding(.bottom, 14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.colorBlack.opacity(0.28))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(accent.opacity(0.28), lineWidth: 1)
                )
        )
    }
}
