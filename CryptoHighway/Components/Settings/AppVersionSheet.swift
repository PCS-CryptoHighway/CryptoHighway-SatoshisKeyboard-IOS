//
//  AppVersionSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.12.2025.
//

import SwiftUI

struct AppVersionSheet: View {
    @EnvironmentObject var appInfoVM: AppInfoViewModel
    var body: some View {
        ZStack {
            Color.rdlGirdi.ignoresSafeArea()
            
            VStack(spacing: 0){
                HStack {
                    VStack(alignment: .leading) {
                        Text(AppLocale.t("settings.appVersion.title"))
                            .font(.inter(normalize(24), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)
                        
                        Text(AppLocale.t("settings.appVersion.info"))
                            .font(.inter(normalize(16), weight: .regular))
                            .foregroundStyle(.colorTextMutedDark)
                    }
                    
                    Spacer()
                }
                .padding(.top, normalizeHeight(32))
                
                HStack{
                    Text("Version")
                        .font(.inter(normalize(16), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                    
                    Spacer()
                    
                    Text(appInfoVM.localVersionDisplay)
                        .font(.inter(normalize(16), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                }
                .padding(.top, normalizeHeight(32))
                
                Rectangle()
                    .frame(height: 0.5)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.top, normalizeHeight(16))
                
                HStack{
                    Text(AppLocale.t("settings.appVersion.build"))
                        .font(.inter(normalize(16), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                    
                    Spacer()
                    
                    Text(appInfoVM.localBuildNumber)
                        .font(.inter(normalize(16), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                }
                .padding(.top, normalizeHeight(32))
                
                Rectangle()
                    .frame(height: 0.5)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.top, normalizeHeight(16))
                
                HStack{
                    Text("Platform")
                        .font(.inter(normalize(16), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                    
                    Spacer()
                    
                    Text(appInfoVM.localPlatformName)
                        .font(.inter(normalize(16), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                }
                .padding(.top, normalizeHeight(32))
                
                Rectangle()
                    .frame(height: 0.5)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .padding(.top, normalizeHeight(16))
                
                Spacer()
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .presentationDragIndicator(.visible)
        .presentationDetents([.medium])
    }
}

#Preview {
    AppVersionSheet()
        .environmentObject(AppInfoViewModel())
}
