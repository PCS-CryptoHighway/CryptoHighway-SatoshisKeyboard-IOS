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

    /// İKİZ EKRAN KURALI (2026-08-17) — yordamlar `ResetPassword`ün içinde
    /// kapalıydı; `PasswordPolicy`ye alındı ve bu ekran da artık okuyor.
    private var policy: PasswordPolicy { PasswordPolicy(password) }

    var isButtonDisabled: Bool {
        // FIX (audit HIGH): min uzunluk/güç politikası yoktu ('1' gibi tek karakter kabul
        // ediliyordu). En az 8 karakter zorunlu.
        //
        // 🔴 KAPI BİLEREK SIKILMADI (2026-08-17). İkiz (`ResetPassword`)
        // sunucunun 5 kurallı politikasını dayatıyor; burası dayatmıyor çünkü
        // kayıt şifresi sunucuya HİÇ gitmiyor (`createUserSchema`da alan yok),
        // yalnız Firebase'e gidiyor (min 6 < bizim 8 → ÇIKMAZ YOK).
        // Kapıyı burada da sıkmak zincirin EN ZAYIF halkasına (E4) sürtünme
        // ekler ve dönüşüm ölçümü YOK (§4.10.D.5) → HUNİ kararı, Reader kapısı.
        // Karar gelene kadar ekran YALAN SÖYLEMEZ: zorunlu olan yeşile döner,
        // tavsiye olan kimlik aksanına — ikisi AYNI RENK DEĞİL.
        error || password.isEmpty || confirmPassword.isEmpty
            || !policy.hasMinimumLength
    }

    var body: some View {
        ZStack(alignment: .top) {
            ThresholdBackdrop()

            VStack(spacing: 0) {

                Arrow_Header(title: AppLocale.t("Set your password")) {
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

                    // 🔴 ÖLÇÜLMEYEN TAVSİYE (2026-08-17, İKİZ EKRAN KURALI).
                    // Bu satır "sayı, metin ve sembol karıştır" DİYOR ama
                    // söylediği şey ölçülmüyordu — oysa İKİZ (`ResetPassword`)
                    // tam bunu ölçüp yeşile döndürüyor (`hasDigit` +
                    // `hasSpecialCharacter`). Yani alet vardı, bu ekran onu
                    // görmüyordu. Artık ölçülüyor.
                    //
                    // Ama .recommended: bu bir KAPI DEĞİL, tavsiye. Kapı
                    // yeşili (`brandTunes500`) yalnız zorunlu kuralın; tavsiye
                    // kimlik aksanına döner. Aynı rengi vermek tavsiyeyi kapı
                    // gibi gösterir ve buton açıldığında oyuncunun kafasını
                    // karıştırır.
                    PasswordRuleLine(
                        "1. Mix numbers, texts and symbols in your password.",
                        isMet: policy.mixesNumbersAndSymbols,
                        weight: .recommended
                    )

                    // ÖLÇÜLEMEZ TAVSİYE — düz kalır. Ad-soyad/doğum tarihi
                    // içerip içermediğini bilemem; ölçemediğim şeye yeşil
                    // vermek kapıyı değersizleştirir.
                    Text(
                        "2. We recommend that you do not use data such as date of birth, name-surname."
                    )

                    // CANLI KURAL — isButtonDisabled min-8 istiyordu ama bu
                    // kural kullanıcıya HİÇBİR YERDE söylenmiyordu: buton ölü,
                    // sebep yok. Numaralı listenin ALTINDA (numaralandırma
                    // bozulmaz); metin öğretmiyor, olanı isimlendiriyor.
                    // ⚠ Bu ekranın TEK zorunlu kuralı → .required (kapı yeşili).
                    PasswordRuleLine(
                        "At least 8 characters.",
                        isMet: policy.hasMinimumLength
                    )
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
