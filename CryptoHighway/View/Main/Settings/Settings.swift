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
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorBackgroundDark
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    HStack {
                        Button {
                            //MARK: Pop Navigate
                            router.pop()
                        } label: {
                            Image("ArrowLeft")
                                .resizable()
                                .renderingMode(.template)
                                .frame(
                                    width: normalizeWidth(24),
                                    height: normalizeWidth(24)
                                )
                                .foregroundStyle(.colorTextDark)
                        }

                        Text("Settings")
                            .font(.dmSans(normalize(22), weight: .bold))
                            .foregroundStyle(.colorTextDark)

                        Spacer()
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.bottom, normalizeHeight(12))
                    .overlay(alignment: .bottom) {
                        Rectangle()
                            .frame(height: normalizeHeight(1))
                            .foregroundStyle(.colorSurfaceDark)
                    }
                    .padding(.top, normalizeHeight(12))

                    ScoreHeading()

                    ScrollView(showsIndicators: false) {
                        SettingsSectionTitle(title: "General")

                        SettingsSectionItem(title: "Notifications") {
                            showNotificationsSheet = true
                        }

                        SettingsSectionItem(
                            title: "Language",
                            subtitle: currentLanguage == "tr"
                                ? "Türkçe" : "English"
                        ) {
                            showChangeLanguageSheet = true
                        }

                        //                    SettingsSectionItem(
                        //                        title: "Currency Display",
                        //                        subtitle: "USD"
                        //                    )

                        //                    SettingsSectionItem(
                        //                        title: "Payment Currency",
                        //                        subtitle: "TRY"
                        //                    )

                        //                    SettingsSectionItem(
                        //                        title: "Timezone & Chart Settings",
                        //                        subtitle: "GMT+3"
                        //                    )

                        //                    SettingsSectionTitle(title: "Appearance & Sound")
                        //                        .padding(.top, normalizeHeight(16))
                        //
                        //                    SettingsSectionItem(title: "Theme", subtitle: "Dark")
                        //
                        //                    SettingsSectionItem(
                        //                        title: "Price Color Preference",
                        //                        imageName: "ArrowsDownUpColored"
                        //                    )
                        //
                        //                    SettingsSectionItem(title: "Sound", subtitle: "TRY")

                        SettingsSectionTitle(title: "Account & Security")
                            .padding(.top, normalizeHeight(16))

                        SettingsSectionItem(title: "Change Password") {
                            showUpdatePasswordSheet = true
                        }

                        SettingsSectionTitle(title: "Legal & Policies")
                            .padding(.top, normalizeHeight(16))

                        SettingsSectionItem(title: "Privacy Policy")
                        SettingsSectionItem(title: "Terms of Use")

                        SettingsSectionTitle(title: "About")
                            .padding(.top, normalizeHeight(16))

                        SettingsSectionItem(title: "App Version") {
                            appInfoVM.getAppInfo {
                                showAppVersion = true
                            }
                        }
                        SettingsSectionItem(title: "Check for Updates")
                            .padding(.bottom, normalizeHeight(12))

                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(22))

                    Spacer()
                }
            }
            .sheet(isPresented: $showChangeLanguageSheet) {
                DeleteItemSheet(
                    title: "Change Language",
                    description:
                        "You can change the language to English or Turkish.",
                    buttonColors: [.colorSurfaceDark4, .colorSurfaceDark4],
                    cancelButtonName: "Turkish",
                    cancelAction: {
                        //MARK: Turkish Selection
                        showChangeLanguageSheet = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            LanguageManager.shared.setLanguage("tr")
                        }
                    },
                    actionButtonName: "English"
                ) {
                    //MARK: English Selection
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        LanguageManager.shared.setLanguage("en")
                    }
                }
            }
            .sheet(isPresented: $showNotificationsSheet) {
                NotificationsSettingsSheet {
                    showNotificationsSheet = false
                }
            }
            .sheet(isPresented: $showUpdatePasswordSheet) {
                UpdatePasswordSheet()
            }
            .sheet(isPresented: $showAppVersion) {
                AppVersionSheet()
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
}
