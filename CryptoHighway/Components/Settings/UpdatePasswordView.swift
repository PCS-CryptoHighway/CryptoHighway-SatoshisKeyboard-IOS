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

                ScrollView(showsIndicators: false) {
                    // 🔴 ÜST ŞERİT ARTIK KAYIYOR — READER TALİMATI (2026-09-15):
                    //    *"top navigatörünü de ... VIP sayfasındaki gibi kayınca kaysın."*
                    //    VIP ölçüldü: onun SABİT üst şeridi YOK, gövdesinin tamamı
                    //    `ScrollView`in içinde. Yani bu bir mekanizma EKLEMEK değil,
                    //    sabit `VStack` çivisini KALDIRMAKTIR — alt navigatörde de aynı
                    //    ders çıkmıştı: *"bir tek biz eklemeyi unutmuşuz gibi."*
                    //    Şerit içeriğin İLK ÇOCUĞU: aynı görünür, artık kımıldıyor.
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")
                    VStack(spacing: 0) {
                        HStack {
                            Text(AppLocale.t("settings.password.current"))
                                .font(.inter(normalize(13), weight: .medium))
                                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                            Spacer()
                        }
                        .padding(.top, normalizeHeight(24))
                        CustomPasswordInput(
                            password: $currentPassword,
                            placeholder: AppLocale.t("settings.password.current"),
                            leftIconName: "password"
                        )
                        .padding(.top, normalizeHeight(12))
                        
                        HStack {
                            Text(AppLocale.t("settings.password.new"))
                                .font(.inter(normalize(13), weight: .medium))
                                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                            Spacer()
                        }
                        .padding(.top, normalizeHeight(16))
                        CustomPasswordInput(
                            password: $newPassword,
                            placeholder: AppLocale.t("settings.password.new"),
                            leftIconName: "password",
                            error: passwordMismatchError
                        )
                        .padding(.top, normalizeHeight(12))
                        
                        HStack {
                            Text(AppLocale.t("settings.password.confirm"))
                                .font(.inter(normalize(13), weight: .medium))
                                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                            Spacer()
                        }
                        .padding(.top, normalizeHeight(16))
                        CustomPasswordInput(
                            password: $confirmPassword,
                            placeholder: AppLocale.t("settings.password.confirm"),
                            leftIconName: "password",
                            error: passwordMismatchError
                        )
                        .padding(.top, normalizeHeight(12))
                        
                        HStack {
                            Text(AppLocale.t("auth.password.mismatch"))
                                .font(.inter(normalize(12), weight: .regular))
                                .foregroundStyle(Color.rdlZararCH)
                            Spacer()
                        }
                        .padding(.top, normalizeHeight(8))
                        .opacity(passwordMismatchError ? 1 : 0)
                        
                        ///öneriler
                        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                            // 🔴 ÜÇÜNCÜ İKİZ (2026-08-17, İKİZ EKRAN KURALI).
                            // Şifre yüzeyi bir ÇİFT değil ÜÇLÜDÜR:
                            // CreatePassword ↔ ResetPassword ↔ BURASI. Üçlünün
                            // üçüncüsü iki hükmü birden kaçırmıştı:
                            //  (1) T11(c) — generik düş-gri "Suggestions" iki
                            //      ikizde RDL mono doktrin başlığına döndü,
                            //      burada ham EN literal olarak kaldı;
                            //  (2) canlı kural satırı — iki ikizde var, burada
                            //      hiç yok (üç tavsiye, sıfır ölçüm).
                            // Aynı üç metin artık İKİZLERLE PAYLAŞILAN
                            // `auth.password.tip.*` ailesinden geliyor.
                            Text(LocalizedStringKey("settings.password.tips.title"))
                                .foregroundStyle(Color.brandCyan.opacity(0.85))
                                .rdlYazi(.bolum)

                            // Kayıt ekranıyla BİREBİR aynı sözleşme: doğru
                            // predikat (`meetsServerPolicy` = kurtarmanın
                            // dayattığı dördü) + tavsiye ağırlığı. Buradaki
                            // şifre de sunucuya HİÇ gitmiyor
                            // (`FirebaseAuthService.updatePassword`), yani kapı
                            // değil BEYAN — ama beyan artık doğru olanı beyan
                            // ediyor.
                            PasswordRuleLine(
                                "auth.password.tip.mix",
                                isMet: policy.meetsServerPolicy,
                                weight: .recommended
                            )

                            Text(AppLocale.t("auth.password.tip.personalData"))

                            // ZORUNLU KURAL — kapı min-8 istiyor ama bunu
                            // kullanıcıya söyleyen tek satır yoktu: buton ölü,
                            // sebep yok (iki ikizde kapatılan aynı kusur).
                            PasswordRuleLine(
                                "At least 8 characters.",
                                isMet: policy.hasMinimumLength
                            )
                        }
                        .font(.inter(normalize(13), weight: .regular))
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, normalizeHeight(16))
                        .padding(.horizontal, normalizeWidth(16))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(16))
                                .stroke(Color.rdlMetin.opacity(0.02), lineWidth: 2)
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
                        title: AppLocale.t("settings.password.title"),
                        bgColor: isButtonDisabled
                        ? Color.rdlVurgu.opacity(0.1)
                        : .brandTunes500,
                        textColor: isButtonDisabled
                        ? Color.rdlMetin.opacity(0.4)
                        : .brandTunes950
                    ) {
                        performUpdate()
                    }
                    .disabled(isButtonDisabled)
                    .padding(.horizontal, normalizeWidth(16))
                }
            })
            .alert(LocalizedStringKey("settings.password.success.title"), isPresented: $showSuccessAlert) {
                Button(AppLocale.t("common.ok")) {
                    router.pop()
                }
            } message: {
                Text(AppLocale.t("settings.password.updated"))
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
                Button(AppLocale.t("common.ok"), role: .cancel) {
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
                        dismissButton: .default(Text(LocalizedStringKey("common.ok")))
                    )
                case .failed:
                    return Alert(
                        title: Text(LocalizedStringKey("settings.password.reset.failed.title")),
                        message: Text(LocalizedStringKey("settings.password.reset.failed.body")),
                        dismissButton: .default(Text(LocalizedStringKey("common.ok")))
                    )
                }
            }
            // his:[YOK]
            .onTapGesture {
                hideKeyboard()
            }
            .onChange(of: newPassword) { _, _ in validate() }
            .onChange(of: confirmPassword) { _, _ in validate() }
        }
        .pageTitle(AppLocale.t("page.updatePassword"))
    }

    /// İKİZ EKRAN KURALI — üçlünün üçü de TEK kaynaktan okur
    /// (`Components/Common/PasswordPolicy.swift`).
    private var policy: PasswordPolicy { PasswordPolicy(newPassword) }

    private var isButtonDisabled: Bool {
        // 🔴 ÜÇÜNCÜ EŞİK ÇELİŞKİSİ KAPANDI (2026-08-17). Burada kapı
        // `count < 6` idi — yani ürün kendi anahtar politikasını ÜÇ farklı
        // sayıyla söylüyordu: kayıt 8 · burası 6 · kurtarma 8+4 kural.
        // HÜKÜM (skill · eşik yetkisi): burası kayıtla HİZALANIR (min 8).
        // Gerekçe kayıttan FARKLI ve daha kolay: burası zincirin zayıf halkası
        // DEĞİL — AN-9, zaten bağlanmış oyuncunun bilinçli eylemi; sürtünme
        // dönüşüme mal olmuyor. Ve çıkmaz yok: şifre yalnız Firebase'e gidiyor
        // (min 6 < bizim 8), tıpkı kayıtta olduğu gibi.
        return passwordMismatchError || currentPassword.isEmpty
            || newPassword.isEmpty || confirmPassword.isEmpty
            || !policy.hasMinimumLength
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
                apiErrorMessage = ErrorMapper.toAppError(error).localizedDescription   // uygulama dili (K6)
                showErrorAlert = true
            }
        }
    }
}

#Preview {
    UpdatePasswordView()
}
