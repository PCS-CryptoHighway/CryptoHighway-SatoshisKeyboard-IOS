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
            Text("Re-authenticate")
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .padding(.top, normalizeHeight(32))

            Text(AppLocale.t("account.delete.reauth"))
                .font(.inter(normalize(14), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(24))

            if let error = errorMessage {
                Text(error)
                    .font(.inter(normalize(13), weight: .regular))
                    .foregroundStyle(Color.rdlZararCH)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(24))
            }

            VStack(spacing: 12) {
                if providerIDs.contains("apple.com") {
                    // A · KİMLİK — yeniden doğrulama; `.login` bu deponun kimlik sesi.
                    Button {
                            SFXManager.shared.playEnhanced(.login, haptic: .medium)
                        reauth {
                            try await authVM.getAppleCredential()
                        }
                    } label: {
                        Label("Verify with Apple", systemImage: "applelogo")
                            .font(.inter(normalize(14), weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(12))
                            .background(Color.oauthMurekkep)
                            .foregroundStyle(Color.rdlMetin)
                            .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
                    }
                    .buttonStyle(LFAPressStyle())   // 12.1 · BİRİNCİL — sheet'in ANA eylemi (Apple ile doğrula)
                }

                if providerIDs.contains("google.com") {
                    // A · KİMLİK — ikizi Apple dalıyla AYNI his ([[feedback_ikiz_ekran]]).
                    Button {
                            SFXManager.shared.playEnhanced(.login, haptic: .medium)
                        reauth {
                            try await authVM.getGoogleCredential()
                        }
                    } label: {
                        Label("Verify with Google", image: "google")
                            .font(.inter(normalize(14), weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(12))
                            .background(.colorTextDark)
                            .foregroundStyle(Color.oauthMurekkep)
                            .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
                    }
                    .buttonStyle(LFAPressStyle())   // 12.1 · BİRİNCİL — ikizi Apple dalıyla AYNI ağırlık
                }
            }
            .padding(.horizontal, normalizeWidth(24))
            .disabled(isLoading)
            .overlay { if isLoading { ProgressView() } }

            Button(AppLocale.t("common.cancel"), role: .cancel, action: onCancel)
                .font(.inter(normalize(14), weight: .medium))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .padding(.bottom, normalizeHeight(24))
        }
        .frame(maxWidth: .infinity)
        .background { DoctrineAtmosphere() }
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
                    // Sabit EN önek + cihaz dilli Firebase metni yerine uygulama dili (K6).
                    errorMessage = ErrorMapper.toAppError(error).localizedDescription
                }
            }
        }
    }
}
