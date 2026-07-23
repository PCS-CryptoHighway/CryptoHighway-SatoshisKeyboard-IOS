//
//  Settings.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct Settings: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var appInfoVM: AppInfoViewModel
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel
    @AppStorage("app_language") var currentLanguage: String = "en"

    @State private var showAppVersion: Bool = false
    @State private var showPrivacyPolicy: Bool = false
    @State private var showTerms: Bool = false
    @State private var emailCopied: Bool = false
    // Audio + haptic toggles — bound to SFXManager preferences.
    @AppStorage("sfxEnabled") private var sfxEnabled: Bool = true
    @AppStorage("hapticEnabled") private var hapticEnabled: Bool = true
    @AppStorage("ambienceEnabled") private var ambienceEnabled: Bool = true
    // Görsel efekt kontrolleri — kalite preset'i + bireysel aç/kapa (EffectsSettings).
    @AppStorage(EffectsSettings.kQuality) private var fxQuality: String = EffectQuality.max.rawValue
    @AppStorage(EffectsSettings.kPops) private var fxPops: Bool = true
    @AppStorage(EffectsSettings.kFlashes) private var fxFlashes: Bool = true
    @AppStorage(EffectsSettings.kScreenShake) private var fxShake: Bool = true
    @AppStorage(EffectsSettings.kGlow) private var fxGlow: Bool = true
    @AppStorage(EffectsSettings.kSlash) private var fxSlash: Bool = true
    @AppStorage(EffectsSettings.kAmbient) private var fxAmbient: Bool = true
    // UpgradeBadge kullanıcı X ile kapatınca gizlenir (audit: butonlar ölüydü).
    @AppStorage("upgradeBadgeDismissed") private var upgradeBadgeDismissed: Bool = false
    // Ryu Etkisi — kuşanılan doktrin Settings girişinde present olur (WR hesap
    // paneli kimliğinle karşılar). Kuşanma yoksa nötr — hiçbir ek iz yok.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: worn)

            // 2026-05-02 — LFALaser scaffolding.
            VStack(spacing: 0) {
                Spacer().frame(height: normalizeHeight(60))
                StarfieldBackdrop(
                    starCount: 36,
                    height: normalizeHeight(220),
                    accent: Color.brandCyan
                )
                .allowsHitTesting(false)
                Spacer()
            }
            .ignoresSafeArea(edges: .horizontal)

            settingsContent()
        }
        .safeAreaInset(
            edge: .bottom,
            content: {
                HStack {
                    Text("Version") + Text(verbatim: " \(appInfoVM.localAppVersion)")
                    Text("All Right Reserved")
                }
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
            }
        )
        .listenToLiveEquity(using: userVM)
        .sheet(isPresented: $showAppVersion) {
            AppVersionSheet()
        }
        .preference(key: TabBarHiddenKey.self, value: true)
        .pageTitle("Settings")
    }
}

#Preview {
    Settings()
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(AppInfoViewModel())
        .environmentObject(RealTimeViewModel())
}

