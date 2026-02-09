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
    @EnvironmentObject var avatarVM: AvatarViewModel

    @State private var showAccountSwitch = false
    @State private var showDeleteAccountSheet = false
    @State private var showUpdateAvatar = false
    @State private var selectedAvatarUrl: String = ""
    @State private var reauthPassword: String = ""

    var body: some View {
        ZStack {
            Color.colorTabBar
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ArrowHeader(title: "Account Info") {
                    showAccountSwitch = true
                }

                ScoreHeading()

                VStack {
                    HStack {
                        EditAvatar {
                            showUpdateAvatar = true
                        }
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

                Spacer()
            }
        }
        .listenToLiveEquity(using: userVM)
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
            DeleteItemSheet(
                title: "Delete Account",
                description:
                    "Are you sure you want to delete your account? This action cannot be undone.",
                actionButtonName: "Apply"
            ) {
                userVM.deleteAuthUser {
                    SessionManager.shared.signOut()
                }
            }
        }
        .sheet(isPresented: $showUpdateAvatar) {
            AvatarUpdateView(
                selectedAvatarUrl: $selectedAvatarUrl,
                action: {
                    authVM.updateAuthUser(avatarUrl: selectedAvatarUrl) {
                        showUpdateAvatar = false
                        authVM.getAuthUser(forceRefresh: true)
                    }
                }
            )
            .environmentObject(avatarVM)
        }
        .alert("Güvenlik Doğrulaması", isPresented: $userVM.showReauthAlert) {
            SecureField("Şifrenizi giriniz", text: $reauthPassword)

            Button("İptal", role: .cancel) {
                userVM.isDeleteAuthUserLoading = false
                reauthPassword = ""
            }

            Button("Onayla ve Sil", role: .destructive) {
                userVM.confirmReauthAndDelete(password: reauthPassword) {
                    SessionManager.shared.signOut()
                }
                reauthPassword = ""
            }
        } message: {
            Text(
                "Hesabınızı kalıcı olarak silmek için lütfen şifrenizi tekrar girerek kimliğinizi doğrulayınız."
            )
        }
        .alert(
            "Hata",
            isPresented: Binding<Bool>(
                get: { userVM.reauthError != nil },
                set: { _ in userVM.reauthError = nil }
            )
        ) {
            Button("Tamam", role: .cancel) {}
        } message: {
            Text(userVM.reauthError ?? "")
        }
    }
}

#Preview {
    AccountInfo()
        .environmentObject(UserViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(SignalViewModel())
}
