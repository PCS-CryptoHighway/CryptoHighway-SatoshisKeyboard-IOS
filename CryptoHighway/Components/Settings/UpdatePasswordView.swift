//
//  UpdatePasswordSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 24.12.2025.
//

import Combine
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
    /// Sıfırlama e-postası gönderildi/gönderilemedi kapanışı.
    @State private var resetMailState: ResetMailState? = nil

    private enum ResetMailState: Identifiable {
        case sent(String)
        case failed
        var id: String { if case .sent(let e) = self { return "s:\(e)" } else { return "f" } }
    }

    /// MEVCUT ŞİFREYİ HATIRLAMAYAN OYUNCUNUN TEK ÇIKIŞI (2026-08-12).
    ///
    /// `FirebaseAuthService.resetPassword(email:)` YAZILMIŞ ama repo genelinde
    /// HİÇ ÇAĞIRANI YOKTU — ölü kod. Oysa bu ekranın en yaygın hatası tam da
    /// "mevcut şifre yanlış" ve o durumda "tekrar dene" bir çözüm değil, aynı
    /// duvardır. Şifre sıfırlama akışı auth flow'unda yaşıyor ve giriş yapmış
    /// oyuncu oraya GİDEMEZ (`MainFlowRouter`da `pushForgotPassword` yok).
    /// Yani çıkış vardı, ulaşılamıyordu.
    private func sendResetMail() {
        guard let email = authVM.user?.email, !email.isEmpty else {
            resetMailState = .failed
            return
        }
        // `_ = publisher.sink { }` KULLANILMAZ: dönen AnyCancellable hemen
        // serbest kalır, abonelik iptal olur ve kapanış alert'i HİÇ görünmez
        // (Firebase çağrısı yine gider — yani e-posta gider, oyuncu bilmez).
        // Task aboneliği kendi ömrü boyunca tutar.
        Task { @MainActor in
            do {
                for try await _ in FirebaseAuthService.shared.resetPassword(email: email).values {
                    break
                }
                resetMailState = .sent(email)
            } catch {
                resetMailState = .failed
            }
        }
    }

    var body: some View {
        ZStack (alignment: .top) {
            DoctrineAtmosphere()
            
            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        HStack {
                            Text("Current Password")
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
                            Text("New Password")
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
                            Text("Confirm New Password")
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
                .padding(.top, normalizeHeight(20))
            }
            .safeAreaInset(edge: .bottom, content: {
                if isLoading {
                    ProgressView()
                        .padding(.vertical, normalizeHeight(16))
                } else {
                    CustomButton(
                        title: "Change Your Password",
                        bgColor: isButtonDisabled
                        ? .brand.opacity(0.1)
                        : .brandTunes500,
                        textColor: isButtonDisabled
                        ? .colorTextDark.opacity(0.4)
                        : .brandTunes950
                    ) {
                        performUpdate()
                    }
                    .disabled(isButtonDisabled)
                    .padding(.horizontal, normalizeWidth(16))
                }
            })
            .alert(LocalizedStringKey("settings.password.success.title"), isPresented: $showSuccessAlert) {
                Button("OK") {
                    router.pop()
                }
            } message: {
                Text("Password updated.")
            }
            // N-12 (2026-08-11): HATA alert'i `router.pop()` yapıyordu — yani
            // "mevcut şifren yanlış" diyip oyuncuyu ekrandan ATIYORDU; yeniden
            // denemek için tüm yolu baştan yürümek gerekiyordu. Başarı dalı
            // pop yapar (iş bitti), hata dalı YAPMAZ: ekranda kalınır, yalnız
            // yanlış olan alan temizlenir ve odaklanılır.
            // N-12 ekranda kalmayı sağladı; ilerleten aksiyon EKSİKTİ.
            // Hatanın en yaygın sebebi mevcut şifreyi hatırlamamaktır ve o
            // durumda "tekrar dene" bir çözüm değil, aynı duvardır.
            // Sıfırlama yolu tek dokunuş ötede — alert onu gösterir.
            .alert(LocalizedStringKey("settings.password.fault.title"), isPresented: $showErrorAlert) {
                Button(LocalizedStringKey("settings.password.fault.action.mail")) {
                    showErrorAlert = false
                    sendResetMail()
                }
                Button("OK", role: .cancel) {
                    currentPassword = ""
                    validate()
                }
            } message: {
                Text(apiErrorMessage ?? AppLocale.t("settings.password.fault.body"))
            }
            .alert(item: $resetMailState) { state in
                switch state {
                case .sent(let email):
                    // Adres GÖSTERİLİR: oyuncu hangi kutuya bakacağını bilir.
                    return Alert(
                        title: Text(LocalizedStringKey("settings.password.reset.sent.title")),
                        message: Text(verbatim: email),
                        dismissButton: .default(Text("OK"))
                    )
                case .failed:
                    return Alert(
                        title: Text(LocalizedStringKey("settings.password.reset.failed.title")),
                        message: Text(LocalizedStringKey("settings.password.reset.failed.body")),
                        dismissButton: .default(Text("OK"))
                    )
                }
            }
            .onTapGesture {
                hideKeyboard()
            }
            .onChange(of: newPassword) { _, _ in validate() }
            .onChange(of: confirmPassword) { _, _ in validate() }
        }
        .preference(key: TabBarHiddenKey.self, value: true)
        .pageTitle(AppLocale.t("page.updatePassword"))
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
                // Güvenlik kilometre taşı sessiz kalmasın (imza).
                SFXManager.shared.playEnhanced(.win, haptic: .successPop)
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
