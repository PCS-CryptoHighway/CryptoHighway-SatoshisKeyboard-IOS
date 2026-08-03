//
//  CreatePassword.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.09.2025.
//

import SwiftUI

struct CreatePassword: View {

    @EnvironmentObject private var router: AuthFlowRouter

    @State private var password: String = ""
    @State private var confirmPassword: String = ""

    let createPassword: String = "Create password"
    let passwordPlaceHolder: String = "Password"
    let confirmPasswordPlaceHolder: String = "Confirm Password"
    @State private var error: Bool = false

    private func validate() {
        // Show error only after user started typing confirmPassword
        if !confirmPassword.isEmpty {
            error = (confirmPassword != password)
        } else {
            error = false
        }
    }

    var isButtonDisabled: Bool {
        // FIX (audit HIGH): min uzunluk/güç politikası yoktu ('1' gibi tek karakter kabul
        // ediliyordu). En az 8 karakter zorunlu.
        error || password.isEmpty || confirmPassword.isEmpty || password.count < 8
    }

    var body: some View {
        ZStack(alignment: .top) {
            ThresholdBackdrop()

            VStack(spacing: 0) {

                Arrow_Header(title: NSLocalizedString("Set your password", comment: "")) {
                    router.pop()
                }

                ThresholdEyebrow(.key)
                    .padding(.top, normalizeHeight(16))
                    .frame(maxWidth: .infinity, alignment: .leading)

                CustomPasswordInput(
                    password: $password,
                    placeholder: passwordPlaceHolder,
                    leftIconName: "password",
                    error: error
                )
                .padding(.top, normalizeHeight(16))

                CustomPasswordInput(
                    password: $confirmPassword,
                    placeholder: confirmPasswordPlaceHolder,
                    leftIconName: "password",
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
                    // T11(c) — "Suggestions" yerine RDL mono başlık. Anahtar
                    // EN/TR Localizable.strings'te (lock-step korunur).
                    Text(LocalizedStringKey("FORGE YOUR KEY"))
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.brandCyan.opacity(0.85))
                        .tracking(2.5)

                    Text(
                        "1. Mix numbers, texts and symbols in your password."
                    )

                    Text(
                        "2. We recommend that you do not use data such as date of birth, name-surname."
                    )

                    // CANLI KURAL — isButtonDisabled min-8 istiyordu ama bu
                    // kural kullanıcıya HİÇBİR YERDE söylenmiyordu: buton ölü,
                    // sebep yok. Numaralı listenin ALTINDA (numaralandırma
                    // bozulmaz); metin öğretmiyor, olanı isimlendiriyor.
                    Text(LocalizedStringKey("At least 8 characters."))
                        .foregroundStyle(password.count >= 8
                            ? Color.brandTunes500
                            : Color.colorTextDark.opacity(0.6))
                        .animation(.easeOut(duration: 0.2), value: password.count >= 8)
                }
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, normalizeHeight(16))
                .padding(.horizontal, normalizeWidth(16))
                .background(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .stroke(.colorTextDark.opacity(0.08), lineWidth: 2)
                        .foregroundStyle(.clear)
                )
                .padding(.top, normalizeHeight(16))

                Spacer()

            }
            .safeAreaInset(
                edge: .bottom,
                content: {
                    CustomButton(
                        title: createPassword,
                        bgColor: isButtonDisabled
                        ? .brand.opacity(0.1)
                        : .brandTunes500,
                        textColor: isButtonDisabled
                            ? .colorTextDark.opacity(0.4)
                        : .brandTunes950
                    ) {
                        router.password = password
                        router.pushAvatarSelection()
                    }
                    .disabled(
                        isButtonDisabled
                    )
                    .padding(.bottom, normalizeHeight(16))
                }
            )
            .padding(.horizontal, normalizeWidth(16))
        }
        // DENETİM FIX 1 — backdrop değişince klavye-dismiss ölmesin.
        .contentShape(Rectangle())
        .onTapGesture {
            hideKeyboard()
        }
        .onChange(of: confirmPassword) { _, _ in
            validate()
        }
    }
}

#Preview {
    CreatePassword()
        .environmentObject(AuthFlowRouter())
}
