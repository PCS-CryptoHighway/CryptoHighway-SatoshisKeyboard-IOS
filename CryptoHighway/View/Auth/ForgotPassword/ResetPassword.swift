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
    // 🔴 YORDAMLAR ARTIK BURADA DEĞİL (2026-08-17, İKİZ EKRAN KURALI):
    // `PasswordPolicy`ye taşındı — ASCII gerekçesi de oraya AYNEN gitti.
    // Sebep: `CreatePassword` bu ekranın İKİZİDİR ve yordamlar burada
    // kapalı kalınca kayıt ekranı kendi tavsiyesini ÖLÇEMİYORDU. Kopyalamak
    // dördüncü ayrışmayı hazırlardı; tek kaynak engelliyor.
    private var policy: PasswordPolicy { PasswordPolicy(password) }

    var isButtonDisabled: Bool {
        error || confirmPassword.isEmpty || !policy.meetsServerPolicy
    }

    var body: some View {
        ZStack(alignment: .top) {
            // VİTRİN-6 (2026-08-17) — zincirin TEK GÖKYÜZÜ. Buradaki ekranlar
                // `DoctrineAtmosphere` (DÜNYA atmosferi) kullanıyordu; ama burası
                // PRE-AUTH: kuşanılmış doktrin yok, o yüzden zaten düz düşüyordu.
                // Auth zincirinin kanonik zemini `ThresholdBackdrop`tur.
                ThresholdBackdrop()

            VStack(spacing: 0) {

                Arrow_Header(title: AppLocale.t("Set a new password")) {
                    router.pop()
                }

                HStack {
                    // VİTRİN-6 — zincirin eyebrow grameri (VerifyEmail emsali).
                    ThresholdEyebrow(.newKey)
                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(8))

                HStack {
                    Text(
                        AppLocale.t("auth.reset.body")
                    )
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .multilineTextAlignment(.leading)
                    Spacer()
                }
                .padding(.top, normalizeHeight(13))

                CustomPasswordInput(
                    password: $password,
                    placeholder: AppLocale.t("auth.reset.new"),
                    leftIconName: "LockKey",
                    error: error
                )
                .padding(.top, normalizeHeight(28))

                CustomPasswordInput(
                    password: $confirmPassword,
                    placeholder: AppLocale.t("auth.reset.confirm"),
                    leftIconName: "LockKey",
                    error: error
                )
                .padding(.top, normalizeHeight(16))
                
                if error {
                    HStack {
                        Text(AppLocale.t("auth.reset.mismatch"))
                            .font(.inter(normalize(12), weight: .regular))
                            .foregroundStyle(.colorError)

                        Spacer()
                    }
                }

                ///öneriler
                VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                    // T11(c) TAMAMLANDI (2026-08-17, İKİZ EKRAN KURALI).
                    // İkiz (`CreatePassword`) generik "Suggestions" başlığını
                    // RDL mono doktrin başlığıyla değiştirmişti ve gerekçesini
                    // yazmıştı ("T11(c) — 'Suggestions' yerine RDL mono
                    // başlık"). Bu ekran düz gri "Öneriler" ile kalmıştı: aynı
                    // karar, YARIM inmiş. Reçete ikizden BİREBİR alındı —
                    // 10pt/.black/monospaced · brandCyan 0.85 · tracking 2.5.
                    Text(AppLocale.t("auth.reset.tips.title"))
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.brandCyan.opacity(0.85))
                        .tracking(2.5)

                    // İKİZLE PAYLAŞILAN ANAHTARLAR (2026-08-17). Bu iki cümle
                    // `CreatePassword`de de yaşıyordu — ama AYRI bir anahtar
                    // ailesinde (cümle-anahtar). İki aile, tek metin: ikizler
                    // ayrışmanın eşiğindeydi. Artık ikisi de
                    // `auth.password.tip.*` okuyor; bir cümle değişirse İKİ
                    // ekranda birden değişir.
                    //
                    // ⚠ Burada `.mix` DÜZ METİN kalır, `PasswordRuleLine`
                    // olmaz: altındaki dört zorunlu satır aynı şeyi ZATEN
                    // ölçüyor (`meetsServerPolicy`in dört bileşeni) — üstüne
                    // beşinci bir yeşil satır koymak aynı olguyu iki kez
                    // sayar. Kayıt ekranında ise o dört satır YOK, o yüzden
                    // orada canlı predikat taşır. Aynı metin, iki bağlam.
                    Text(AppLocale.t("auth.password.tip.mix"))

                    Text(AppLocale.t("auth.password.tip.personalData"))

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
                        // Dördü de KAPININ kuralı (sunucu dayatıyor) → .required.
                        PasswordRuleLine(
                            "At least 8 characters.",
                            isMet: policy.hasMinimumLength)
                        PasswordRuleLine(
                            "Upper and lower case letters.",
                            isMet: policy.hasBothCases)
                        PasswordRuleLine(
                            "At least one number.",
                            isMet: policy.hasDigit)
                        PasswordRuleLine(
                            "At least one special character.",
                            isMet: policy.hasSpecialCharacter)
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
                        AuthGuardLine(.guidance, AppLocale.t("auth.reset.setting"))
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
                            ? AppLocale.t("auth.reset.cta.setting") : AppLocale.t("auth.reset.cta"),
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
    ResetPassword()
}
