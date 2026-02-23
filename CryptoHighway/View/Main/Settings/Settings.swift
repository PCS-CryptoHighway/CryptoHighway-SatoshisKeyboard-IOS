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
    @AppStorage("app_language") var currentLanguage: String = "en"

    @State private var showChangeLanguageSheet: Bool = false
    @State private var showNotificationsSheet: Bool = false
    @State private var showUpdatePasswordSheet: Bool = false
    @State private var showAppVersion: Bool = false
    @State private var showPrivacyPolicySheet: Bool = false
    @State private var showTermsSheet: Bool = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorTabBar
                    .ignoresSafeArea()

                settingsContent(geo: geo)
            }
            .safeAreaInset(
                edge: .bottom,
                content: {
                    HStack {
                        Text("Version \(appInfoVM.localAppVersion)")
                        Text("All Right Reserved")
                    }
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
                    .padding(.bottom, normalizeHeight(16))
                }
            )
            .listenToLiveEquity(using: userVM)
            .fullScreenCover(isPresented: $showChangeLanguageSheet) {
                ChooseLanguageView()
            }
            .sheet(isPresented: $showNotificationsSheet) {
                NotificationsSettingsSheet {
                    showNotificationsSheet = false
                }
            }
            .fullScreenCover(isPresented: $showUpdatePasswordSheet) {
                UpdatePasswordSheet()
            }
            .sheet(isPresented: $showAppVersion) {
                AppVersionSheet()
            }
            .sheet(isPresented: $showPrivacyPolicySheet) {
                PrivacyPolicySheet()
            }
            .sheet(isPresented: $showTermsSheet) {
                TermsOfUseSheet()
            }
        }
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
    private func settingsContent(geo: GeometryProxy) -> some View {
        VStack(spacing: 0) {

            Arrow_Header(title: "Ayarlar") {
                router.pop()
            }

            ScrollView(showsIndicators: false) {
                SettingsSectionTitle(title: "General")

                SettingsSectionCard {
                    SettingsSectionRow(title: "Notifications") {
                        showNotificationsSheet = true
                    }
                    SettingsDivider()
                    SettingsSectionRow(
                        title: "Language",
                        subtitle: currentLanguage == "tr" ? "Türkçe" : "English"
                    ) {
                        showChangeLanguageSheet = true
                    }
                }

                SettingsSectionTitle(title: "Account & Security")
                    .padding(.top, normalizeHeight(16))

                SettingsSectionCard {
                    SettingsSectionRow(title: "Change Password") {
                        showUpdatePasswordSheet = true
                    }
                }

                SettingsSectionTitle(title: "Legal & Policies")
                    .padding(.top, normalizeHeight(16))

                SettingsSectionCard {
                    SettingsSectionRow(title: "Privacy Policy") {
                        showPrivacyPolicySheet = true
                    }
                    SettingsDivider()
                    SettingsSectionRow(title: "Terms of Use") {
                        showTermsSheet = true
                    }
                }

                SettingsSectionTitle(title: "About")
                    .padding(.top, normalizeHeight(16))

                SettingsSectionCard {

                    Button {
                        //
                    } label: {
                        HStack {
                            Text("Contact Us")
                                .font(.inter(normalize(15), weight: .semibold))
                                .foregroundStyle(.colorTextDark)

                            Spacer()

                            Text(verbatim: "info@cryptohigway.com")
                                .font(.inter(normalize(13), weight: .regular))
                                .foregroundStyle(.colorTextDark.opacity(0.6))
                        }
                    }

                    SettingsDivider()
                    SettingsSectionRow(title: "Check for Updates") {
                        //App Store
                    }
                }
            }
            .padding(.top, normalizeHeight(22))

            Spacer()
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
                    .foregroundStyle(Color(hex: "000000").opacity(0.2))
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
