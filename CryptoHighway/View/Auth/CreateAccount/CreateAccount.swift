//
//  CreateAccount.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct CreateAccount: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @StateObject private var authVM = AuthViewModel()

    @State private var email: String = ""
    // D-4 — onSuccess yarışına ikinci kilit (ekran geri gelince sıfırlanır).
    @State private var didPush = false
    // T0-8b — kapı cevabı: bu e-posta zaten bir hesabın. Köprü inline çizilir;
    // e-posta değişince sıfırlanır (kullanıcı yazım hatasını düzeltebilir).
    @State private var alreadyRegistered = false

    var createNewAccount: String = "Register"
    // T7(b) — backend YALNIZ email kabul ediyor; "phone" vaadi yalandı.
    // "Email address" anahtarı en/tr Localizable.strings'te zaten var.
    var emailPlaceHolder: String = "Email address"
    var createYourAccount: String = "Create Your Account"

    // D-4 — authVM.isLoading zaten set ediliyordu, UI hiç okumuyordu:
    // hızlı çift tap 2 kod isteği + 2 push doğuruyordu.
    private var canSubmit: Bool {
        !email.trimmingCharacters(in: .whitespaces).isEmpty
            && email.contains("@") && email.contains(".")
            && !authVM.isLoading
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Authenticity D1 (yasa 2) — düz colorTabBar zemin yerine
                // StartView'ın atmosfer dili (startBG + üst/alt gradient perde);
                // kayıt ekranı ilk-60-saniye yüzeyinde jenerik form gibi durmaz.
                Color.colorTabBar
                    .ignoresSafeArea()

                // REGRESYON FIX (build 220) — scaledToFill frame'siz kullanılınca
                // görselin ideal genişliği ZStack'i itiyor ve TÜM içerik sağa
                // taşıyordu (Apple butonu ekran dışı, yazılar kesik). Kural:
                // scaledToFill DAİMA geo-frame + clipped ile kafeslenir.
                Image("startBG")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .overlay(alignment: .top) {
                        LinearGradient(colors: [Color.colorTabBar, .clear], startPoint: .bottom, endPoint: .top)
                    }
                    .overlay(alignment: .bottom) {
                        LinearGradient(colors: [Color.colorTabBar.opacity(0.6), .clear], startPoint: .top, endPoint: .bottom)
                    }
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                VStack(spacing: 0) {
                    Arrow_Header(title: AppLocale.t("Create a new account")){
                        router.pop()
                    }

                    // Authenticity D1 (yasa 2) — RDL mono eyebrow hiyerarşisi
                    // (StartView'ın 'WELCOME TO CRYPTOHIGHWAY' dili).
                    Text(AppLocale.t("auth.create.join"))
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.brandCyan.opacity(0.85))
                        .tracking(2.5)
                        .padding(.top, normalizeHeight(16))

                    // T7(a) — RelicLore aforizma grameri. Anahtar EN/TR
                    // Localizable.strings'te (lock-step; eski anahtarın TR
                    // çevirisi kaybolmasın diye yenisi iki dilde de yazıldı).
                    Text(LocalizedStringKey("Every name here was typed, not wished."))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.4))
                        .padding(.top, normalizeHeight(6))

                    CustomTextInput(
                        input: $email,
                        placeholder: emailPlaceHolder,
                        iconName: "email",
                        keyboard: .emailAddress,
                        submit: .continue
                    )
                    .padding(.top, normalizeHeight(28))
                    // T0-8b — kapı cevabı BURADA, huninin İLK adımında çizilir.
                    // Canlı vaka: kayıtlı e-posta kod aldı, 5 ekran doldurdu ve
                    // EN SON adımda "zaten kullanımda" çıkmazına düştü. Artık
                    // sunucu kod GÖNDERMEZ, bu köprü görünür: yanlış kapı
                    // bilgisi + iki çıkış. Alert değil inline — kullanıcı
                    // e-postayı düzeltebilir de (onChange bayrağı sıfırlar).
                    .onChange(of: email) { _, _ in alreadyRegistered = false }

                    if alreadyRegistered {
                        VStack(spacing: normalizeHeight(8)) {
                            Text(LocalizedStringKey("auth.gate.registeredTitle"))
                                .font(.inter(normalize(13), weight: .semibold))
                                .foregroundStyle(.colorTextDark)
                                .multilineTextAlignment(.center)
                            HStack(spacing: normalizeWidth(20)) {
                                Button {
                                    router.prefillSignInEmail = AuthViewModel.normalizedEmail(email)
                                    router.swapToSignIn()
                                } label: {
                                    Text(LocalizedStringKey("auth.gate.signIn"))
                                        .font(.inter(normalize(13), weight: .bold))
                                        .foregroundStyle(Color.brandCyan)
                                }
                                Button {
                                    // Kapıdaki e-posta taşınır (SignIn köprüsüyle aynı desen).
                                    router.prefillForgotPasswordEmail = AuthViewModel.normalizedEmail(email)
                                    router.pushForgotPassword()
                                } label: {
                                    Text(LocalizedStringKey("auth.gate.forgotPassword"))
                                        .font(.inter(normalize(13), weight: .medium))
                                        .foregroundStyle(.colorTextDark.opacity(0.6))
                                }
                            }
                        }
                        .padding(.vertical, normalizeHeight(12))
                        .padding(.horizontal, normalizeWidth(16))
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.brandCyan.opacity(0.08))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.brandCyan.opacity(0.25), lineWidth: 1)
                                )
                        )
                        .padding(.top, normalizeHeight(12))
                    }

                    orText()
                        .padding(.top, normalizeHeight(36))
                    
                    HStack(spacing: normalizeWidth(16)){
                        SignInWithCircleButton(iconName: "google") {
                            authVM.handleGoogleSignIn(
                                onSuccess: {
                                    SFXManager.shared.playEnhanced(ActionSound.login, haptic: .successPop)
                                    router.onSignedIn()
                                },
                                onNewUser: { email, name in
                                    router.createEmail = email
                                    router.createName = name
                                    router.isOAuthFlow = true
                                    router.pushCreateUsername()
                                },
                                // Authenticity D1 (yasa 3) — OAuth hatası sessizce
                                // yutuluyordu (SignIn'deki audit fix'i buraya taşındı):
                                // mesaj errorMessage'a akar, alert tetiklenir.
                                onError: { message in authVM.errorMessage = message }
                            )
                        }
                        .disabled(authVM.isLoading)
                        SignInWithCircleButton(iconName: "apple-light") {
                            authVM.handleAppleSignIn(
                                onSuccess: {
                                    SFXManager.shared.playEnhanced(.login, haptic: .successPop)
                                    router.onSignedIn()
                                },
                                onNewUser: { email, name in
                                    router.createEmail = email
                                    router.createName = name
                                    router.isOAuthFlow = true
                                    router.pushCreateUsername()
                                },
                                // Authenticity D1 (yasa 3) — OAuth hatası sessizce
                                // yutuluyordu (SignIn'deki audit fix'i buraya taşındı):
                                // mesaj errorMessage'a akar, alert tetiklenir.
                                onError: { message in authVM.errorMessage = message }
                            )
                        }
                        .disabled(authVM.isLoading)
                    }
                    .padding(.top, normalizeHeight(36))

                    Spacer()

                    CustomButton(
                        title: authVM.isLoading ? "Sending code…" : createYourAccount,
                        bgColor: canSubmit ? .brandTunes500 : .brand.opacity(0.1),
                        textColor: canSubmit ? .brandTunes950 : .colorTextDark.opacity(0.4)
                    ) {
                        guard canSubmit, !didPush else { return }
                        // Kimlik daha huniye girerken normalleşir: sonraki her
                        // adım (doğrulama, Firebase, POST /users) aynı yazımı
                        // görür. Yazım farkı = kayıt kilidi.
                        let normalized = AuthViewModel.normalizedEmail(email)
                        router.verifyEmail = normalized
                        router.createEmail = normalized
                        authVM.sendVerificationCode(
                            email: router.verifyEmail,
                            intent: "signup",
                            onSuccess: {
                                guard !didPush else { return }
                                didPush = true
                                router.pushVerifyEmail()
                            },
                            onRegistered: {
                                alreadyRegistered = true
                            }
                        )
                    }
                    .padding(.top, normalizeHeight(66))
                    .disabled(!canSubmit)
                    .opacity(canSubmit ? 1 : 0.5)


                }
                // R5 — geri gelindiğinde Register ölmesin.
                // + 2026-08-16: Login'den gelen e-posta TÜKETİLİR (tek seferlik).
                .onAppear {
                    didPush = false
                    if !router.prefillCreateAccountEmail.isEmpty {
                        email = router.prefillCreateAccountEmail
                        router.prefillCreateAccountEmail = ""
                    }
                }
                .safeAreaInset(edge: .bottom, content: {
                    FooterButton(
                        firstText: "Already have an account?",
                        secondText: "Sign In",
                        action: {
                            router.swapToSignIn()
                        }
                    )
                    .padding(.top, normalizeHeight(12))
                    .padding(.bottom, normalizeHeight(16))
                })
                .padding(.horizontal, normalizeWidth(20))
            }
            // Authenticity D1 (yasa 2) — SignIn'in düzeltilmiş hata sunumu
            // birebir: errorMessage akışı → başlıklı alert, OK temizler.
            .alert(isPresented: Binding<Bool>(
                get: { authVM.errorMessage != nil },
                set: { if !$0 { authVM.errorMessage = nil } }
            )) {
                // ALERT SÖZLEŞMESİ (2026-08-12 doğrulama turu) — kayıt
                // hunisinin SON adımı çıkmaz olamaz.
                //
                // Tek buton "OK" idi: oyuncu altı adım doldurmuş hâlde ne
                // olduğunu (başlık jenerik) ve ne yapacağını öğrenmeden
                // ekranda kalıyordu. T0-8'in dersi; SignIn'de bugün aynısı
                // kapatıldı.
                //
                // Bu ekranın en yaygın başarısızlığı e-postanın zaten kayıtlı
                // olmasıdır — ve o durumun köprüsü ZATEN bu dosyada var
                // (:107-108 giriş, :116-117 şifre sıfırlama). Hata anında
                // görünmüyordu; artık görünüyor.
                Alert(
                    title: Text(LocalizedStringKey("auth.signup.fault.title")),
                    message: Text(authVM.errorMessage ?? AppLocale.t("errors.unknown")),
                    primaryButton: .default(Text(LocalizedStringKey("auth.gate.signIn"))) {
                        authVM.errorMessage = nil
                        router.prefillSignInEmail = AuthViewModel.normalizedEmail(email)
                        router.swapToSignIn()
                    },
                    secondaryButton: .cancel(Text(LocalizedStringKey("common.ok")))
                )
            }
            .onTapGesture {
                hideKeyboard()
            }
        }
    }
}

#Preview {
    CreateAccount()
}
