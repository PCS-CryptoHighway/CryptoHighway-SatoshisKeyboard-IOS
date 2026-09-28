//
//  DisclaimerModal.swift
//  CryptoHighway
//
//  First-launch disclaimer — Apple reviewer'ın göreceği ilk ekran + brand-defining
//  "first impression". Refined minimalist (Apple onboarding hissi):
//   • Brand mark üstte (subtle dot + "CRYPTOHIGHWAY" mono caps)
//   • Title büyük, kalın
//   • Body monospaced, sayılar/listeler okunaklı
//   • Tek primary CTA: solid teal, hairline + subtle glow
//   • Backdrop: deep navy gradient + dim — material değil (modal gravity)
//   • Non-dismissible: tap-outside engellenir, sadece CTA accept
//

import SwiftUI

struct DisclaimerModal: View {
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel

    @State private var contentVisible: Bool = false

    var body: some View {
        ZStack {
            // Backdrop — derin gradient, opaque (non-dismissible mood)
            LinearGradient(
                colors: TemaYonetici.ortak.etkinTema == .pro ? [Color.zeminDerinlik, Color.deepNavy] : [Color.rdlZemin, Color.rdlDerinlik],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: normalizeHeight(8))

                card
                    .opacity(contentVisible ? 1 : 0)
                    .scaleEffect(contentVisible ? 1.0 : 0.96)
                    .animation(.spring(response: 0.55, dampingFraction: 0.82), value: contentVisible)

                Spacer(minLength: normalizeHeight(8))
            }
            .padding(.horizontal, normalizeWidth(20))
        }
        .onAppear {
            withAnimation { contentVisible = true }
            // İlk-açılış anı — hafif giriş sting'i (haptik ayrı, çift-tetik değil).
            SFXManager.shared.playEnhanced(.login)
            SFXManager.shared.haptic(.light)
            // ÖLÇÜM (2026-08-06): ilk oturumun en uzun okuma yükü buradaydı ve
            // tek satır telemetrisi yoktu — kaç kişi gördü, kaç kişi kabul etti,
            // kaç kişi tam burada uygulamayı kapattı: bilinmiyordu. Anonim
            // kanaldan gider (bu ekran auth'tan ÖNCE görülür; AnalyticsManager
            // yapısal olarak göremez). Akış DEĞİŞMEZ — modal'ın kapatılamaz
            // oluşu compliance gereği aynen korunur; yalnız gözlemliyoruz.
            FunnelTelemetry.shared.emit(.disclaimerView, dedupe: "disclaimer_view")
            // N-10 (2026-08-11) — bu modal KAPATILAMAZ; ekrandayken hiçbir
            // auto-present kart üstüne binemez. Kapıyı modalın kendisi yakar.
            CelebrationExclusion.firstLaunchDisclaimerBlocking = true
        }
        .onDisappear {
            CelebrationExclusion.firstLaunchDisclaimerBlocking = false
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: 0) {
            // MARK: Brand mark (refined)
            HStack(spacing: normalizeWidth(6)) {
                Circle()
                    .fill(Color.brandCyan)
                    .frame(width: normalize(6), height: normalize(6))
                Text("CRYPTOHIGHWAY")
                    .foregroundStyle(Color.brandCyan)
                    .rdlYazi(.bolum)
            }
            .padding(.top, normalizeHeight(24))
            .padding(.horizontal, normalizeWidth(24))

            // MARK: Title
            Text(disclaimerVM.firstLaunchTitle)
                .font(.inter(normalize(20), weight: .black))
                .foregroundStyle(.colorTextDark)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, normalizeHeight(12))
                .padding(.horizontal, normalizeWidth(24))

            // MARK: Hairline divider
            Rectangle()
                .fill(.colorTextDark.opacity(0.08))
                .frame(height: 0.5)
                .padding(.horizontal, normalizeWidth(24))
                .padding(.top, normalizeHeight(20))

            // MARK: Body — monospaced for legal-grade readability
            ScrollView(showsIndicators: false) {
                Text(disclaimerVM.firstLaunchBody)
                    .font(.system(size: normalize(12), weight: .regular, design: .monospaced))
                    .foregroundStyle(.colorTextDark.opacity(0.78))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(4)
                    .padding(.horizontal, normalizeWidth(24))
                    .padding(.vertical, normalizeHeight(16))
            }
            .frame(maxHeight: normalizeHeight(420))
            // İ-11 — 24pt STATİK alt fade: metnin kesildiği yerde "devamı
            // var" ipucu. Animasyonsuz, dokunuşu yutmaz.
            .overlay(alignment: .bottom) {
                LinearGradient(
                    colors: [Color.kartLacivert.opacity(0), Color.kartLacivert],
                    startPoint: .top, endPoint: .bottom
                )
                .frame(height: normalizeHeight(24))
                .allowsHitTesting(false)
            }

            // MARK: Hairline divider
            Rectangle()
                .fill(.colorTextDark.opacity(0.08))
                .frame(height: 0.5)
                .padding(.horizontal, normalizeWidth(24))

            // MARK: Primary CTA
            Button {
                SFXManager.shared.play(.success, haptic: .successPop)
                FunnelTelemetry.shared.emit(.disclaimerAccept, dedupe: "disclaimer_accept")
                withAnimation(RDLMotion.honest(RDLMotion.reveal)) { contentVisible = false }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
                    disclaimerVM.dismissFirstLaunch()
                }
            } label: {
                HStack(spacing: normalizeWidth(8)) {
                    // `.uppercased()` yerele duyarsızdı (Türkçe i → I).
                    Text(disclaimerVM.firstLaunchAcceptLabel)
                        .textCase(.uppercase)
                        .font(.inter(normalize(13), weight: .black))
                        .tracking(2)
                    Image(systemName: "arrow.right")
                        .font(.system(size: normalize(11), weight: .bold))
                }
                .foregroundStyle(Color.rdlVurguUstu)
                .frame(maxWidth: .infinity)
                .padding(.vertical, normalizeHeight(16))
                .background(
                    RoundedRectangle(cornerRadius: normalize(12), style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.brandCyan, Color.brandGreen],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color.brandCyan.glowShadow(), radius: 18, y: 4)
                )
            }
            .buttonStyle(ScaleButtonStyle())
            .padding(.horizontal, normalizeWidth(20))
            .padding(.top, normalizeHeight(20))
            .padding(.bottom, normalizeHeight(24))
        }
        .background(
            RoundedRectangle(cornerRadius: normalize(16), style: .continuous)
                .fill(Color.kartLacivert)
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(16), style: .continuous)
                        .strokeBorder(Color.brandCyan.opacity(0.10), lineWidth: 0.5)
                )
                .shadow(color: Color.brandCyan.opacity(0.15), radius: 50, y: 0)
                .shadow(color: .black.opacity(0.6), radius: 24, y: 8)
        )
    }
}
