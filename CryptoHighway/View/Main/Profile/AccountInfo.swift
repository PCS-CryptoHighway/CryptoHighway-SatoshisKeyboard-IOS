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
    @State private var showDeleteAccountSheet = false
    var body: some View {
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
            DispatchQueue.main.async {
                authVM.getAuthUser()
            }
        }
        .sheet(isPresented: $showAccountSwitch) {
            SwitchAccountSheet(deleteAccount: {
                showAccountSwitch = false
                showDeleteAccountSheet = true
            })
        }
        .sheet(isPresented: $showDeleteAccountSheet) {
            DeleteItemSheet(title: "Delete Account", description: "Are you sure you want to delete your account? This action cannot be undone.", actionButtonName: "Apply") {
                userVM.deleteAuthUser {
                    SessionManager.shared.signOut()
                }
            }
        }
    }
}

#Preview {
    AccountInfo()
        .environmentObject(UserViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(SignalViewModel())
}
