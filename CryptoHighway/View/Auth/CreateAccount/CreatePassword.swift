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
                    Text(LocalizedStringKey("REFORGE YOUR KEY"))
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.brandCyan.opacity(0.85))
                        .tracking(2.5)

                    // 🔴 TAVSİYE YANLIŞ PREDİKATI OKUYORDU (HÜKÜM 2026-08-17).
                    // Satır `mixesNumbersAndSymbols` ölçüyordu (rakam + özel
                    // karakter) ama KURTARMA yolu bundan FAZLASINI dayatıyor:
                    // `meetsServerPolicy` = min8 + BÜYÜK/küçük + rakam + özel
                    // (`auth.schema.ts · resetPasswordSchema`). Ölçülen sonuç:
                    // tavsiyeye TAM UYAN oyuncu bile (örn. `abcd123!`) o
                    // şifreyi bir daha KURAMIYOR — büyük harf yok. Yani
                    // tavsiye, uyulduğunda DAHİ sözünü tutmuyordu.
                    //
                    // KARAR (skill · §4.10.A eşik yetkisi; yanlışlıkla Reader'a
                    // yönlendirilmişti): KAPI SIKILMAZ. Kayıt şifresi sunucuya
                    // hiç gitmiyor, dönüşüm ölçümü YOK (§4.10.D.5) ve burası
                    // zincirin EN ZAYIF halkası (E4, 21 dokunuşluk duvar) —
                    // ölçümsüz sürtünme eklemek 13-esikler'in maliyet eşiği
                    // kuralının ihlali olurdu. Onun yerine tavsiye DOĞRU
                    // predikatı okur ve SEBEBİNİ söyler → asimetri sürpriz
                    // olmaktan çıkıp BEYAN olur.
                    //
                    // .recommended KORUNUR: bu bir KAPI DEĞİL. Kapı yeşili
                    // (`brandTunes500`) yalnız zorunlu kuralın; tavsiye kimlik
                    // aksanına döner. Aynı rengi vermek tavsiyeyi kapı gibi
                    // gösterir ve buton açıldığında kafa karıştırır.
                    //
                    // Anahtar İKİZLE PAYLAŞILIR (`auth.password.tip.*`): aynı
                    // iki cümle İKİ AYRI anahtar ailesinde yaşıyordu — burada
                    // cümle-anahtar, `ResetPassword`de `auth.reset.tips.*`. Bu,
                    // `PasswordPolicy` başlığının uyardığı DÖRDÜNCÜ ayrışmanın
                    // ta kendisiydi ("metin kopyalayarak kapatmak bir
                    // sonrakini hazırlar") ve burada kapanıyor.
                    PasswordRuleLine(
                        "auth.password.tip.mix",
                        isMet: policy.meetsServerPolicy,
                        weight: .recommended
                    )

                    // ÖLÇÜLEMEZ TAVSİYE — düz kalır. Ad-soyad/doğum tarihi
                    // içerip içermediğini bilemem; ölçemediğim şeye yeşil
                    // vermek kapıyı değersizleştirir. İkizle AYNI anahtar,
                    // AYNI mekanizma (`AppLocale.t`).
                    Text(AppLocale.t("auth.password.tip.personalData"))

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
        // KLAVYE KAPATMA — bir EYLEM değil bir JEST: oyuncu karar vermiyor,
        // yalnız alanı bırakıyor. Klavyenin inişi geri bildirimin KENDİSİ;
        // üstüne his koymak AN-0'da (21 dokunuşluk kayıt duvarı) gürültü üretir.
        // his:[YOK] — emsal: `CurrencyPrimerSheet` sheet-kapatma muafiyeti.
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
