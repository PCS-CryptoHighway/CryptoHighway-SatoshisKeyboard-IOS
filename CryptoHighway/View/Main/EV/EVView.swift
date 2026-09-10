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
    /// ODA'ya geçiş — matruşkanın bir alt halkası. Kök (`MainTabView`) verir;
    /// EV yalnız KAPIYI çizer, nereye açıldığını bilmez (SPEC §1).
    var onOdayaGir: () -> Void = {}

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    private var accent: Color { worn?.accent ?? .brandCyan }

    init(showSidebar: Binding<Bool> = .constant(false),
         onOdayaGir: @escaping () -> Void = {}) {
        self._showSidebar = showSidebar
        self.onOdayaGir = onOdayaGir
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
                withAnimation(RDLMotion.honest(RDLMotion.panel)) { showSidebar = true }
            } label: {
                Circle()
                    .fill(Color.colorBlack.opacity(0.2))
                    .frame(width: 36, height: 36)
                    .overlay(Circle().stroke(accent.opacity(0.45), lineWidth: 1))
                    .overlay(
                        Image(systemName: "person")
                            .font(.interOlcekli(16, relativeTo: .callout, weight: .medium))
                            .foregroundStyle(accent)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("ev.avatar")
            .accessibilityLabel(AppLocale.t("a11y.ev.drawer"))

            VStack(alignment: .leading, spacing: 1) {
                Text(worn?.title ?? "UNSWORN")
                    .font(.interOlcekli(13, relativeTo: .footnote, weight: .semibold))
                    .kerning(1.4)
                    .foregroundStyle(worn == nil ? Color.brandMuted : accent)
                // KORUNAN EN — ThresholdGate'in kanonik kapı adı. Çevrilmez.
                Text(verbatim: "the highway remembers you")
                    .font(.interOlcekli(11, relativeTo: .caption2, weight: .medium))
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
                            .font(.interOlcekli(15, relativeTo: .subheadline, weight: .medium))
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
                .font(.interOlcekli(12, relativeTo: .caption, weight: .bold))
                .kerning(2.2)
                .foregroundStyle(accent)
                .frame(maxWidth: .infinity, alignment: .leading)

            Text(verbatim: "tap to begin")
                .font(.interOlcekli(26, relativeTo: .title, weight: .bold))
                .foregroundStyle(.white)
                .padding(.top, 8)

            Text(AppLocale.t("ev.card.sub"))
                .font(.interOlcekli(14, relativeTo: .footnote, weight: .regular))
                .foregroundStyle(Color.colorTextDark.opacity(0.6))
                .padding(.bottom, 6)

            Rectangle()
                .fill(Color.white.opacity(0.10))
                .frame(height: 1)

            Button {
                SFXManager.shared.playEnhanced(.tap, haptic: .light)
                onOdayaGir()
            } label: {
                HStack(spacing: 6) {
                    Text(AppLocale.t("ev.enter.depth"))
                        .font(.interOlcekli(11, relativeTo: .caption2, weight: .medium))
                        .foregroundStyle(Color.colorTextDark.opacity(0.5))
                    Spacer(minLength: 0)
                    Text(AppLocale.t("ev.enter.cta"))
                        .font(.interOlcekli(13, relativeTo: .footnote, weight: .bold))
                        .kerning(1.2)
                        .foregroundStyle(Color.brand)
                    Image(systemName: "chevron.right")
                        .font(.interOlcekli(12, relativeTo: .caption, weight: .bold))
                        .foregroundStyle(Color.brand)
                }
                .padding(.vertical, 6)
                .contentShape(Rectangle())
            }
            .buttonStyle(ScaleButtonStyle())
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
