//
//  OAuthReauthSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 20.02.2026.
//

import FirebaseAuth
import SwiftUI

struct OAuthReauthSheet: View {
    let providerIDs: [String]
    let onCancel: () -> Void
    let onCredential: (AuthCredential) -> Void
    let authVM: AuthViewModel

    @State private var isLoading = false
    @State private var errorMessage: String? = nil

    var body: some View {
        VStack(spacing: 24) {
            Text("Kimlik Doğrulama")
                .font(.dmSans(normalize(18), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .padding(.top, normalizeHeight(32))

            Text("Hesabınızı kalıcı olarak silmek için kimliğinizi tekrar doğrulayın.")
                .font(.inter(normalize(14), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(24))

            if let error = errorMessage {
                Text(error)
                    .font(.inter(normalize(13), weight: .regular))
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(24))
            }

            VStack(spacing: 12) {
                if providerIDs.contains("apple.com") {
                    Button {
                        reauth {
                            try await authVM.getAppleCredential()
                        }
                    } label: {
                        Label("Apple ile Doğrula", systemImage: "applelogo")
                            .font(.inter(normalize(15), weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(14))
                            .background(Color(hex: "1C1C1E"))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
                    }
                }

                if providerIDs.contains("google.com") {
                    Button {
                        reauth {
                            try await authVM.getGoogleCredential()
                        }
                    } label: {
                        Label("Google ile Doğrula", image: "google")
                            .font(.inter(normalize(15), weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(14))
                            .background(Color(hex: "FFFFFF"))
                            .foregroundStyle(Color(hex: "1C1C1E"))
                            .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
                    }
                }
            }
            .padding(.horizontal, normalizeWidth(24))
            .disabled(isLoading)
            .overlay { if isLoading { ProgressView() } }

            Button("İptal", role: .cancel, action: onCancel)
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .padding(.bottom, normalizeHeight(24))
        }
        .frame(maxWidth: .infinity)
        .background(Color.colorTabBar.ignoresSafeArea())
        .presentationDetents([.medium])
    }

    private func reauth(getCredential: @escaping () async throws -> AuthCredential) {
        isLoading = true
        errorMessage = nil
        Task {
            do {
                let credential = try await getCredential()
                await MainActor.run {
                    isLoading = false
                    onCredential(credential)
                }
            } catch {
                await MainActor.run {
                    isLoading = false
                    errorMessage = "Doğrulama başarısız: \(error.localizedDescription)"
                }
            }
        }
    }
}
