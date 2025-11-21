//
//  MaintenanceView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 14.11.2025.
//

import SwiftUI

struct MaintenanceView: View {
    @EnvironmentObject private var router: MainFlowRouter
    
    var title: String = "System Maintenance"
    var description: String = "We are currently performing scheduled maintenance to improve our platform. We are apologize for the inconvenience and will be back shortly."
    var body: some View {
        GeometryReader{ geo in
            ZStack{
                Color.colorBackgroundDark
                    .ignoresSafeArea()
                
                VStack(spacing: 0){
                    Image("equipment")
                        
                    Text(LocalizedStringKey(title))
                        .font(.dmSans(normalize(26), weight: .bold))
                        .foregroundStyle(.colorTextDark)
                        .padding(.top, normalizeHeight(58))
                    
                    Text(LocalizedStringKey(description))
                        .font(.dmSans(normalize(16), weight: .regular))
                        .frame(maxWidth: normalizeWidth(290))
                        .foregroundStyle(.colorTextDark)
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(38))
                }
            }
        }
    }
}

#Preview {
    MaintenanceView()
}
