//
//  CreateName.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 18.02.2026.
//

import SwiftUI

struct CreateName: View {
    @EnvironmentObject var router: AuthFlowRouter
    @StateObject private var authVM = AuthViewModel()
    @State private var name: String = ""
    @FocusState private var isFocused: Bool
    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar
                .ignoresSafeArea()

            VStack(spacing: 0) {

                Arrow_Header(title: "Yeni hesap oluşturun")

                TextField(
                    "",
                    text: $name,
                    prompt: Text("Adınızı yazın").foregroundStyle(
                        .colorTextDark.opacity(0.2)
                    )
                )
                .font(.inter(normalize(28), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .multilineTextAlignment(.center)
                .focused($isFocused)
                .padding(.top, normalizeHeight(150))
                
                Spacer()
                
            }
            .safeAreaInset(edge: .bottom) {
                CustomButton(title: "Register", bgColor: name.isEmpty ? Color(hex: "20FFEA").opacity(0.1) : Color(hex: "00FFE6"), textColor: name.isEmpty ? .colorTextDark.opacity(0.4) : Color(hex: "#002420")) {
                    router.createName = name
                    router.pushCreateUsername()
                }
                .padding(.bottom, normalizeHeight(16))
            }
            .padding(.horizontal, normalizeWidth(16))
        }
    }
}

#Preview {
    CreateName()
}