extension Settings {
    private func settingsContent() -> some View {
        VStack(spacing: 0) {

            HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")
            
            if !upgradeBadgeDismissed {
                UpgradeBadge(
                    onUpgrade: { router.pushPurchase(tab: .subscriptions) },
                    onClose: { withAnimation { upgradeBadgeDismissed = true } }
                )
                .padding(.top, normalizeHeight(20))
            }
            
            UserCard(imageName: authVM.user?.avatarUrl ?? "human_1", name: authVM.user?.name ?? "—", username: authVM.user?.username ?? "—")
            .padding(.top, normalizeHeight(16))

            ScrollView(showsIndicators: false) {
                SettingsSectionTitle(title: "General", accent: worn != nil ? Color.brandCyan : nil)

                SettingsSectionCard {
                    SettingsSectionRow(title: "Notifications") {
                        router.pushNotificationsSettings()
                    }
                    SettingsDivider()
                    SettingsSectionRow(
                        title: "Language",
                        subtitle: currentLanguage == "tr" ? "Türkçe" : "English"
                    ) {
                        router.pushChooseLanguage()
                    }
                }

                // Audio + Haptic — billionaire-app courtesy.
                // Bound to SFXManager preferences via @AppStorage.
                SettingsSectionTitle(title: "Feedback")
                    .padding(.top, normalizeHeight(16))

                SettingsSectionCard {
                    HStack {
                        Image(systemName: sfxEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .font(.system(size: normalize(15), weight: .semibold))
                            .foregroundStyle(sfxEnabled ? .brand : .colorTextDark.opacity(0.4))
                            .frame(width: normalize(20))
                        Toggle(isOn: $sfxEnabled) {
                            Text("Sound Effects")
                                .font(.inter(normalize(15), weight: .semibold))
                                .foregroundStyle(.colorTextDark)
                        }
                        .tint(.brand)
                        // Canlı teyit — SFX açılınca kendini duyurur (feeling).
                        .onChange(of: sfxEnabled) { _, on in
                            if on { SFXManager.shared.playEnhanced(.success, haptic: .light) }
                        }
                    }
                    SettingsDivider()
                    HStack {
                        Image(systemName: hapticEnabled ? "iphone.radiowaves.left.and.right" : "iphone.slash")
                            .font(.system(size: normalize(15), weight: .semibold))
                            .foregroundStyle(hapticEnabled ? .brand : .colorTextDark.opacity(0.4))
                            .frame(width: normalize(20))
                        Toggle(isOn: $hapticEnabled) {
                            Text("Haptic Feedback")
                                .font(.inter(normalize(15), weight: .semibold))
                                .foregroundStyle(.colorTextDark)
                        }
                        .tint(.brand)
                        // Parmakta canlı teyit — haptik açılınca hissedilir.
                        .onChange(of: hapticEnabled) { _, on in
                            if on { SFXManager.shared.haptic(.successPop) }
                        }
                    }
                    SettingsDivider()
                    HStack {
                        Image(systemName: ambienceEnabled ? "speaker.wave.3.fill" : "speaker.wave.3")
                            .font(.system(size: normalize(15), weight: .semibold))
                            .foregroundStyle(ambienceEnabled ? .brand : .colorTextDark.opacity(0.4))
                            .frame(width: normalize(20))
                        Toggle(isOn: $ambienceEnabled) {
                            Text("Ambience")
                                .font(.inter(normalize(15), weight: .semibold))
                                .foregroundStyle(.colorTextDark)
                        }
                        .tint(.brand)
                        .onChange(of: ambienceEnabled) { _, on in
                            AmbienceManager.shared.setEnabled(on, currentTrack: .menu)
                        }
                    }
                }

                // Görsel efektler — kalite preset'i (5) + her efekt tek tek aç/kapa.
                SettingsSectionTitle(title: "Visual Effects")
                    .padding(.top, normalizeHeight(16))

                SettingsSectionCard {
                    // Kalite preset'i — seçince tüm toggle'ları + intensity'yi yazar.
                    HStack {
                        Image(systemName: "sparkles")
                            .font(.system(size: normalize(15), weight: .semibold))
                            .foregroundStyle(.brand)
                            .frame(width: normalize(20))
                        Text("Quality")
                            .font(.inter(normalize(15), weight: .semibold))
                            .foregroundStyle(.colorTextDark)
                        Spacer()
                        Picker("Quality", selection: $fxQuality) {
                            ForEach(EffectQuality.allCases) { q in
                                Text(q.title).tag(q.rawValue)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(.brand)
                        .onChange(of: fxQuality) { _, new in
                            if let q = EffectQuality(rawValue: new) {
                                EffectsSettings.apply(q)
                                SFXManager.shared.haptic(.selectionChange)
                            }
                        }
                    }
                    if let q = EffectQuality(rawValue: fxQuality) {
                        Text(q.subtitle)
                            .font(.inter(normalize(12), weight: .regular))
                            .foregroundStyle(.colorTextDark.opacity(0.5))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    SettingsDivider()
                    effectToggleRow(icon: "plus.circle.fill", title: "Realize Pops", isOn: $fxPops)
                    SettingsDivider()
                    effectToggleRow(icon: "rays", title: "Full-screen Flash", isOn: $fxFlashes)
                    SettingsDivider()
                    effectToggleRow(icon: "waveform.path.ecg", title: "Screen Shake", isOn: $fxShake)
                    SettingsDivider()
                    effectToggleRow(icon: "sun.max.fill", title: "Glow", isOn: $fxGlow)
                    SettingsDivider()
                    effectToggleRow(icon: "scribble.variable", title: "Slash FX", isOn: $fxSlash)
                    SettingsDivider()
                    effectToggleRow(icon: "circle.hexagongrid.fill", title: "Ambient World", isOn: $fxAmbient)
                }

                SettingsSectionTitle(title: "Account & Security")
                    .padding(.top, normalizeHeight(16))

                SettingsSectionCard {
                    SettingsSectionRow(title: "Change Password") {
                        router.pushUpdatePassword()
                    }
                }

                SettingsSectionTitle(title: "Legal & Policies")
                    .padding(.top, normalizeHeight(16))

                SettingsSectionCard {
                    // Plan §15.5 + §35.3 — first-launch disclaimer should
                    // also be reachable from Settings (Apple Guideline 3.2.2
                    // transparency). Re-presents the modal regardless of
                    // hasSeen flag.
                    SettingsSectionRow(title: "Disclaimer") {
                        disclaimerVM.presentDisclaimerAgain()
                    }
                    SettingsDivider()
                    SettingsSectionRow(title: "Privacy Policy") {
                        router.pushPrivacyPolicy()
                    }
                    SettingsDivider()
                    SettingsSectionRow(title: "Terms of Use") {
                        router.pushTermsOfUse()
                    }
                }

                SettingsSectionTitle(title: "About")
                    .padding(.top, normalizeHeight(16))

                SettingsSectionCard {

                    Button {
                        UIPasteboard.general.string = "support@cryptohighway.app"
                        SFXManager.shared.playEnhanced(.select, haptic: .light)
                        emailCopied = true
                        Task {
                            try? await Task.sleep(for: .seconds(2))
                            emailCopied = false
                        }
                    } label: {
                        HStack {
                            Text("Contact Us")
                                .font(.inter(normalize(15), weight: .semibold))
                                .foregroundStyle(.colorTextDark)

                            Spacer()

                            if emailCopied {
                                Text("Copied!")
                                    .font(.inter(normalize(13), weight: .regular))
                                    .foregroundStyle(.colorTextDark.opacity(0.6))
                            } else {
                                Text(verbatim: "support@cryptohighway.app")
                                    .font(.inter(normalize(13), weight: .regular))
                                    .foregroundStyle(.colorTextDark.opacity(0.6))
                            }
                        }
                    }
                    // Plan §54 — Settings inline Contact Us button tactile.
                    .buttonStyle(LFAPressStyle())

                    SettingsDivider()
                    SettingsSectionRow(title: "Check for Updates") {
                        // Open the app's App Store page so users can update.
                        // Pre-launch the bundle resolves to nothing; post-launch
                        // it deep-links into the live listing automatically.
                        let bundleId = Bundle.main.bundleIdentifier ?? "com.pcs.cryptohighway"
                        if let url = URL(string: "itms-apps://itunes.apple.com/app/\(bundleId)") {
                            UIApplication.shared.open(url)
                        }
                    }
                }
            }
            .padding(.top, normalizeHeight(20))
        }
        .padding(.horizontal, normalizeWidth(20))
    }

    /// Görsel efekt aç/kapa satırı — ikon rengi durumla değişir (audio toggle deseni).
    private func effectToggleRow(icon: String, title: String, isOn: Binding<Bool>) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: normalize(15), weight: .semibold))
                .foregroundStyle(isOn.wrappedValue ? .brand : .colorTextDark.opacity(0.4))
                .frame(width: normalize(20))
            Toggle(isOn: isOn) {
                Text(title)
                    .font(.inter(normalize(15), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
            }
            .tint(.brand)
            .onChange(of: isOn.wrappedValue) { _, on in
                if on { SFXManager.shared.haptic(.light) }
            }
        }
    }

    struct SettingsSectionCard<Content: View>: View {
        @ViewBuilder var content: () -> Content

        var body: some View {
            VStack(spacing: normalizeHeight(16)) {
                content()
            }
            .padding(.vertical, normalizeHeight(20))
            .padding(.horizontal, normalizeWidth(20))
            .background(
                RoundedRectangle(cornerRadius: normalize(24))
                    .foregroundStyle(.colorBlack.opacity(0.2))
            )
        }
    }

    struct SettingsSectionRow: View {
        var title: String
        var subtitle: String? = nil
        var action: () -> Void = {}

        var body: some View {
            Button(action: {
                hapticFeedback()
                action()
            }) {
                HStack {
                    Text(LocalizedStringKey(title))
                        .font(.inter(normalize(15), weight: .semibold))
                        .foregroundStyle(.colorTextDark)

                    Spacer()

                    if let subtitle {
                        Text(subtitle)
                            .font(.inter(normalize(13), weight: .regular))
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                    }

                    Image("CaretRight")
                        .resizable()
                        .frame(
                            width: normalizeWidth(12),
                            height: normalizeWidth(12)
                        )
                        .foregroundStyle(.colorTextDark.opacity(0.6))

                }
            }
            // Plan §54 — Settings row tactile feedback (component-level).
            // Tüm Account / Notifications / Legal rows tek edit ile upgrade.
            .buttonStyle(LFAPressStyle())
        }
    }

    struct SettingsDivider: View {
        var body: some View {
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(.colorTextDark.opacity(0.05))
        }
    }
}
