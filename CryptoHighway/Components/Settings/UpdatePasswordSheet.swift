//
//  UpdatePasswordSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 24.12.2025.
//

import SwiftUI

struct UpdatePasswordSheet: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss

    @State private var currentPassword: String = ""
    @State private var newPassword: String = ""
    @State private var confirmPassword: String = ""

    @State private var isLoading: Bool = false
    @State private var apiErrorMessage: String?
    @State private var showSuccessAlert: Bool = false
    @State private var passwordMismatchError: Bool = false

    var body: some View {
        ZStack {
            Color.colorSurfaceDark2.ignoresSafeArea()

            VStack(spacing: 0) {
                Text("Change Password")
                    .font(.dmSans(normalize(24), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(32))

                Text(
                    "Enter your current password and choose a new one to update your account security."
                )
                .font(.dmSans(normalize(16), weight: .regular))
                .foregroundStyle(.colorTextMutedDark)
                .multilineTextAlignment(.center)
                .padding(.top, normalizeHeight(16))

                if let apiError = apiErrorMessage {
                    Text(apiError)
                        .font(.dmSans(normalize(14), weight: .medium))
                        .foregroundStyle(.colorError)
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(16))
                }

                CustomPasswordInput(
                    password: $currentPassword,
                    placeholder: "Current Password"
                )
                .padding(.top, normalizeHeight(32))

                CustomPasswordInput(
                    password: $newPassword,
                    placeholder: "New Password",
                    leftIconName: "LockKey",
                    error: passwordMismatchError
                )
                .padding(.top, normalizeHeight(16))

                CustomPasswordInput(
                    password: $confirmPassword,
                    placeholder: "Confirm New Password",
                    leftIconName: "LockKey",
                    error: passwordMismatchError
                )
                .padding(.top, normalizeHeight(16))

                if passwordMismatchError {
                    HStack {
                        Text("Passwords do not match")
                            .font(.dmSans(normalize(12), weight: .regular))
                            .foregroundStyle(.colorError)
                        Spacer()
                    }
                    .padding(.top, normalizeHeight(8))
                }

                HStack(alignment: .top) {
                    Image(systemName: "info.circle")
                        .resizable()
                        .frame(
                            width: normalizeWidth(13),
                            height: normalizeWidth(13)
                        )
                        .foregroundStyle(.colorTextDark)
                    Text(
                        "Use at least 8 characters. A mix of letters and numbers works best"
                    )
                    .font(.dmSans(normalize(14), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                }
                .padding(.top, normalizeHeight(22))

                if isLoading {
                    ProgressView()
                        .tint(.colorPrimary1)
                        .padding(.top, normalizeHeight(16))
                } else {
                    CustomButton(
                        title: "Update Password",
                        bgColor: .colorPrimary1,
                        textColor: .colorBackgroundDark
                    ) {
                        performUpdate()
                    }
                    .padding(.top, normalizeHeight(16))
                    .opacity(isButtonDisabled ? 0.5 : 1.0)
                    .disabled(isButtonDisabled)
                }

                Spacer()
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .presentationDragIndicator(.visible)
        .alert("Success", isPresented: $showSuccessAlert) {
            Button("OK") {
                dismiss()
            }
        } message: {
            Text("Your password has been successfully updated.")
        }
        .onTapGesture {
            hideKeyboard()
        }
        .onChange(of: newPassword) { _, _ in validate() }
        .onChange(of: confirmPassword) { _, _ in validate() }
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
            }
        }
    }

    // Klavye kapatma yardımcısı
    private func hideKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}

#Preview {
    UpdatePasswordSheet()
}
