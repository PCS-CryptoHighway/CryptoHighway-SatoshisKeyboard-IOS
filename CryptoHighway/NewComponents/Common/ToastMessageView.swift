//
//  ToastMessageView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 15.01.2026.
//

import SwiftUI

struct ToastMessageView: View {
    let title: String
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(title)
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(.colorTextDark)
            
            Text(message)
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.colorBackgroundDark)
        .cornerRadius(normalize(60))
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(20))
    }
}

#Preview {
    ZStack{
        Color.colorTabBar
            .ignoresSafeArea()
        
        VStack(spacing: 0) {
            ToastMessageView(title: "Notification", message: "This is a notification")
            Spacer()
        }
    }
  
}
