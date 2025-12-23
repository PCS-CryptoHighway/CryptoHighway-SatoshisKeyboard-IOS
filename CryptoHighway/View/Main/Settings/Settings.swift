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
    @AppStorage("app_language") var currentLanguage: String = "en"
    @State private var changeLanguageSheet: Bool = false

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

                        SettingsSectionItem(title: "Notifications")

                        SettingsSectionItem(
                            title: "Language",
                            subtitle: currentLanguage == "tr"
                                ? "Türkçe" : "English"
                        ) {
                            changeLanguageSheet = true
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

                        SettingsSectionItem(
                            title: "Change email",
                            subtitle: authVM.email
                        )

                        SettingsSectionItem(title: "Reset Password")

                        SettingsSectionTitle(title: "Legal & Policies")
                            .padding(.top, normalizeHeight(16))

                        SettingsSectionItem(title: "Privacy Policy")
                        SettingsSectionItem(title: "Terms of Use")

                        SettingsSectionTitle(title: "About")
                            .padding(.top, normalizeHeight(16))

                        SettingsSectionItem(title: "App Version")
                        SettingsSectionItem(title: "Check for Updates")
                        SettingsSectionItem(title: "Follow Us")
                            .padding(.bottom, normalizeHeight(12))

                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(22))

                    Spacer()
                }
            }
            .sheet(isPresented: $changeLanguageSheet) {
                DeleteItemSheet(
                    title: "Change Language",
                    description:
                        "You can change the language to English or Turkish.",
                    buttonColors: [.colorSurfaceDark4, .colorSurfaceDark4],
                    cancelButtonName: "Turkish",
                    cancelAction: {
                        //MARK: Turkish Selection
                        changeLanguageSheet = false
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
        }
    }
}

#Preview {
    Settings()
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(AuthViewModel())
}
