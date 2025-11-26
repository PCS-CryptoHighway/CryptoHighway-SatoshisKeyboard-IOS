//
//  AccountInfo.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 1.10.2025.
//

import SwiftUI

struct AccountInfo: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showAccountSwitch = false
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorBackgroundDark
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    ArrowHeader(title: "Account Info") {
                        showAccountSwitch = true
                    }

                    ScoreHeading()

                    VStack {
                        HStack {
                            EditAvatar()
                            Text(authVM.user?.username ?? "Unknown")
                                .font(.dmSans(normalize(16), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                            Spacer()
                        }
                        .frame(maxWidth: .infinity)

                        EditItem(
                            title: "Registration Info",
                            info: authVM.user?.email ?? ""
                        )
                        .padding(.top, normalizeHeight(8))
                    }
                    .padding(.horizontal, normalizeWidth(10))
                    .padding(.vertical, normalizeHeight(10))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(.colorSurfaceDark2)
                    )
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))

                    AccountInfoItem(
                        imageName: "UserCircle",
                        title: "Verifications",
                        subtitle: "Verified",
                        buttonImageName: "CaretRight"
                    )
                    .padding(.top, normalizeHeight(27))

                    AccountInfoItem(
                        imageName: "FingerprintSimple",
                        title: "Security",
                        buttonImageName: "CaretRight"
                    )
                    .padding(.top, normalizeHeight(8))

                    Spacer()
                }
            }
            .onAppear {
                authVM.getAuthUser()
            }
            .sheet(isPresented: $showAccountSwitch) {
                SwitchAccountSheet()
                    .presentationDetents([.height(normalizeHeight(140))])
                    .presentationDragIndicator(.visible)
            }
        }
    }
}

#Preview {
    AccountInfo()
        .environmentObject(UserViewModel())
        .environmentObject(AuthViewModel())
}
