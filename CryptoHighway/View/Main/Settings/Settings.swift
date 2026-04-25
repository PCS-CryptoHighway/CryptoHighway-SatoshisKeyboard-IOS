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

    var body: some View {
        ZStack {
            Color.colorTabBar
                .ignoresSafeArea()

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
            
            UpgradeBadge()
            .padding(.top, normalizeHeight(20))
            
            UserCard(imageName: authVM.user?.avatarUrl ?? "human_1", name: authVM.user?.name ?? "Unknown", username: authVM.user?.username ?? "Unknown")
            .padding(.top, normalizeHeight(16))

            ScrollView(showsIndicators: false) {
                SettingsSectionTitle(title: "General")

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
                        UIPasteboard.general.string = "info@cryptohigway.com"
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
                                Text(verbatim: "info@cryptohigway.com")
                                    .font(.inter(normalize(13), weight: .regular))
                                    .foregroundStyle(.colorTextDark.opacity(0.6))
                            }
                        }
                    }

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
