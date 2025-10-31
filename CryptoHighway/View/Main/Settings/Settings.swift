//
//  Settings.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct Settings: View {
    @EnvironmentObject private var router: MainFlowRouter
    @StateObject private var userVM = UserViewModel()
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack(spacing: 0){
                    HStack {
                        Button {
                            //MARK: Pop Navigate
                            router.pop()
                        } label: {
                            Image("ArrowLeft")
                                .resizable()
                                .renderingMode(.template)
                                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                                .foregroundStyle(.colorTextDark)
                        }
                        
                        Text("Settings")
                            .font(.dmSans(normalize(22), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                        
                        Spacer()
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.bottom, normalizeHeight(12))
                    .overlay(alignment: .bottom){
                        Rectangle()
                            .frame(height: normalizeHeight(1))
                            .foregroundStyle(.colorSurfaceDark)
                    }
                    .padding(.top, normalizeHeight(12))
                    
                    ScoreHeading()
                        .environmentObject(userVM)
                    
                    ScrollView(showsIndicators: false) {
                        SettingsSectionTitle(title: "General")
                        
                        SettingsSectionItem(title: "Language", subtitle: "English")
                        
                        SettingsSectionItem(title: "Currency Display", subtitle: "USD")
                        
                        SettingsSectionItem(title: "Payment Currency", subtitle: "TRY")
                        
                        SettingsSectionItem(title: "Timezone & Chart Settings", subtitle: "GMT+3")
                        
                        SettingsSectionTitle(title: "Appearance & Sound")
                            .padding(.top, normalizeHeight(16))
                        
                        SettingsSectionItem(title: "Theme", subtitle: "Dark")
                        
                        SettingsSectionItem(title: "Price Color Preference", imageName: "ArrowsDownUpColored")
                        
                        SettingsSectionItem(title: "Sound", subtitle: "TRY")
                        
                        SettingsSectionTitle(title: "Account & Security")
                            .padding(.top, normalizeHeight(16))
                        
                        SettingsSectionItem(title: "Username", subtitle: "The_Reader")
                        
                        SettingsSectionItem(title: "Linked Accounts")
                        
                        SettingsSectionItem(title: "Security")
                        
                        SettingsSectionTitle(title: "App Management")
                            .padding(.top, normalizeHeight(16))
                        
                        SettingsSectionItem(title: "Notifications")
                        
                        SettingsSectionItem(title: "Clear Cache")
                        
                        SettingsSectionItem(title: "Permissions")
                        
                        SettingsSectionTitle(title: "Help & Support")
                            .padding(.top, normalizeHeight(16))
                        
                        SettingsSectionItem(title: "Help Center")
                        SettingsSectionItem(title: "Support / Live Chat")
                        SettingsSectionItem(title: "Network Test")
                        
                        SettingsSectionTitle(title: "Legal & Policies")
                            .padding(.top, normalizeHeight(16))
                        
                        SettingsSectionItem(title: "Privacy Policy")
                        SettingsSectionItem(title: "Terms of Use")
                        SettingsSectionItem(title: "Risk Disclaimer")
                        SettingsSectionItem(title: "Code of Conduct")
                        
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
        }
    }
}

#Preview {
    Settings()
}
