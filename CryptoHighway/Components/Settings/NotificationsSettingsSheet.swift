//
//  NotificationsSettingsSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 24.12.2025.
//

import SwiftUI

struct NotificationsSettingsSheet: View {
    @State private var pushNotifications: Bool = false
    var action: () -> Void = { }
    
    var body: some View {
        ZStack{
            Color.colorSurfaceDark2.ignoresSafeArea()
            VStack(spacing: 0){
                HStack{
                    Text("Notification Settings")
                        .font(.dmSans(normalize(24), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                    Spacer()
                }
                .padding(.top, normalizeHeight(32))
                
                HStack(alignment: .center){
                    VStack(alignment: .leading) {
                        Text("Push Notifications")
                            .font(.dmSans(normalize(16), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                        
                        Text("Enable or disable push notifications")
                            .font(.dmSans(normalize(12), weight: .regular))
                            .foregroundStyle(.colorTextMutedDark)
                    }
                    
                    Toggle("", isOn: $pushNotifications)
                }
                .padding(.top, normalizeHeight(16))
                
                HStack{
                    Text("Notification Topics")
                        .font(.dmSans(normalize(20), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                    Spacer()
                }
                .padding(.top, normalizeHeight(32))
                
                HStack{
                    Text("Select which types of notifications you want to receive")
                        .font(.dmSans(normalize(16), weight: .regular))
                        .foregroundStyle(.colorTextMutedDark)
                    Spacer()
                }
                .padding(.top, normalizeHeight(16))
                
                HStack(alignment: .center){
                    VStack(alignment: .leading) {
                        Text("System")
                            .font(.dmSans(normalize(16), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                    }
                    
                    Toggle("", isOn: $pushNotifications)
                }
                .padding(.top, normalizeHeight(16))
                
               Rectangle()
                    .frame(height: 0.5)
                    .foregroundStyle(.colorTextMutedDark)
                    .padding(.top, normalizeHeight(16))
                
                HStack(alignment: .center){
                    VStack(alignment: .leading) {
                        Text("MarketPlace")
                            .font(.dmSans(normalize(16), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                    }
                    
                    Toggle("", isOn: $pushNotifications)
                }
                .padding(.top, normalizeHeight(16))
                
                Rectangle()
                     .frame(height: 0.5)
                     .foregroundStyle(.colorTextMutedDark)
                     .padding(.top, normalizeHeight(16))
                
                HStack(alignment: .center){
                    VStack(alignment: .leading) {
                        Text("Trade")
                            .font(.dmSans(normalize(16), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                    }
                    
                    Toggle("", isOn: $pushNotifications)
                }
                .padding(.top, normalizeHeight(16))
                
               Rectangle()
                    .frame(height: 0.5)
                    .foregroundStyle(.colorTextMutedDark)
                    .padding(.top, normalizeHeight(16))
                                        
                HStack(alignment: .center){
                    VStack(alignment: .leading) {
                        Text("Marketing")
                            .font(.dmSans(normalize(16), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                    }
                    
                    Toggle("", isOn: $pushNotifications)
                }
                .padding(.top, normalizeHeight(16))
                
                Rectangle()
                     .frame(height: 0.5)
                     .foregroundStyle(.colorTextMutedDark)
                     .padding(.top, normalizeHeight(16))
                
                HStack(alignment: .center){
                    VStack(alignment: .leading) {
                        Text("Social")
                            .font(.dmSans(normalize(16), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                    }
                    
                    Toggle("", isOn: $pushNotifications)
                }
                .padding(.top, normalizeHeight(16))
                
                Rectangle()
                     .frame(height: 0.5)
                     .foregroundStyle(.colorTextMutedDark)
                     .padding(.top, normalizeHeight(16))
                
                Spacer()
                
                CustomButton(title: "Save", bgColor: .colorPrimary1, textColor: .colorBackgroundDark) {
                    action()
                }
                .padding(.top, normalizeHeight(16))
                .padding(.bottom, normalizeHeight(16))
                
            }
            .padding(.horizontal, normalizeWidth(16))
            
        }
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    NotificationsSettingsSheet()
}
