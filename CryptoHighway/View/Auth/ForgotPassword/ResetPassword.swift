//
//  ResetPassword.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.09.2025.
//

import SwiftUI

struct ResetPassword: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @Environment(\.dismiss) private var dismiss

    @StateObject private var vm = AuthViewModel()

    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var error: Bool = false

    private func validate() {
        // Show error only after user started typing confirmPassword
        if !confirmPassword.isEmpty {
            error = (confirmPassword != password)
        } else {
            error = false
        }
    }

    // MARK: - Sunucu şifre politikası (auth.schema.ts · resetPasswordSchema)
    //
    // KAYIT-ÖLDÜREN UYUŞMAZLIK (denetim bulgusu 2026-08-05): istemci YALNIZ
    // "en az 8 karakter" istiyordu; sunucu ise min 8 + küçük harf + BÜYÜK harf
    // + rakam + özel karakter istiyor. Kullanıcı geçerli sandığı şifreyle
    // "Reset Password"a basıyor ve 400 yiyordu — üstelik ekrandaki "Öneriler"
    // metni kuralı SÖYLEMİYORDU bile. Şifresini unutmuş kullanıcı, hesabına
    // geri dönemiyordu. İstemci sunucudan DAHA GEVŞEK olamaz.
    //
    // NEDEN ASCII: sunucunun regex'leri `[a-z]` / `[A-Z]` / `\d` — hepsi
    // ASCII. Swift'in `isLowercase`/`isNumber` Unicode'dur ("ç" küçük harf,
    // "٣" rakam sayılır). Unicode kullansaydık istemci "geçerli" derken sunucu
    // yine reddederdi; yani tam da kapattığımız tuzağı yeniden açardık.
    private var hasMinimumLength: Bool { password.count >= 8 }
    private var hasLowercase: Bool {
        password.contains { $0.isASCII && $0.isLowercase }
    }
    private var hasUppercase: Bool {
        password.contains { $0.isASCII && $0.isUppercase }
    }
    private var hasDigit: Bool {
        password.contains { $0.isASCII && $0.isNumber }
    }
    /// Sunucu kuralı `[^A-Za-z0-9]`: ASCII harf/rakam OLMAYAN her şey özel
    /// karakter sayılır (bu yüzden "ç" de geçer — sunucu da öyle sayıyor).
    private var hasSpecialCharacter: Bool {
        password.contains { !($0.isASCII && ($0.isLetter || $0.isNumber)) }
    }
    /// Ekranda dört satır gösterilir; büyük/küçük harf tek bir satırda
    /// birleştirilir çünkü kullanıcı için tek bir eylemdir.
    private var hasBothCases: Bool { hasLowercase && hasUppercase }

    private var meetsServerPolicy: Bool {
        hasMinimumLength && hasBothCases && hasDigit && hasSpecialCharacter
    }

    var isButtonDisabled: Bool {
        error || confirmPassword.isEmpty || !meetsServerPolicy
    }

    /// Tek bir politika satırı. Sağlandığında marka yeşiline döner —
    /// CreatePassword'daki "At least 8 characters." satırının aynı dili.
    @ViewBuilder
    private func ruleLine(_ key: String, isMet: Bool) -> some View {
        Text(LocalizedStringKey(key))
            .foregroundStyle(
                isMet ? Color.brandTunes500 : Color.colorTextDark.opacity(0.6)
            )
            .animation(.easeOut(duration: 0.2), value: isMet)
    }

    var body: some View {
        ZStack(alignment: .top) {
            DoctrineAtmosphere()

            VStack(spacing: 0) {

                Arrow_Header(title: NSLocalizedString("Set a new password", comment: "")) {
                    router.pop()
                }

                HStack {
                    Text(
                        "Your new password must be different from previous used password."
                    )
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .multilineTextAlignment(.leading)
                    Spacer()
                }
                .padding(.top, normalizeHeight(13))

                CustomPasswordInput(
                    password: $password,
                    placeholder: "New Password",
                    leftIconName: "LockKey",
                    error: error
                )
                .padding(.top, normalizeHeight(28))

                CustomPasswordInput(
                    password: $confirmPassword,
                    placeholder: "Confirm New Password",
                    leftIconName: "LockKey",
                    error: error
                )
                .padding(.top, normalizeHeight(16))
                
                if error {
                    HStack {
                        Text("Passwords do not match")
                            .font(.inter(normalize(12), weight: .regular))
                            .foregroundStyle(.colorError)

                        Spacer()
                    }
                }

                ///öneriler
                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    Text("Suggestions")

                    Text(
                        "1. Mix numbers, texts and symbols in your password."
                    )

                    Text(
                        "2. We recommend that you do not use data such as date of birth, name-surname."
                    )

                    // CANLI KONTROL LİSTESİ — CreatePassword'daki desenin
                    // aynısı. Kural öğretilmiyor, OLAN isimlendiriliyor:
                    // sağlanan satır yeşile döner, buton ancak dördü de
                    // yeşilken açılır. Numaralı önerilerin ALTINDA duruyor ki
                    // numaralandırma bozulmasın.
                    //
                    // Kendi (daha dar) aralığında gruplanıyor: hem tek bir
                    // kontrol listesi gibi okunuyor, hem de dört satırın küçük
                    // ekranlarda ürettiği yükseklik baskısı azalıyor.
                    VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                        ruleLine(
                            "At least 8 characters.", isMet: hasMinimumLength)
                        ruleLine(
                            "Upper and lower case letters.",
                            isMet: hasBothCases
                        )
                        ruleLine("At least one number.", isMet: hasDigit)
                        ruleLine(
                            "At least one special character.",
                            isMet: hasSpecialCharacter
                        )
                    }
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

                // SESSİZ EKRAN (2026-08-05): şifre sıfırlama başarısız olunca
                // `vm.isResetPasswordError` doluyordu ama bu dosyada tek bir
                // okuma yoktu — kullanıcı "Reset Password"a basıyor, hiçbir şey
                // olmuyordu. Süresi dolmuş bir reset token ile gelen kullanıcı
                // sonsuza kadar burada kalıyordu.
                Group {
                    if vm.isResetPasswordLoading {
                        AuthGuardLine(.guidance, "Setting your new password…")
                    } else if let fault = vm.isResetPasswordError {
                        AuthGuardLine(.fault, fault)
                    }
                }
                .padding(.top, normalizeHeight(12))
                .animation(.easeOut(duration: 0.18), value: vm.isResetPasswordError)

                Spacer()

            }
            .safeAreaInset(
                edge: .bottom,
                content: {
                    CustomButton(
                        title: vm.isResetPasswordLoading
                            ? "Setting password…" : "Reset Password",
                        bgColor: isButtonDisabled
                        ? .brand.opacity(0.1)
                        : .brandTunes500,
                        textColor: isButtonDisabled
                            ? .colorTextDark.opacity(0.4)
                        : .brandTunes950
                    ) {
                        guard !isButtonDisabled, !vm.isResetPasswordLoading
                        else { return }
                        vm.resetPassword(
                            password: password,
                            email: router.forgotEmail,
                            resetToken: router.resetToken
                        ) {
                            router.pushResetPasswordSuccess()
                        }
                    }
                    .disabled(isButtonDisabled || vm.isResetPasswordLoading)
                    .opacity(
                        (isButtonDisabled || vm.isResetPasswordLoading) ? 0.5 : 1
                    )
                    .padding(.bottom, normalizeHeight(16))
                }
            )
            .padding(.horizontal, normalizeWidth(16))
        }
        .onTapGesture {
            hideKeyboard()
        }
        .onChange(of: confirmPassword) { _, _ in
            validate()
        }
    }
}

#Preview {
    ResetPassword()
}
