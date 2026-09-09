//
//  SignIn.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct SignIn: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @StateObject private var vm = AuthViewModel()
    @StateObject private var signInVM = SignInViewModel()

    // D-3 — Firebase dönünce vm.isLoading false oluyor ama navigasyonu
    // checkBackendUser yapıyor; arada buton yeniden aktif → çift trySignIn.
    // Bu bayrak o kör pencereyi kapatır.
    @State private var isOpeningGate = false

    var body: some View {
        ZStack {
            ThresholdBackdrop()

            VStack(spacing: 0) {

                titleSection

                inputSection

                forgotPasswordSection

                googleAndAppleSection

                signInButtonSection

            }
            .padding(.horizontal, normalizeWidth(20))
            .safeAreaInset(edge: .bottom) {
                footerSection
            }

        }
        // DENETİM FIX 1 — ThresholdBackdrop kök seviyede temassız DEĞİL, ama
        // klavye-dismiss'in her boşlukta çalıştığını garanti altına al.
        .contentShape(Rectangle())
        // KLAVYE KAPATMA — bir EYLEM değil bir JEST: oyuncu karar vermiyor,
        // yalnız alanı bırakıyor. Klavyenin inişi geri bildirimin KENDİSİ;
        // üstüne his koymak AN-0'da (21 dokunuşluk kayıt duvarı) gürültü üretir.
        // his:[YOK] — emsal: `CurrencyPrimerSheet` sheet-kapatma muafiyeti.
        .onTapGesture {
            hideKeyboard()
        }
        // T0-8 köprüsü — "bu e-posta zaten kayıtlı" kapısından gelen kullanıcı
        // e-postasını YENİDEN YAZMAZ. Tek seferlik tüketim: oku ve boşalt;
        // sonraki normal açılışlara sızmaz (lastEmail/rememberMe düzenine
        // dokunulmaz).
        .onAppear {
            if !router.prefillSignInEmail.isEmpty {
                vm.email = router.prefillSignInEmail
                router.prefillSignInEmail = ""
            }
        }
        .onChange(of: vm.errorMessage) { _, newValue in
            if newValue != nil {
                isOpeningGate = false
                signInVM.showAlert = true
            }
        }
        // ALERT SÖZLEŞMESİ (2026-08-12) — hunideki ilk kapı çıkmaz olamaz.
        //
        // Giriş başarısız olduğunda tek buton "OK" idi: oyuncu kapatıyor ve
        // aynı ekranda, aynı bilmediği şifreyle kalıyordu. Şifre sıfırlama
        // yolu bu ekranda ZATEN var (`forgotPasswordSection`) ama hata anında
        // görünmüyor — oysa hatanın en yaygın sebebi tam olarak odur.
        // T0-8'in dersi: yalnız "OK" taşıyan alert bir çıkmazdır.
        .alert(LocalizedStringKey("auth.signin.fault.title"), isPresented: $signInVM.showAlert) {
            // 🔴 İKİ YOL, İKİ FARKLI DOĞRU AKSİYON (2026-08-16, prod ölçümü).
            //
            // Bu alert ikisini de aynı seçeneklerle karşılıyordu. Ölçülen
            // zincir: Apple ile giremeyen kullanıcı (apple.1000) parolaya
            // düşüyor, ama hesabı OAuth ile açıldığı için parolası YOK
            // (firebase.17004) → çıkmaz. 23 gerçek kurulumun 16'sı kapıda
            // kaldı; 15'inin HEPSİNDE 17004, 12'sinde AYRICA apple.1000.
            //
            // O anda "Şifreyi sıfırla" demek, parolası OLMAYAN birine
            // olmayan bir şeyi sıfırlatmaktır — teknik olarak doğru,
            // pratikte hiçbir yere götürmeyen aksiyon. Şimdi OAuth dalı
            // kendi doğru yolunu sunuyor.
            if vm.lastFailureWasOAuth {
                Button(LocalizedStringKey("auth.signin.fault.action.retry")) {
                    vm.errorMessage = nil
                    signInVM.showAlert = false
                }
            } else {
            Button(LocalizedStringKey("auth.signin.fault.action.forgot")) {
                vm.errorMessage = nil
                signInVM.showAlert = false
                // E-posta zaten yazılmışsa taşınır — oyuncu ikinci kez yazmaz.
                router.prefillForgotPasswordEmail = AuthViewModel.normalizedEmail(vm.email)
                router.pushForgotPassword()
            }
            // 🔴 T0-8'İN AYNADAKİ İKİZİ — PROD TELEMETRİSİYLE BULUNDU (2026-08-16).
            //
            // Oyuna ulaşamayan 17 kurulumun 15'i burada durdu; 12'si İKİ kapıyı
            // da denedi ve ikisinde de düştü (firebase.17004 + apple.1000).
            // Şifresini yanlış yazan biri Apple'da da `unknown` almaz — bu,
            // HESABI OLMAYAN birinin giriş denemesi desenidir.
            //
            // Firebase'in e-posta gizleme koruması yüzünden 17004 hem "yanlış
            // şifre" hem "böyle bir hesap yok" için döner; ikisi AYIRT EDİLEMEZ.
            // O yüzden alert bugüne dek yalnız "Şifreyi sıfırla" sunuyordu ve
            // hesabı olmayan için o SESSİZ BİR ÇIKMAZ: Firebase bilinmeyen
            // adrese de "gönderildi" der (varlık sızdırmamak için), oyuncu
            // posta kutusunda hiçbir şey bulamaz ve vazgeçer.
            //
            // Çözüm varlık SORGULAMAK DEĞİL (o, enumeration sızıntısı olurdu):
            // iki gerçek sebebin İKİSİNE de bir yol açmak. Seçimi oyuncu yapar.
            Button(LocalizedStringKey("auth.signin.fault.action.register")) {
                vm.errorMessage = nil
                signInVM.showAlert = false
                router.prefillCreateAccountEmail = AuthViewModel.normalizedEmail(vm.email)
                router.swapToCreateAccount()
            }
            }
            Button("OK", role: .cancel) {
                vm.errorMessage = nil
                signInVM.showAlert = false
            }
        } message: {
            Text(vm.lastFailureWasOAuth
                 ? AppLocale.t("auth.signin.fault.oauth")
                 : (vm.errorMessage ?? AppLocale.t("errors.unknown")))
        }
    }

    private func trySignIn() {
        isOpeningGate = true
        armGateWatchdog()
        vm.signIn {
            // Sign in başarılı, şimdi email verification durumunu kontrol et
            // 🔴 KANONİK NORMALİZER (2026-08-17). Burada elle `lowercased()`
            // vardı — TRIM YOK. Bu ekran normalizer'ı ZATEN dört yerde
            // kullanıyor (`:95`, `:117`, `:225` prefill'ler) ama tam da
            // DOĞRULAMA KARARINI veren yerde kullanmıyordu. Sonucu ölçüldü:
            // boşluklu dizede `isEmailVerified(for:)` HER İKİ dalında da
            // kaçırıyor (store anahtarı ≠ , `user.email?.lowercased() ≠`)
            // → DOĞRULANMIŞ oyuncu VerifyEmail'e düşüyor ve o bozuk adrese
            // kod isteniyor. Aşağıdaki `router.verifyEmail`/`createEmail`
            // atamaları da bu değişkenden besleniyor.
            let email = AuthViewModel.normalizedEmail(vm.email)

            if SessionManager.shared.isEmailVerified(for: email) {
                // Email doğrulanmış, ana uygulamaya geç
                SFXManager.shared.playEnhanced(
                    IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.sting ?? ActionSound.login,
                    haptic: .successPop
                )
                AnalyticsManager.shared.track("login", props: ["method": "password"])
                router.onSignedIn()
            } else {
                // Email doğrulanmamış, verify ekranına yönlendir
                router.verifyEmail = email
                router.createEmail = email
                // D-1 FIX — ekran "We've sent a 4-digit code" diyor; kod
                // GERÇEKTEN gönderilsin. İmza aynen (email:onSuccess:); hata
                // yolunda vm.errorMessage zaten "Login Failed" alert'ini
                // tetikliyor → başarısızlık sessiz değil.
                vm.sendVerificationCode(email: email) {
                    isOpeningGate = false
                    router.pushVerifyEmail()
                }
            }
        }
    }

    /// DENETİM BLOCKER FIX — `isOpeningGate`'in KALICI kilitlenmesini kırar.
    /// Kanıt: `checkBackendUser` `.incomplete`/`.notFound` dönerse phase
    /// `.signingUp` olur ve AppCoordinator auth akışı görünürken hiçbir şey
    /// yapmaz (view yıkılmaz) → `username.count < 6` popülasyonu sonsuza
    /// kilitlenirdi. Tek-atış guard, StartView watchdog deseniyle birebir.
    /// SessionManager'a DOKUNULMAZ — yalnız kendi butonunun kilidi.
    private func armGateWatchdog() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 12.0) {
            guard isOpeningGate else { return }
            isOpeningGate = false
        }
    }
}

