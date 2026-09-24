import Combine
import SwiftUI

final class AuthFlowRouter: ObservableObject {
    @Published var path = NavigationPath()
    @Published var forgotEmail: String = ""
    @Published var verifyEmail: String = ""
    /// T0-8 köprüsü: "bu e-posta zaten kayıtlı" kapısından Login'e geçen
    /// kullanıcının e-postası. SignIn onAppear'da TÜKETİR (okur ve boşaltır) —
    /// kalıcı durum değil, tek seferlik el değişimidir; sonraki normal
    /// Sign In açılışlarına sızmaz.
    @Published var prefillSignInEmail: String = ""
    // ForgotPassword taşıması — Login/CreateAccount'ta zaten yazılmış e-posta
    // ikinci kez YAZDIRILMAZ (prefillSignInEmail ile aynı tek-seferlik desen).
    @Published var prefillForgotPasswordEmail: String = ""
    /// T0-8'İN AYNADAKİ İKİZİ (2026-08-16, prod telemetrisiyle bulundu).
    /// T0-8 "hesabın ZATEN var → Login'e geç" yönünü kapatmıştı. Ters yön
    /// açıktı: hesabı OLMAYAN biri Login'de takılıyor ve kayda dönemiyordu.
    /// Aynı tek-seferlik el değişimi; CreateAccount onAppear'da TÜKETİR.
    @Published var prefillCreateAccountEmail: String = ""
    @Published var createName: String = ""
    @Published var createUsername: String = ""
    @Published var createEmail: String = ""
    @Published var birthDate: Date = Calendar.current.date(byAdding: .year, value: -18, to: Date()) ?? Date()
    @Published var password: String = ""
    @Published var selectedAvatarUrl: String = ""
    @Published var confirmType: String = ""
    @Published var resetToken: String = ""
    @Published var isOAuthFlow: Bool = false
    /// 2026-08-05 yetim-hesap kurtarma — Firebase hesabı VAR ve e-posta
    /// doğrulanmış, ama backend kaydı hiç oluşmamış kullanıcının yolu.
    /// Baştan kayıt DEĞİL, yarım kalan profilin tamamlanması: e-posta/parola/
    /// doğrulama adımları atlanır (`isOAuthFlow` ile aynı kuyruk kullanılır,
    /// StartView doğrudan POST /users çağırır).
    @Published var isProfileRecovery: Bool = false

    enum Screen: Hashable {
        case signIn
        case createAccount
        case verifyEmail
        case forgotPassword
        case forgotPasswordVerify
        case resetPassword
        case resetPasswordSuccess
        case createPassword
        case createName
        case createUsername
        case avatarSelection
        case start
        case guestEntry
        /// h.53 — SK eşiğinde "I have an account"un varışı (Register · Sign in).
        case authOptions
    }

    var onSignedIn: () -> Void = {}
    var onSignupStarted: () -> Void = {}

    func pushSignIn() { path.append(Screen.signIn) }
    func pushCreateAccount() { path.append(Screen.createAccount) }
    func pushVerifyEmail() { path.append(Screen.verifyEmail) }
    func pushForgotPassword() { path.append(Screen.forgotPassword) }
    func pushForgotPasswordVerify() { path.append(Screen.forgotPasswordVerify) }
    func pushResetPassword() { path.append(Screen.resetPassword) }
    func pushResetPasswordSuccess() { path.append(Screen.resetPasswordSuccess) }
    func pushCreatePassword() {
        onSignupStarted()
        path.append(Screen.createPassword)
    }
    func pushCreateName() { path.append(Screen.createName) }
    func pushCreateUsername() { path.append(Screen.createUsername) }
    func pushAvatarSelection() { path.append(Screen.avatarSelection) }
    func pushStart() { path.append(Screen.start) }
    func pushGuestEntry() { path.append(Screen.guestEntry) }
    func pushAuthOptions() { path.append(Screen.authOptions) }

    // ── T19 (2026-08-17) — SignIn ↔ CreateAccount KARDEŞTİR, İNİŞ DEĞİL.
    //
    // Beş çağrı yeri (SignIn footer + alert, CreateAccount footer + inline köprü
    // + alert) `path.append` yapıyordu. İki ekran birbirini push ettiği için
    // ping-pong'da `NavigationPath` SINIRSIZ BÜYÜYOR:
    //   signIn → createAccount → signIn → createAccount → …
    // ve "geri" tuşu oyuncuyu kendi geçmişinin içinde gezdiriyordu (çıkış
    // AuthOptions'a değil, bir önceki takasa gidiyordu).
    //
    // İkisi de kökün (AuthOptions) HEMEN altında, DERİNLİK 1'de yaşıyor. O
    // yüzden geçiş bir EKLEME değil TAKASTIR: path yeniden kurulur, "geri"
    // her zaman AuthOptions'a çıkar.
    //
    // Emsal bu dosyanın kendi `returnToSignIn()`i (:76) — path'i yeniden kurma
    // deseni oradan alındı. Fark: orası PROGRAMATİK bir sıfırlama olduğu için
    // animasyonu kapatıyor; bu KULLANICI dokunuşudur, geçiş animasyonu kalır.
    private func swapAuthEntry(to screen: Screen) {
        var newPath = NavigationPath()
        newPath.append(screen)
        path = newPath
    }

    /// CreateAccount'tan SignIn'e geçiş (footer / "zaten hesabın var" köprüsü).
    func swapToSignIn() { swapAuthEntry(to: .signIn) }

    /// SignIn'den CreateAccount'a geçiş (footer / "hesabın yok mu" köprüsü).
    func swapToCreateAccount() { swapAuthEntry(to: .createAccount) }

    func pop() { if !path.isEmpty { path.removeLast() } }
    func popToRoot() { path = .init() }

    func returnToSignIn() {
        var newPath = NavigationPath()
        newPath.append(Screen.signIn)

        var transaction = Transaction()
        transaction.disablesAnimations = true

        withTransaction(transaction) {
            self.path = newPath
        }
    }

    @ViewBuilder
    func destinationView(for screen: Screen) -> some View {
        switch screen {
        case .signIn:
            SignIn()
                .navigationBarBackButtonHidden()
        case .createAccount:
            CreateAccount()
                .navigationBarBackButtonHidden()
        case .verifyEmail:
            VerifyEmail()
                .navigationBarBackButtonHidden()
        case .forgotPassword:
            ForgotPassword()
                .navigationBarBackButtonHidden()
        case .forgotPasswordVerify:
            ForgotPasswordVerify()
                .navigationBarBackButtonHidden()
        case .resetPassword:
            ResetPassword()
                .navigationBarBackButtonHidden()
        case .resetPasswordSuccess:
            ResetPasswordSuccess()
                .navigationBarBackButtonHidden()
        case .createPassword:
            CreatePassword()
                .navigationBarBackButtonHidden()
        case .createName:
            CreateName()
                .navigationBarBackButtonHidden()
        case .createUsername:
            CreateUsername()
                .navigationBarBackButtonHidden()
        case .avatarSelection:
            AvatarSelection()
                .navigationBarBackButtonHidden()
        case .start:
            StartView()
                .navigationBarBackButtonHidden()
        case .guestEntry:
            GuestEntryView()
                .navigationBarBackButtonHidden()
        case .authOptions:
            AuthOptions()
                .navigationBarBackButtonHidden()
        }
    }
}
