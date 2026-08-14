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
            Color.colorSurfaceDark2.ignoresSafeArea()
            
            VStack(spacing: 0){
                HStack {
                    VStack(alignment: .leading) {
                        Text("App Version")
                            .font(.dmSans(normalize(24), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                        
                        Text("App Information")
                            .font(.dmSans(normalize(16), weight: .regular))
                            .foregroundStyle(.colorTextMutedDark)
                    }
                    
                    Spacer()
                }
                .padding(.top, normalizeHeight(32))
                
                HStack{
                    Text("Version")
                        .font(.dmSans(normalize(16), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                    
                    Spacer()
                    
                    Text(appInfoVM.localVersionDisplay)
                        .font(.dmSans(normalize(16), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                }
                .padding(.top, normalizeHeight(32))
                
                Rectangle()
                    .frame(height: 0.5)
                    .foregroundStyle(.colorTextMutedDark2)
                    .padding(.top, normalizeHeight(16))
                
                HStack{
                    Text("Build Number")
                        .font(.dmSans(normalize(16), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                    
                    Spacer()
                    
                    Text(appInfoVM.localBuildNumber)
                        .font(.dmSans(normalize(16), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                }
                .padding(.top, normalizeHeight(32))
                
                Rectangle()
                    .frame(height: 0.5)
                    .foregroundStyle(.colorTextMutedDark2)
                    .padding(.top, normalizeHeight(16))
                
                HStack{
                    Text("Platform")
                        .font(.dmSans(normalize(16), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                    
                    Spacer()
                    
                    Text(appInfoVM.localPlatformName)
                        .font(.dmSans(normalize(16), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark)
                }
                .padding(.top, normalizeHeight(32))
                
                Rectangle()
                    .frame(height: 0.5)
                    .foregroundStyle(.colorTextMutedDark2)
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