extension SignIn {

    @ViewBuilder
    private var titleSection: some View {
        Arrow_Header(title: AppLocale.t("Sign in to your account")) {
            router.pop()
        }

        ThresholdEyebrow(.ret)
            .padding(.top, normalizeHeight(16))

        Text(LocalizedStringKey("Sign in to your CryptoHighway account."))
            .foregroundStyle(.colorTextDark.opacity(0.4))
            .font(.inter(normalize(13), weight: .medium))
            .padding(.top, normalizeHeight(6))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, normalizeWidth(52))
    }

    @ViewBuilder
    private var inputSection: some View {
        CustomTextInput(
            input: $vm.email,
            placeholder: signInVM.emailPlaceholder,
            iconName: "email",
            error: signInVM.showAlert,
            keyboard: .emailAddress,
            submit: .continue
        )
        .padding(.top, normalizeHeight(32))

        CustomPasswordInput(
            password: $vm.password,
            error: signInVM.showAlert
        )
        .padding(.top, normalizeHeight(16))
    }

    @ViewBuilder
    private var forgotPasswordSection: some View {
        HStack {
            Spacer()

            Button {
                //MARK: Forgot Password
                hapticFeedback()
                router.confirmType = "reset-password"
                // Yazılmış e-posta taşınır — kullanıcı ikinci kez yazmaz.
                router.prefillForgotPasswordEmail = AuthViewModel.normalizedEmail(vm.email)
                router.pushForgotPassword()
            } label: {
                HStack {
                    Image("fish")
                        .resizable()
                        .renderingMode(.template)
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .frame(
                            width: normalizeWidth(16),
                            height: normalizeWidth(16)
                        )
                    Text(LocalizedStringKey(signInVM.forgotPassword))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.4))

                }
            }
            .buttonStyle(ScaleButtonStyle())   // 12.1 · şifremi unuttum — ikincil bağlantı
        }
        .padding(.top, normalizeHeight(8))
    }

    private var isFormValid: Bool {
        !vm.email.trimmingCharacters(in: .whitespaces).isEmpty
            && !vm.password.isEmpty
    }

    @ViewBuilder
    private var signInButtonSection: some View {
        Spacer()
        if vm.isLoading || isOpeningGate {
            VStack(spacing: normalizeHeight(8)) {
                ProgressView().tint(.brandCyan)
                Text(AppLocale.t("auth.signin.gateOpening"))
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.brandCyan.opacity(0.7))
                    .tracking(2.5)
            }
            .frame(width: normalizeWidth(350), height: normalizeHeight(60))
            .padding(.top, normalizeHeight(42))
        } else {
            CustomButton(
                title: signInVM.signIn,
                bgColor: isFormValid
                    ? .brandTunes500
                    : .brand.opacity(0.1),
                textColor: isFormValid
                ? .brandTunes950 : .colorTextDark.opacity(0.4)
            ) {
                //MARK: Sign In Button
                trySignIn()
            }
            .disabled(!isFormValid)
        }

    }

    // ═══ GEREK-0014 — SAĞLAYICI EŞİTLİĞİ · BURASI CANLI YÜZEY ═══
    //
    // KUSUR NEYDİ: uyum kaydı GEREK-0014 ("Sign in with Apple diğer
    // sağlayıcılarla eşit konumda sunulmalı"; ihlali Guideline 4.8 → ret)
    // kanıtını `Components/Auth/AppleAndGoogleSquare.swift`e dayandırıyordu.
    // O bileşenin dış çağrısı SIFIR — yalnız kendi `#Preview`ından doğuyor.
    // Kural sağlansa da ihlal edilse de kanıt aynı görünüyordu.
    //
    // GERÇEK: eşitlik BU blokta doğar. İki sağlayıcı da AYNI bileşenden
    // (`SignInWithCircleButton`) ve AYNI modifier zinciriyle çiziliyor —
    // yani aynı ölçü. "Apple küçük/aşağıda görünür" ihlali buradan doğardı.
    // İkizi `View/Auth/CreateAccount/CreateAccount.swift` aynı bileşeni
    // kullanır ([[feedback_ikiz_ekran]]).
    //
    // ⚠ SIRA (Google→Apple) BU KAYDIN KONUSU DEĞİLDİR: Apple 4.8 eşitlik
    // dayatır, sıra dayatmaz. Sıra giriş kapısının ilk karesidir ve Reader
    // kararıdır — değişirse İKİ ekranda birden değişir.
    //
    // Ölçen kapı: `tools/numbers/auth_saglayici_esitlik_guard.py`
    // (anayasadaki `mevcutKapi: "YOK"` bu kalemle kapandı).
    @ViewBuilder
    private var googleAndAppleSection: some View {
        VStack(spacing: normalizeHeight(16)) {
            orText()

            HStack {

                SignInWithCircleButton(
                    iconName: "google",
                    action: {
                        vm.handleGoogleSignIn(
                            onSuccess: {
                                SFXManager.shared.playEnhanced(
                    IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.sting ?? ActionSound.login,
                    haptic: .successPop
                )
                                AnalyticsManager.shared.track("login", props: ["method": "oauth"])
                                router.onSignedIn()
                            },
                            onNewUser: { email, name in
                                router.createEmail = email
                                router.createName = name
                                router.isOAuthFlow = true
                                router.pushCreateUsername()
                            },
                            // FIX (audit MEDIUM): OAuth hatası sessizce yutuluyordu →
                            // mesajı vm.errorMessage'a yaz, mevcut "Login Failed" alert'i tetiklensin.
                            onError: { message in vm.errorMessage = message }
                        )
                    }
                )
                .disabled(vm.isLoading)

                SignInWithCircleButton(
                    iconName: "apple-light",
                    action: {
                        vm.handleAppleSignIn(
                            onSuccess: {
                                SFXManager.shared.playEnhanced(
                    IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.sting ?? ActionSound.login,
                    haptic: .successPop
                )
                                AnalyticsManager.shared.track("login", props: ["method": "oauth"])
                                router.onSignedIn()
                            },
                            onNewUser: { email, name in
                                router.createEmail = email
                                router.createName = name
                                router.isOAuthFlow = true
                                router.pushCreateUsername()
                            },
                            // FIX (audit MEDIUM): OAuth hatası sessizce yutuluyordu →
                            // mesajı vm.errorMessage'a yaz, mevcut "Login Failed" alert'i tetiklensin.
                            onError: { message in vm.errorMessage = message }
                        )
                    }
                )
                .disabled(vm.isLoading)
            }
        }
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(20))
    }

    @ViewBuilder
    private var footerSection: some View {
        FooterButton(
            firstText: "Don't you have an account?",
            secondText: "Sign Up",
            action: {
                router.swapToCreateAccount()
            }
        )
        .padding(.top, normalizeHeight(12))
        .padding(.bottom, normalizeHeight(8))
    }
}

#Preview {
    SignIn()
}
