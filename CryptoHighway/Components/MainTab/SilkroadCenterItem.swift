//
//  SilkroadCenterItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.09.2025.
//

import SwiftUI
struct SilkroadCenterItem: View {
    let icon: String
    let mode: MainTabView.SuiteMode
    @Binding var isMenuPresented: Bool
    
    var body: some View {
        ZStack {
            Circle()
                .fill(isMenuPresented ?  Color.colorTextDark : mode == .gaming ? Color.colorPrimary1 : Color.colorPrimary2)
           
            
            Image(isMenuPresented ? "X" : icon)
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .frame(width: isMenuPresented ? normalizeHeight(16) : normalizeWidth(32), height: isMenuPresented ? normalizeHeight(16) : normalizeHeight(32))
                .foregroundStyle(.colorBackgroundDark)
        }
        .frame(width: normalizeWidth(56), height: normalizeWidth(56))
        .contentShape(Circle())
//        .offset(y: -normalizeHeight(26))
        .padding(.bottom, normalizeHeight(40))
    }
}
