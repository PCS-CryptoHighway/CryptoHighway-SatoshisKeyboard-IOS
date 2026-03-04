//
//  UpdatePasswordSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 24.12.2025.
//

import SwiftUI

struct UpdatePasswordView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    
    @State private var currentPassword: String = ""
    @State private var newPassword: String = ""
    @State private var confirmPassword: String = ""

    @State private var isLoading: Bool = false
    @State private var apiErrorMessage: String?
    @State private var showSuccessAlert: Bool = false
    @State private var showErrorAlert: Bool = false
    @State private var passwordMismatchError: Bool = false

    var body: some View {
        ZStack (alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            
            VStack(spacing: 0) {
                Arrow_Header(title: "Change Your Password") {
                    router.pop()
                }
                .padding(.top, normalizeHeight(12))
                .padding(.horizontal, normalizeWidth(16))
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        HStack {
                            Text("Mevcut Şifreniz")
                                .font(.inter(normalize(13), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.6))
                            Spacer()
                        }
                        .padding(.top, normalizeHeight(28))
                        CustomPasswordInput(
                            password: $currentPassword,
                            placeholder: "Current Password",
                            leftIconName: "password"
                        )
                        .padding(.top, normalizeHeight(12))
                        
                        HStack {
                            Text("Yeni Şifreniz")
                                .font(.inter(normalize(13), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.6))
                            Spacer()
                        }
                        .padding(.top, normalizeHeight(16))
                        CustomPasswordInput(
                            password: $newPassword,
                            placeholder: "New Password",
                            leftIconName: "password",
                            error: passwordMismatchError
                        )
                        .padding(.top, normalizeHeight(12))
                        
                        HStack {
                            Text("Yeni Şifreniz (Tekrar)")
                                .font(.inter(normalize(13), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.6))
                            Spacer()
                        }
                        .padding(.top, normalizeHeight(16))
                        CustomPasswordInput(
                            password: $confirmPassword,
                            placeholder: "Confirm New Password",
                            leftIconName: "password",
                            error: passwordMismatchError
                        )
                        .padding(.top, normalizeHeight(12))
                        
                        HStack {
                            Text("Passwords do not match")
                                .font(.dmSans(normalize(12), weight: .regular))
                                .foregroundStyle(.colorError)
                            Spacer()
                        }
                        .padding(.top, normalizeHeight(8))
                        .opacity(passwordMismatchError ? 1 : 0)
                        
                        ///öneriler
                        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                            Text("Suggestions")
                            
                            Text(
                                "1. Mix numbers, texts and symbols in your password."
                            )
                            
                            Text(
                                "2. We recommend that you do not use data such as date of birth, name-surname."
                            )
                        }
                        .font(.inter(normalize(13), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, normalizeHeight(16))
                        .padding(.horizontal, normalizeWidth(16))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(16))
                                .stroke(.colorTextDark.opacity(0.02), lineWidth: 2)
                                .foregroundStyle(.clear)
                        )
                        .padding(.top, normalizeHeight(16))
                    }
                    .padding(.horizontal, normalizeWidth(16))
                }
                .scrollDismissesKeyboard(.interactively)
                .frame(maxWidth: .infinity)
            }
            .safeAreaInset(edge: .bottom, content: {
                if isLoading {
                    ProgressView()
                        .padding(.vertical, normalizeHeight(16))
                } else {
                    CustomButton(
                        title: "Change Your Password",
                        bgColor: isButtonDisabled
                        ? Color(hex: "20FFEA").opacity(0.1)
                        : Color(hex: "#00FFE6"),
                        textColor: isButtonDisabled
                        ? .colorTextDark.opacity(0.4)
                        : Color(hex: "#002420")
                    ) {
                        performUpdate()
                    }
                    .disabled(isButtonDisabled)
                    .padding(.horizontal, normalizeWidth(16))
                }
            })
            .alert("Success", isPresented: $showSuccessAlert) {
                Button("OK") {
                    router.pop()
                }
            } message: {
                Text("Your password has been successfully updated.")
            }
            .alert("Şifre Değiştirilemedi", isPresented: $showErrorAlert) {
                Button("Tamam", role: .cancel) {
                    router.pop()
                }
            } message: {
                Text(apiErrorMessage ?? "Bir hata oluştu. Lütfen tekrar deneyin.")
            }
            .onTapGesture {
                hideKeyboard()
            }
            .onChange(of: newPassword) { _, _ in validate() }
            .onChange(of: confirmPassword) { _, _ in validate() }
        }
        .preference(key: TabBarHiddenKey.self, value: true)
    }

    private var isButtonDisabled: Bool {
        return passwordMismatchError || currentPassword.isEmpty
            || newPassword.isEmpty || confirmPassword.isEmpty
            || newPassword.count < 6  // Firebase min 6 karakter ister
    }

    private func validate() {
        if !confirmPassword.isEmpty {
            passwordMismatchError = (confirmPassword != newPassword)
        } else {
            passwordMismatchError = false
        }

        if apiErrorMessage != nil {
            apiErrorMessage = nil
        }
    }

    private func performUpdate() {
        // Son bir güvenlik kontrolü
        guard newPassword == confirmPassword else { return }

        isLoading = true
        apiErrorMessage = nil

        authVM.updatePassword(current: currentPassword, new: newPassword) {
            result in
            isLoading = false
            switch result {
            case .success:
                showSuccessAlert = true
            case .failure(let error):
                apiErrorMessage = error.localizedDescription
                showErrorAlert = true
            }
        }
    }
}

#Preview {
    UpdatePasswordView()
}
