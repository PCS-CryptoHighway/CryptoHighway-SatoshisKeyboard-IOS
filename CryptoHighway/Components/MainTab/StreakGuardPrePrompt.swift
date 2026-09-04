//
//  StreakGuardPrePrompt.swift
//  CryptoHighway
//
//  ADIM-6 [22] (2026-08-15) — GUARD THE STREAK ön-kartı.
//
//  Sistem bildirim-izni diyaloğu iOS'ta ÖMÜRDE BİR kez sorulabilir; soğuk
//  sorulup reddedilirse geri dönüş yalnız Ayarlar'dan. Bugüne dek diyalog
//  disclaimer kapanır kapanmaz bağlamsız ateşleniyordu (N-22 yalnız
//  ÇARPIŞMAYI çözmüştü, bağlamsızlığı değil). Bu kart araya girer:
//  .notDetermined'da sistem diyaloğu YAKILMAZ — önce oyuncuya NEDEN izin
//  istendiği söylenir (zincir gün sonunda kırılır; hatırlatma onu korur).
//  "KORU" derse sistem diyaloğu o niyetin üstüne gelir; "Şimdi değil"
//  derse diyalog el değmemiş kalır (Ayarlar yolu + ileride gerçek bağlam).
//
//  Tören defteri: mekanizma 1 (CelebrationExclusion başlığındaki tablo) —
//  quietForAutoPresent OKUR ve kendi bayrağını İLAN EDER. İlk oturum
//  kalabalıksa (carousel/coachmark/dōjō) sunum 90 sn içinde sessizlik
//  bulamazsa VAZGEÇER ve tek-atış bayrağı YAKILMAZ → bir sonraki açılış
//  yeniden dener. Bayrak yalnız kart GERÇEKTEN görüldüğünde yanar.
//

import SwiftUI

extension Notification.Name {
    /// MainTabView'ın izin tetikleri (.notDetermined dalı) bu sinyali atar;
    /// köprü sessizlik bulunca kartı sunar.
    static let streakGuardAsk = Notification.Name("streakGuardAsk")
}

/// MainTabView zincirine tek modifier ekler (bilinen type-check sınırı,
/// AccountLinkBridge deseni) ve köke reaktif kaynak sokmaz.
struct StreakGuardBridge: ViewModifier {
    @EnvironmentObject var notificationsVM: NotificationsDevicesViewModel
    @State private var visible = false
    @State private var polling = false

    /// ⚠ `ProbeDefaultsSeed:78` bu anahtarı LİTERAL yazar (tip dosya-özel) — ikisi birlikte değişir.
    private static let shownKey = "notif.preprompt.shown"

    func body(content: Content) -> some View {
        content
            .onReceive(NotificationCenter.default.publisher(for: .streakGuardAsk)) { _ in
                guard !polling else { return }
                polling = true
                tryPresent(deadline: Date().addingTimeInterval(90))
            }
            .overlay {
                if visible {
                    card
                        .transition(.scale(scale: 0.94).combined(with: .opacity))
                }
            }
    }

    // MARK: - Sunum döngüsü (İ-02 süre-tabanlı retry deseni)

    private func tryPresent(deadline: Date) {
        guard !visible, !UserDefaults.standard.bool(forKey: Self.shownKey) else {
            polling = false
            return
        }
        if CelebrationExclusion.quietForAutoPresent {
            // Tek-atış bayrağı yalnız GERÇEK sunumda yanar (dürüst tek-atış).
            UserDefaults.standard.set(true, forKey: Self.shownKey)
            CelebrationExclusion.streakGuardActive = true
            withAnimation(.spring(response: 0.34, dampingFraction: 0.86)) {
                visible = true
            }
            AnalyticsManager.shared.track("push_preprompt_shown")
        } else if Date() < deadline {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                tryPresent(deadline: deadline)
            }
        } else {
            // Sessizlik bulunamadı — bayrak yanmadı, sonraki açılış dener.
            polling = false
        }
    }

    private func accept() {
        withAnimation(.easeOut(duration: 0.22)) { visible = false }
        CelebrationExclusion.streakGuardActive = false
        AnalyticsManager.shared.track("push_preprompt_accept")
        // .notDetermined → sistem diyaloğu ŞİMDİ, oyuncunun niyeti üstüne.
        notificationsVM.requestPermissionAndRegister()
    }

    private func decline() {
        withAnimation(.easeOut(duration: 0.22)) { visible = false }
        CelebrationExclusion.streakGuardActive = false
        AnalyticsManager.shared.track("push_preprompt_decline")
        // Sistem diyaloğu el değmemiş kaldı — Ayarlar yolu açık.
    }

    // MARK: - Kart (statik; repeatForever YOK, ekran başına tek .ceremony yok)

    private var card: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()

            VStack(spacing: normalizeHeight(10)) {
                Image(systemName: "bell.badge")
                    .font(.system(size: normalize(26), weight: .semibold))
                    .foregroundStyle(Color.brandCyan)

                Text(AppLocale.t("notif.preprompt.title"))
                    .font(.system(size: normalize(14), weight: .bold, design: .monospaced))
                    .tracking(1.0)
                    .foregroundStyle(.colorTextDark)

                Text(AppLocale.t("notif.preprompt.body"))
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(8))

                Button {
                    hapticFeedback()
                    accept()
                } label: {
                    Text(AppLocale.t("notif.preprompt.cta"))
                        .font(.inter(normalize(13), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .frame(maxWidth: .infinity)
                        .frame(height: normalizeHeight(42))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(.colorPrimary1)
                        )
                }
                .buttonStyle(LFAPressStyle())
                .padding(.top, normalizeHeight(6))

                // his:[YOK] — bildirim izni REDDİ; reddi hisle işaretlemek onu bir kayıp gibi gösterir — kapanış sessiz kalır.
                Button {
                    decline()
                } label: {
                    Text(AppLocale.t("notif.preprompt.later"))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                        .frame(height: normalizeHeight(32))
                }
            }
            .padding(.horizontal, normalizeWidth(20))
            .padding(.vertical, normalizeHeight(20))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.colorTabBar.opacity(0.97))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .stroke(Color.brandCyan.opacity(0.3), lineWidth: 1)
                    )
                    .shadow(color: Color.brandCyan.opacity(0.15), radius: 14)
            )
            .padding(.horizontal, normalizeWidth(36))
        }
    }
}
