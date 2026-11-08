import AuthenticationServices
import Combine
import CryptoKit
import FirebaseAuth
import FirebaseCore
import Foundation
import GoogleSignIn
import GoogleSignInSwift

final class AuthViewModel: ObservableObject {
    // input
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var rememberMe: Bool = false

    // state
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    /// 🔴 2026-08-16 — SON BAŞARISIZLIK OAUTH MUYDU?
    ///
    /// Giriş hatası alert'i iki AYRI yolu aynı seçeneklerle karşılıyordu.
    /// Prod'da ölçülen zincir şuydu: kullanıcı **Apple ile giremiyor**
    /// (`apple.1000`, çapa hatası) → parolaya düşüyor → ama hesabı Google/
    /// Apple ile açıldığı için PAROLASI YOK → `firebase.17004` → çıkmaz.
    /// 23 gerçek kurulumun 16'sı kapıda kaldı; 15'inin hepsinde 17004, 12'sinde
    /// AYRICA apple.1000 vardı.
    ///
    /// O anda alert "Şifreyi sıfırla" diyordu — parolası OLMAYAN birine.
    /// Bu, T0-8'in kapattığı çıkmazın aynı sınıfı: teknik olarak doğru,
    /// pratikte hiçbir yere GÖTÜRMEYEN bir aksiyon. Bayrak, alert'in doğru
    /// yolu sunmasını sağlar.
    @Published var lastFailureWasOAuth: Bool = false
    @Published var verificationSucceeded: Bool = false
    @Published var resetToken: String? = nil
    @Published var isResetPasswordLoading: Bool = false
    @Published var isResetPasswordError: String? = nil

    //MARK: Get Auth User States
    @Published var getAuthUserError: String? = nil
    @Published var isGetAuthUserLoading: Bool = false
    @Published var user: AppUser?

    //MARK: Update Auth User
    @Published var updateAuthUserLoading: Bool = false
    @Published var updateAuthUserError: String? = nil
    
    //CheckUsername
    @Published var isCheckUsernameLoading: Bool = false
    @Published var isCheckUsernameError: String? = nil
    @Published var isUsernameAvailable: Bool? = nil

    private var cancellables = Set<AnyCancellable>()
    private let auth: FirebaseAuthService

    init(auth: FirebaseAuthService = .shared) {
        self.auth = auth
        // “Remember me” için son kullanılan email’i yükleyebilirsin
        if let saved = UserDefaults.standard.string(forKey: "lastEmail") {
            self.email = saved
            self.rememberMe = UserDefaults.standard.bool(forKey: "rememberMe")
        }
    }

    private func mapFirebaseError(_ error: Error) -> String {
        let appError = ErrorMapper.toAppError(error)
        return appError.localizedMessage
    }

    var isFormValid: Bool {
        // basit validasyon
        !email.trimmingCharacters(in: .whitespaces).isEmpty
            && password.count >= 6
    }

    func checkUsername(username: String, onSuccess: (()->Void)? = nil){
        isCheckUsernameLoading = true
        isCheckUsernameError = nil
        
        AuthService.shared.checkUsername(username: username)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isCheckUsernameLoading = false
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    AuthTelemetry.shared.report(.checkUsername, error: error)
                    let appError = ErrorMapper.toAppError(error)
                    self.isCheckUsernameError = appError.localizedDescription
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                // 2026-06-12 — Username taken durumunda UI'a kırmızı feedback
                // göstermek için error string set edilir. Önceden sadece available
                // case'inde Available banner görünüyordu, taken'da hiçbir feedback
                // yoktu → user "neden ilerlemiyorum" karanlıkta kalıyordu.
                let available = !resp.data.exists
                self.isUsernameAvailable = available
                if !available {
                    self.isCheckUsernameError = "Username already taken"
                }
                onSuccess?()
            }
            .store(in: &cancellables)

    }
    
    func signIn(onSuccess: @escaping () -> Void) {
        guard isFormValid else {
            self.errorMessage =
                "Please enter a valid email and at least 6-char password."
            return
        }
        isLoading = true
        errorMessage = nil
        lastFailureWasOAuth = false  // parola yolu — OAuth değil

        FunnelTelemetry.shared.authStep(.firebaseSignIn, .enter)

        // 🔴 SINIR NORMALİZASYONU (2026-08-17, İKİZ EKRAN KURALI).
        // Buraya kadar e-posta HAM gidiyordu ve normalizasyon ÇAĞIRANIN
        // İNSAFINA bırakılmıştı: `CreateAccount:195` ve `ForgotPassword:105`
        // kanonik `normalizedEmail`i kullanıyor, `SignIn` KULLANMIYORDU.
        // Zincir ölçüldü: `isFormValid:71` yalnız "trim edilince boş mu"
        // diye bakıyor → " Yusuf@Recla.app" GEÇİYOR → Firebase'e boşluklu
        // gidiyor → doğru e-postası olan dönen oyuncu giriş yapamıyor.
        // Kural artık SINIRDA: hiçbir çağıran unutamaz.
        auth.signIn(email: Self.normalizedEmail(email), password: password)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                self.isLoading = false
                if case .failure(let err) = completion {
                    AuthTelemetry.shared.report(
                        .firebaseSignIn, error: err, provider: "password")
                    self.errorMessage = self.mapFirebaseError(err)
                }
            } receiveValue: { [weak self] user in
                guard let self = self else { return }
                FunnelTelemetry.shared.authStep(.firebaseSignIn, .ok)
                // remember logic
                UserDefaults.standard.set(self.rememberMe, forKey: "rememberMe")
                if self.rememberMe {
                    UserDefaults.standard.set(self.email, forKey: "lastEmail")
                } else {
                    UserDefaults.standard.removeObject(forKey: "lastEmail")
                }

                // X67 — giriş açık devralma niyetidir: devredilmiş oturumu geri alır.
                RealTimeCenter.shared.connect(devral: true)

                onSuccess()
            }
            .store(in: &cancellables)
    }

    /// `onEmailInUse` (T0-8c): Firebase "email-already-in-use" artık ölü uçlu
    /// genel alert'e düşmez — çağıran köprü çizer (Giriş yap, e-posta dolu).
    /// Kapı (send adımındaki intent kontrolü) bu durumu normalde İLK adımda
    /// yakalar; burası yarış artıkları içindir: kapıdan geçtikten sonra aynı
    /// e-postayla başka cihazda kayıt tamamlanmış olabilir.
    func signUp(
        email: String,
        password: String,
        onSuccess: @escaping () -> Void,
        onError: ((String) -> Void)? = nil,
        onEmailInUse: (() -> Void)? = nil
    ) {
        // Aynı sınır kuralı kayıt yolunda da. Bugün DOĞRU çalışıyordu ama
        // yalnız ÇAĞIRANIN DİSİPLİNİ sayesinde (`StartView:139` normalize
        // edilmiş `router.createEmail`i geçiyor). Sınırda değilse, yeni bir
        // çağıran eklendiği gün sessizce bozulur.
        self.email = Self.normalizedEmail(email)
        self.password = password
        guard isFormValid else {
            let msg = "Please enter a valid email and at least 6-char password."
            self.errorMessage = msg
            onError?(msg)
            return
        }
        isLoading = true
        errorMessage = nil
        lastFailureWasOAuth = false  // parola yolu — OAuth değil

        // SessionManager'a signup flow başladığını bildir
        SessionManager.shared.startSignupFlow()

        FunnelTelemetry.shared.authStep(.firebaseSignUp, .enter)

        auth.signUp(email: self.email, password: self.password)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                self.isLoading = false
                if case .failure(let err) = completion {
                    // 2026-06-12 — Firebase signUp fail (email-already-in-use
                    // dahil) View'ın alert binding'ine ulaşmıyordu; sadece
                    // authVM.errorMessage doluyor, kullanıcı sessizce takılıyor
                    // ("neden ilerlemiyorum"). onError callback ile View'ın
                    // kendi @State errorMessage'ı set edilir → alert görünür.
                    AuthTelemetry.shared.report(
                        .firebaseSignUp, error: err, provider: "password")
                    SessionManager.shared.refresh()
                    // T0-8c — "zaten kullanımda" bir hata değil, YANLIŞ KAPI
                    // bilgisidir. Köprü isteyen çağıran varsa oraya akar;
                    // genel errorMessage kanalı KİRLETİLMEZ (iki alert'in
                    // yarışması = hangisi görünür belirsizliği).
                    if ErrorMapper.toAppError(err).code == .emailInUse,
                       let onEmailInUse {
                        onEmailInUse()
                        return
                    }
                    let msg = self.mapFirebaseError(err)
                    self.errorMessage = msg
                    onError?(msg)
                }
            } receiveValue: { [weak self] user in
                guard self != nil else { return }
                FunnelTelemetry.shared.authStep(.firebaseSignUp, .ok)
                onSuccess()
            }
            .store(in: &cancellables)
    }

    /// `intent: "signup"` + `onRegistered` (T0-8): kayıt hunisinin İLK adımı
    /// niyetini sunucuya söyler; e-posta zaten kayıtlıysa sunucu kod GÖNDERMEZ
    /// ve `status: "registered"` döner → `onRegistered` köprüyü çizer (Giriş
    /// yap / Şifremi unuttum). Çakışmayı 5 ekran sonra Firebase'den öğrenmek
    /// bu kapının kapattığı canlı vakadır (2026-08-08, yusuf@recla.app).
    /// intent'siz çağrılar (ForgotPassword, SignIn-doğrulanmamış, Resend)
    /// birebir eski davranıştır.
    func sendVerificationCode(
        email: String,
        intent: String? = nil,
        onSuccess: (() -> Void)? = nil,
        onRegistered: (() -> Void)? = nil
    ) {
        // KAYIT KATİLİ (2026-08-05): kodu GÖNDERİRKEN ham e-posta gidiyordu,
        // ONAYLARKEN ise lowercase edilmiş hâli. Sunucu Redis anahtarını
        // e-postadan birebir kuruyor (utils/redisKey.ts) → "Ahmet@Gmail.com"
        // ile gönderilen kod "ahmet@gmail.com" altında aranıyor, hiç bulunamıyor.
        // E-postasında TEK bir büyük harf olan kullanıcı kayıt olamıyordu ve
        // gördüğü mesaj yalan söylüyordu ("kodun süresi doldu"). Autofill,
        // şifre yöneticisi, kopyala-yapıştır ve Kişiler önerisi klavyedeki
        // .never autocapitalization ayarını atlar — yani nadir bir durum değil.
        let target = Self.normalizedEmail(email)
        guard !target.isEmpty else {
            errorMessage = "Please enter an email."
            return
        }
        isLoading = true
        errorMessage = nil
        lastFailureWasOAuth = false  // parola yolu — OAuth değil

        // HUNİ PAYDASI (2026-08-06): bugüne dek yalnız DÜŞENLER ölçülüyordu.
        // Payda olmadan "send_verification_code'da 12 hata" sayısı anlamsız.
        FunnelTelemetry.shared.authStep(.sendVerificationCode, .enter)

        AuthService.shared.sendVerificationCode(email: target, intent: intent)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                self.isLoading = false
                if case .failure(let e) = completion {
                    AuthTelemetry.shared.report(.sendVerificationCode, error: e)
                    self.errorMessage = Self.funnelMessage(.sendVerificationCode, e)
                }
            } receiveValue: { resp in
                // Kapı cevabı: kod GİTMEDİ, hesap zaten var. Bu bir hata
                // değildir (errorMessage'a AKMAZ) — köprü çizilir.
                if resp.status == "registered" {
                    FunnelTelemetry.shared.authStep(.sendVerificationCode, .blocked)
                    onRegistered?()
                    return
                }
                FunnelTelemetry.shared.authStep(.sendVerificationCode, .ok)
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    /// E-posta kimliğinin TEK normalleştirme noktası. Huninin her adımı bunu
    /// kullanır; iki adımın farklı yazımla aynı kimliği araması kayıt kilidi
    /// üretir (bkz. sendVerificationCode).
    static func normalizedEmail(_ raw: String) -> String {
        raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    /// Auth hunisinin hata dili. Bugüne dek buradaki hatalar sunucunun HAM
    /// İngilizce metnini gösteriyordu (`e.errorDescription`) — Türkçe
    /// kullanan bir kullanıcı da "Invalid or expired verification code"
    /// okuyordu. Genel ErrorMapper de yardım etmiyor: OTP hatası
    /// `EXPIRED_TOKEN`'a düşüyor ve "oturumunuz doldu, tekrar giriş yapın"
    /// diyor — yanlış şey söylüyor, kullanıcıyı olmayan bir ekrana yolluyor.
    ///
    /// Bu yüzden huniye özel, ADIMI BİLEN bir çözümleyici: ne olduğunu ve
    /// ŞİMDİ NE YAPILACAĞINI söyler. Tanımadığı durumda genel haritaya düşer,
    /// yani hiçbir hata sessizleşmez.
    static func funnelMessage(_ step: AuthStep, _ error: Error) -> String {
        let classified = AuthTelemetry.classify(error)

        switch (step, classified.code, classified.status) {
        case (.confirmVerificationCode, _, 429):
            return AppLocale.t("auth.fault.tooManyCodeAttempts")
        case (.confirmVerificationCode, _, 400):
            return AppLocale.t("auth.fault.codeRejected")
        case (.sendVerificationCode, _, 500):
            return AppLocale.t("auth.fault.codeNotSent")
        case (.sendVerificationCode, _, 429):
            return AppLocale.t("auth.fault.codeTooSoon")
        default:
            break
        }

        // Ağ yokluğu her adımda aynı şeyi söyler — ve bunu SUNUCU değil cihaz
        // bilir, o yüzden sunucu mesajı beklemeden söylenir.
        if classified.code.hasPrefix("urlerror.") || classified.code == "firebase.17020" {
            return AppLocale.t("auth.fault.offline")
        }

        let appError = ErrorMapper.toAppError(error)

        // SUNUCUNUN SÖYLEDİĞİ SEBEBİ ÇÖPE ATMA (denetim bulgusu, 2026-08-05).
        // Bu fonksiyonun ilk sürümü her zaman genel anahtarı tercih ediyordu;
        // sonuç: POST /users "Username must start with a letter" derken
        // kullanıcı ekranda "Geçersiz istek" görüyordu — yani neyi
        // düzelteceğini öğrenmesi İMKÂNSIZDI. Genel bir cümle, spesifik bir
        // sebebi asla bastıramaz.
        //
        // Kural: 400/403 gibi "senin girdinde bir şey var" hatalarında sunucu
        // somut bir cümle verdiyse O KONUŞUR. Yerelleştirme kaybı, sebebin
        // kaybından iyidir. Sık görülenlerin Türkçesi aşağıda ayrıca var.
        if let serverReason = appError.dynamicMessage?.trimmingCharacters(
            in: .whitespacesAndNewlines
        ), !serverReason.isEmpty,
            let status = classified.status,
            (400...403).contains(status)
        {
            if let known = Self.knownServerReason(serverReason) { return known }
            return serverReason
        }

        let localized = AppLocale.t(appError.key)
        // NSLocalizedString eşleşme bulamazsa anahtarın KENDİSİNİ döner —
        // ekranda "errors.http.serverError" görmek kabul edilemez.
        if localized != appError.key { return localized }
        return appError.localizedMessage
    }

    /// Sunucunun sık dönen doğrulama cümlelerinin yerelleştirilmiş karşılığı.
    /// Eşleşme yoksa sunucunun kendi cümlesi kullanılır — sessizlik değil.
    private static func knownServerReason(_ raw: String) -> String? {
        let text = raw.lowercased()
        if text.contains("username must start with a letter") || text.contains("username") {
            return AppLocale.t("auth.fault.usernameRule")
        }
        if text.contains("17 years") || text.contains("at least 17") {
            return AppLocale.t("auth.fault.ageGate")
        }
        if text.contains("already exists") || text.contains("already in use") {
            return AppLocale.t("auth.fault.accountExists")
        }
        return nil
    }

    func confirmVerificationCode(
        code: String,
        type: String,
        email: String? = nil
    ) {
        let target = Self.normalizedEmail(email ?? self.email)
        isLoading = true
        errorMessage = nil
        lastFailureWasOAuth = false  // parola yolu — OAuth değil

        FunnelTelemetry.shared.authStep(.confirmVerificationCode, .enter)

        AuthService.shared.confirmVerificationCode(
            code: code,
            type: type,
            email: target
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self = self else { return }
            self.isLoading = false
            if case .failure(let e) = completion {
                AuthTelemetry.shared.report(.confirmVerificationCode, error: e)
                self.errorMessage = Self.funnelMessage(.confirmVerificationCode, e)
            }
        } receiveValue: { resp in
            FunnelTelemetry.shared.authStep(.confirmVerificationCode, .ok)
            self.verificationSucceeded = true
            self.resetToken = resp.resetToken
        }
        .store(in: &cancellables)

    }

    //MARK: Reset Password
    func resetPassword(
        password: String,
        email: String? = nil,
        resetToken: String,
        onSuccess: (() -> Void)? = nil
    ) {
        isResetPasswordError = nil
        isResetPasswordLoading = true
        let target = Self.normalizedEmail(email ?? self.email)

        AuthService.shared.resetPassword(
            password: password,
            email: target,
            resetToken: resetToken
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self else { return }
            self.isResetPasswordLoading = false
            self.isResetPasswordError = nil

            switch completion {
            case .finished:
                onSuccess?()
            case .failure(let error):
                AuthTelemetry.shared.report(.resetPassword, error: error)
                self.isResetPasswordError = Self.funnelMessage(.resetPassword, error)
            }
        } receiveValue: { _ in
            //
        }
        .store(in: &cancellables)
    }

    // MARK: - ID Token Management

    /// Firebase ID Token'ını almak için merkezi servisi kullan
    func getIDToken(completion: @escaping (Result<String, Error>) -> Void) {
        FirebaseAuthService.shared.getIDToken(completion: completion)
    }

    // MARK: - Create Auth User

    /// Creates authenticated user in backend system
    func createAuthUser(
        platform: String,
        avatarUrl: String,
        username: String,
        name: String,
        birthDate: Date,
        onSuccess: @escaping () -> Void,
        onError: ((String) -> Void)? = nil,
        // T0-8c ikizi (2026-08-09) — POST /users 409 = GERÇEK username
        // çakışması (check'ten sonra başkası kaydetti, yarış). Jenerik onError
        // StartView'da çıkışsız duvardı; kalıcı-çakışma sınıfı ayrı köprüye akar.
        onConflict: ((String) -> Void)? = nil
    ) {
        isLoading = true
        errorMessage = nil
        lastFailureWasOAuth = false  // parola yolu — OAuth değil

        FirebaseAuthService.shared.getTokenAsync()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.isLoading = false
                    AuthTelemetry.shared.report(.idToken, error: error)
                    let errorMsg = Self.funnelMessage(.idToken, error)
                    self.errorMessage = errorMsg
                    onError?(errorMsg)
                }
            } receiveValue: { [weak self] token in
                guard let self = self else { return }
                self.performCreateAuthUser(
                    platform: platform,
                    avatarUrl: avatarUrl,
                    username: username,
                    name: name,
                    birthDate: birthDate,
                    token: token,
                    onSuccess: onSuccess,
                    onError: onError,
                    onConflict: onConflict
                )
            }
            .store(in: &cancellables)
    }

    /// Performs the actual user creation API call
    private func performCreateAuthUser(
        platform: String,
        avatarUrl: String,
        username: String,
        name: String,
        birthDate: Date,
        token: String,
        onSuccess: @escaping () -> Void,
        onError: ((String) -> Void)? = nil,
        onConflict: ((String) -> Void)? = nil
    ) {
        FunnelTelemetry.shared.authStep(.createUser, .enter)
        AuthService.shared.createAuthUser(
            platform: platform,
            avatarUrl: avatarUrl,
            username: username,
            name: name,
            birthDate: birthDate,
            bearerToken: token
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self = self else { return }
            self.isLoading = false

            if case .failure(let error) = completion {
                AuthTelemetry.shared.report(.createUser, error: error)
                let errorMsg = Self.funnelMessage(.createUser, error)
                self.errorMessage = errorMsg
                // 409 = kalıcı çakışma; retry çözmez. Köprü callback'i varsa
                // oraya, yoksa eski yol (davranış birebir korunur).
                if let onConflict,
                   AuthTelemetry.classify(error).status == 409 {
                    onConflict(errorMsg)
                } else {
                    onError?(errorMsg)
                }
            }
        } receiveValue: { [weak self] response in
            guard let self = self else { return }
            FunnelTelemetry.shared.authStep(.createUser, .ok)
            self.errorMessage = nil
            onSuccess()
        }
        .store(in: &cancellables)
    }

    /// Error category for `getAuthUser` failures. Caller (handleGoogleSignIn,
    /// handleAppleSignIn) bunu kullanarak yanlış akış kararı vermez:
    ///   - `.notFound` → backend'de user kaydı yok, signup akışına geç (yeni user)
    ///   - `.timeout` / `.server` → backend yavaş/down — MEVCUT user, retry göster
    ///   - `.unauthorized` → token geçersiz, sign-out
    ///   - `.other` → bilinmeyen, generic error mesajı
    enum AuthErrorKind {
        case notFound
        case timeout
        case server
        case unauthorized
        case other
    }

    /// APIError → AuthErrorKind. URLError.timedOut + HTTP status code
    /// classification. AuthRepository APIError-strict olduğu için cast
    /// güvenle yapılır; defansif fallback NSError üzerinden timeout yakalar.
    static func classifyAuthError(_ error: Error) -> AuthErrorKind {
        if let api = error as? APIError {
            switch api {
            case .network(let urlErr):
                return urlErr.code == .timedOut ? .timeout : .other
            case .server(let status, _):
                switch status {
                case 401: return .unauthorized
                case 403, 404: return .notFound
                case 500..<600: return .server
                default: return .other
                }
            case .unknown(let inner):
                let ns = inner as NSError
                if ns.domain == NSURLErrorDomain && ns.code == NSURLErrorTimedOut {
                    return .timeout
                }
                return .other
            default:
                return .other
            }
        }
        let ns = error as NSError
        if ns.domain == NSURLErrorDomain && ns.code == NSURLErrorTimedOut {
            return .timeout
        }
        return .other
    }

    //MARK: Get Auth User
    func getAuthUser(
        forceRefresh: Bool = false,
        onSuccess: (() -> Void)? = nil,
        onError: ((String) -> Void)? = nil,
        onErrorKind: ((AuthErrorKind, String) -> Void)? = nil
    ) {
        getAuthUserError = nil

        guard let uid = FirebaseAuthService.shared.currentUser?.uid else {
            // SESSİZ KİLİT (2026-08-05): bu dal onSuccess/onError/onErrorKind'ın
            // HİÇBİRİNİ çağırmıyordu. handleGoogleSignIn ve handleAppleSignIn
            // buraya düştüğünde isLoading true kalıyor ve SignIn ekranı
            // "THE GATE IS OPENING" spinner'ında SONSUZA KADAR asılı kalıyordu
            // — çıkış yok, sebep yok, kullanıcı uygulamayı öldürmek zorunda.
            // Firebase oturumu ile bu çağrı arasındaki yarış nadir ama gerçek.
            isGetAuthUserLoading = false
            let msg = AppLocale.t("auth.fault.sessionVanished")
            getAuthUserError = msg
            AuthTelemetry.shared.report(.getAuthUser, code: "client.no_current_user")
            onErrorKind?(.unauthorized, msg)
            onError?(msg)
            return
        }

        isGetAuthUserLoading = true

        FunnelTelemetry.shared.authStep(.getAuthUser, .enter)

        AuthRepository.shared.fetchAuthUser(
            userId: uid,
            forceRefresh: forceRefresh
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self else { return }
            self.isGetAuthUserLoading = false
            switch completion {
            case .finished:
                FunnelTelemetry.shared.authStep(.getAuthUser, .ok)
                onSuccess?()
            case .failure(let error):
                AuthTelemetry.shared.report(.getAuthUser, error: error)
                let msg = Self.funnelMessage(.getAuthUser, error)
                let kind = AuthViewModel.classifyAuthError(error)
                self.getAuthUserError = msg
                onError?(msg)
                onErrorKind?(kind, msg)
            }
        } receiveValue: { [weak self] user in
            guard let self else { return }
            self.user = user
        }
        .store(in: &cancellables)
    }

    //MARK: Google Sign-In
    @MainActor
    func signInWithGoogle() async -> Bool {
        // 2026-06-11 — fatalError kaldırıldı (App Review reject riski). Firebase
        // misconfigured ise user friendly error + signOut yolu; crash yerine recovery.
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            errorMessage = "Sign-in is temporarily unavailable. Please restart the app."
            return false
        }
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config

        guard
            let windowScene = UIApplication.shared.connectedScenes.first
                as? UIWindowScene,
            let window = windowScene.windows.first,
            let rootViewController = window.rootViewController
        else {
            // Bu dal errorMessage YAZMADAN false dönüyordu; çağıran taraf
            // `onError(self.errorMessage ?? "Unknown error")` yaptığı için
            // kullanıcı ya "Unknown error" ya da ÖNCEKİ hatanın bayat metnini
            // görüyordu — yani yanlış şey söyleniyordu.
            errorMessage = AppLocale.t("auth.fault.noWindow")
            AuthTelemetry.shared.report(
                .oauth, code: "client.no_window", provider: "google")
            return false
        }

        FunnelTelemetry.shared.authStep(.oauth, .enter, provider: "google")

        do {
            let userAuthentication = try await GIDSignIn.sharedInstance.signIn(
                withPresenting: rootViewController
            )
            let user = userAuthentication.user
            guard let idToken = user.idToken else {
                throw NSError(domain: "No ID token", code: 0, userInfo: nil)
            }
            let accessToken = user.accessToken
            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken.tokenString,
                accessToken: accessToken.tokenString
            )
            _ = try await Auth.auth().signIn(with: credential)
            FunnelTelemetry.shared.authStep(.oauth, .ok, provider: "google")
            return true
        } catch {
            // Sheet'i kapatmak KENDİ KARARIDIR, arıza değil. Bugüne dek
            // kullanıcı vazgeçtiğinde "Sign-Up Failed" uyarısı alıyordu —
            // kendi kararı ona bir arıza gibi gösteriliyordu.
            if AuthTelemetry.isUserCancellation(error) {
                errorMessage = nil
        lastFailureWasOAuth = false  // parola yolu — OAuth değil
                return false
            }
            AuthTelemetry.shared.report(.oauth, error: error, provider: "google")
            errorMessage = Self.funnelMessage(.oauth, error)
            return false
        }
    }

    //MARK: Handle Google Sing In
    func handleGoogleSignIn(
        onSuccess: @escaping () -> Void,
        onNewUser: @escaping (_ email: String, _ name: String) -> Void,
        onError: @escaping (String) -> Void
    ) {
        Task {
            await MainActor.run {
                self.isLoading = true
                SessionManager.shared.startSignupFlow()
            }

            let success = await signInWithGoogle()

            if success {
                await MainActor.run {
                    // ÖNEMLİ: error → CreateAccount yönlendirmesi YALNIZ 404
                    // (notFound) için. Timeout/5xx/401 durumunda mevcut user
                    // hesabı kaybolmuş gibi davranmıyoruz; retry alert.
                    // Bug report: a user could not sign in
                    // — backend yavaşlığında /users/me timeout veriyordu, kod
                    // 404 sanıp signup ekranına itmişti.
                    self.getAuthUser(forceRefresh: true, onSuccess: {
                        // Backend'de user var → giriş başarılı
                        self.isLoading = false
                        SessionManager.shared.completeSignupFlow()
                        onSuccess()
                    }, onErrorKind: { kind, errorMsg in
                        self.isLoading = false

                        // Alert pipeline: SignIn.swift `vm.errorMessage`
                        // onChange'ında alert tetikliyor. errorMessage set
                        // edilmezse user hata mesajını GÖRMEZ → "hesabıma
                        // giriş yapılmıyor" hissi (silent failure).
                        let dispatch: (String) -> Void = { msg in
                            self.errorMessage = msg
                            self.lastFailureWasOAuth = true  // OAuth yolu (Google/Apple)
                            onError(msg)
                        }

                        switch kind {
                        case .notFound:
                            // Backend'de user kaydı yok → yeni kullanıcı akışı
                            if let user = FirebaseAuthService.shared.currentUser,
                                let email = user.email
                            {
                                SessionManager.shared.markEmailAsVerified(
                                    email: email
                                )
                                let name = user.displayName ?? ""
                                onNewUser(email, name)
                            } else {
                                dispatch("Google Sign In failed: No user details found.")
                            }
                        case .timeout:
                            // Mevcut user'ın hesabını "yok saymıyoruz" — retry hatası
                            SessionManager.shared.refresh()
                            dispatch("Could not reach the server. Please check your connection and try again.")
                        case .server:
                            SessionManager.shared.refresh()
                            dispatch("The server is temporarily having trouble. Please try again shortly.")
                        case .unauthorized:
                            // Token reddedildi — yeniden sign-in
                            // Doğrudan Auth.signOut() SessionManager'ın
                            // fazını `.signingUp`'ta bırakıyordu ve hata `try?`
                            // ile yutuluyordu. Oturumu SAHİBİ kapatmalı.
                            // MİSAFİR S6 (§3.1): anonim oturumda otomatik
                            // signOut YAPILMAZ — geçici bir 401 misafirin
                            // ilerlemesini geri dönüşsüz silerdi.
                            if Auth.auth().currentUser?.isAnonymous == true {
                                SessionManager.shared.refresh()
                            } else {
                                SessionManager.shared.signOut()
                            }
                            dispatch("Authentication expired. Please sign in again.")
                        case .other:
                            SessionManager.shared.refresh()
                            dispatch(errorMsg)
                        }
                    })
                }
            } else {
                await MainActor.run {
                    self.isLoading = false
                    // KİLİT AÇ: startSignupFlow() sheet açılmadan çağrıldı ve
                    // faz `.signingUp`'a alındı. refresh() bu fazda erken
                    // döndüğü için kilit ASLA açılmıyordu — kullanıcı vazgeçince
                    // uygulama sessizce ölüyordu.
                    SessionManager.shared.abortSignupFlow()
                    // errorMessage nil ⇒ kullanıcı OAuth sheet'ini KENDİSİ
                    // kapattı. Bu bir arıza değil; uyarı gösterme. Eskiden
                    // burada "Unknown error" basılıyordu.
                    guard let msg = self.errorMessage else { return }
                    self.lastFailureWasOAuth = true  // OAuth yolu (Google/Apple)
                    onError(msg)
                }
            }
        }
    }

    func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashed = SHA256.hash(data: inputData)
        return hashed.compactMap { String(format: "%02x", $0) }.joined()
    }

    // MARK: - SIWA iptali için TAZE yetki kodu (2026-09-05, HAT ⑯ · 18.9)
    //
    // Eski tasarım girişteki authorizationCode'u UserDefaults'ta saklıyordu
    // (`siwa.lastAuthCode`): Apple kodu ~5 dk yaşar, silme dakikalar sonra
    // gelir → bayat kod yanılsaması, revoke sessizce düşüyordu. Kod ARTIK
    // SAKLANMAZ: silme anında Apple ile yeniden yetkilendirilir ve taze kod
    // doğrudan `SiwaIptal.calistir`e verilir (Service/SiwaIptal.swift).
    @MainActor
    func tazeAppleYetkiKodu() async throws -> String {
        let credential = try await appleKimligi(rawNonce: randomNonceString())
        guard let veri = credential.authorizationCode,
            let kod = String(data: veri, encoding: .utf8), !kod.isEmpty
        else {
            throw NSError(
                domain: "AppleSignIn", code: -2,
                userInfo: [NSLocalizedDescriptionKey: "Failed to get Apple authorization code"])
        }
        return kod
    }

    /// Apple yetkilendirme sayfası — reauth ve taze kod aynı yolu kullanır.
    @MainActor
    private func appleKimligi(rawNonce: String) async throws -> ASAuthorizationAppleIDCredential {
        let appleIdProvider = ASAuthorizationAppleIDProvider()
        let request = appleIdProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(rawNonce)

        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        let result = try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<ASAuthorization, Error>) in
            let delegate = AppleSignInDelegate(devam: TekAtisDevami(continuation))
            authorizationController.delegate = delegate
            authorizationController.presentationContextProvider = delegate
            authorizationController.performRequests()
            objc_setAssociatedObject(
                authorizationController, "delegate", delegate, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
        guard let appleIDCredential = result.credential as? ASAuthorizationAppleIDCredential else {
            throw NSError(
                domain: "AppleSignIn", code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Failed to get Apple credential"])
        }
        return appleIDCredential
    }

    // MARK: - Reauth Credentials (hesap silme için)

    @MainActor
    func getAppleCredential() async throws -> OAuthCredential {
        let rawNonce = randomNonceString()
        let appleIDCredential = try await appleKimligi(rawNonce: rawNonce)
        guard let identityToken = appleIDCredential.identityToken,
            let idTokenString = String(data: identityToken, encoding: .utf8)
        else {
            throw NSError(
                domain: "AppleSignIn", code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Failed to get Apple credential"])
        }
        return OAuthProvider.appleCredential(
            withIDToken: idTokenString,
            rawNonce: rawNonce,
            fullName: appleIDCredential.fullName
        )
    }

    @MainActor
    func getGoogleCredential() async throws -> AuthCredential {
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            throw NSError(
                domain: "GoogleSignIn", code: -1,
                userInfo: [NSLocalizedDescriptionKey: "No client ID"])
        }
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config

        guard
            let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
            let window = windowScene.windows.first,
            let rootVC = window.rootViewController
        else {
            throw NSError(
                domain: "GoogleSignIn", code: -1,
                userInfo: [NSLocalizedDescriptionKey: "No root view controller"])
        }

        let userAuthentication = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC)
        let user = userAuthentication.user
        guard let idToken = user.idToken else {
            throw NSError(
                domain: "GoogleSignIn", code: -1,
                userInfo: [NSLocalizedDescriptionKey: "No ID token"])
        }

        return GoogleAuthProvider.credential(
            withIDToken: idToken.tokenString,
            accessToken: user.accessToken.tokenString
        )
    }

    func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        let charset: [Character] = Array(
            "0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._"
        )
        var result = ""
        var remainingLength = length

        while remainingLength > 0 {
            var randoms = [UInt8](repeating: 0, count: 16)
            let status = SecRandomCopyBytes(
                kSecRandomDefault,
                randoms.count,
                &randoms
            )
            // 2026-06-11 — fatalError kaldırıldı (App Review reject riski). Edge case
            // (Secure Enclave erişilemiyor) çok nadir; sistemden random fallback ile
            // recovery. Crash yerine sign-in akışı devam eder.
            if status != errSecSuccess {
                randoms = randoms.map { _ in UInt8.random(in: 0...255) }
            }

            randoms.forEach { random in
                if remainingLength == 0 { return }
                if random < charset.count {
                    result.append(charset[Int(random)])
                    remainingLength -= 1
                }
            }
        }
        return result
    }

    @MainActor
    func signInWithApple() async -> Bool {
        FunnelTelemetry.shared.authStep(.oauth, .enter, provider: "apple")
        do {
            // 1) Nonce'u EN BAŞTA üret
            let rawNonce = randomNonceString()

            let appleIdProvider = ASAuthorizationAppleIDProvider()
            let request = appleIdProvider.createRequest()
            request.requestedScopes = [.fullName, .email]
            request.nonce = sha256(rawNonce)  // 2) request'e HASH'li nonce ver

            let authorizationController = ASAuthorizationController(
                authorizationRequests: [request])

            let result = try await withCheckedThrowingContinuation {
                (continuation: CheckedContinuation<ASAuthorization, Error>) in
                let delegate = AppleSignInDelegate(devam: TekAtisDevami(continuation))
                authorizationController.delegate = delegate
                authorizationController.presentationContextProvider = delegate
                authorizationController.performRequests()
                objc_setAssociatedObject(
                    authorizationController,
                    "delegate",
                    delegate,
                    .OBJC_ASSOCIATION_RETAIN_NONATOMIC
                )
            }

            guard
                let appleIDCredential = result.credential
                    as? ASAuthorizationAppleIDCredential,
                let identityToken = appleIDCredential.identityToken,
                let idTokenString = String(data: identityToken, encoding: .utf8)
            else {
                throw NSError(
                    domain: "AppleSignIn",
                    code: -1,
                    userInfo: [
                        NSLocalizedDescriptionKey:
                            "Failed to get Apple ID token"
                    ]
                )
            }

            // 3) Firebase credential: DOĞRU METOD
            let credential = OAuthProvider.appleCredential(
                withIDToken: idTokenString,
                rawNonce: rawNonce,
                fullName: appleIDCredential.fullName
            )

            _ = try await Auth.auth().signIn(with: credential)
            FunnelTelemetry.shared.authStep(.oauth, .ok, provider: "apple")
            return true
        } catch {
            // Apple sheet'ini kapatmak da arıza değildir (bkz. Google dalı).
            if AuthTelemetry.isUserCancellation(error) {
                errorMessage = nil
        lastFailureWasOAuth = false  // parola yolu — OAuth değil
                return false
            }
            AuthTelemetry.shared.report(.oauth, error: error, provider: "apple")
            errorMessage = Self.funnelMessage(.oauth, error)
            return false
        }
    }

    // MARK: - Handle Apple Sign In
    func handleAppleSignIn(
        onSuccess: @escaping () -> Void,
        onNewUser: @escaping (_ email: String, _ name: String) -> Void,
        onError: @escaping (String) -> Void
    ) {
        Task {
            await MainActor.run {
                self.isLoading = true
                SessionManager.shared.startSignupFlow()
            }

            let success = await signInWithApple()

            if success {
                await MainActor.run {
                    // Aynı bug Apple Sign-In'da da var: backend timeout/5xx'te
                    // mevcut user CreateAccount'a yönlendirilmemeli. Sadece
                    // 404 (notFound) → yeni user akışı.
                    self.getAuthUser(forceRefresh: true, onSuccess: {
                        self.isLoading = false
                        SessionManager.shared.completeSignupFlow()
                        onSuccess()
                    }, onErrorKind: { kind, errorMsg in
                        self.isLoading = false

                        let dispatch: (String) -> Void = { msg in
                            self.errorMessage = msg
                            self.lastFailureWasOAuth = true  // OAuth yolu (Google/Apple)
                            onError(msg)
                        }

                        switch kind {
                        case .notFound:
                            if let user = FirebaseAuthService.shared.currentUser,
                                let email = user.email
                            {
                                SessionManager.shared.markEmailAsVerified(
                                    email: email
                                )
                                let name = user.displayName ?? ""
                                onNewUser(email, name)
                            } else {
                                dispatch("Apple Sign In failed: No user details found.")
                            }
                        case .timeout:
                            SessionManager.shared.refresh()
                            dispatch("Could not reach the server. Please check your connection and try again.")
                        case .server:
                            SessionManager.shared.refresh()
                            dispatch("The server is temporarily having trouble. Please try again shortly.")
                        case .unauthorized:
                            // Doğrudan Auth.signOut() SessionManager'ın
                            // fazını `.signingUp`'ta bırakıyordu ve hata `try?`
                            // ile yutuluyordu. Oturumu SAHİBİ kapatmalı.
                            // MİSAFİR S6 (§3.1): anonim oturumda otomatik
                            // signOut YAPILMAZ (bkz. Google dalı).
                            if Auth.auth().currentUser?.isAnonymous == true {
                                SessionManager.shared.refresh()
                            } else {
                                SessionManager.shared.signOut()
                            }
                            dispatch("Authentication expired. Please sign in again.")
                        case .other:
                            SessionManager.shared.refresh()
                            dispatch(errorMsg)
                        }
                    })
                }
            } else {
                await MainActor.run {
                    self.isLoading = false
                    // KİLİT AÇ: startSignupFlow() sheet açılmadan çağrıldı ve
                    // faz `.signingUp`'a alındı. refresh() bu fazda erken
                    // döndüğü için kilit ASLA açılmıyordu — kullanıcı vazgeçince
                    // uygulama sessizce ölüyordu.
                    SessionManager.shared.abortSignupFlow()
                    // errorMessage nil ⇒ kullanıcı OAuth sheet'ini KENDİSİ
                    // kapattı. Bu bir arıza değil; uyarı gösterme. Eskiden
                    // burada "Unknown error" basılıyordu.
                    guard let msg = self.errorMessage else { return }
                    self.lastFailureWasOAuth = true  // OAuth yolu (Google/Apple)
                    onError(msg)
                }
            }
        }
    }

    //MARK: Update Auth User
    func updateAuthUser(avatarUrl: String, onSuccess: (() -> Void)? = nil) {
        updateAuthUserLoading = true
        updateAuthUserError = nil

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            // SESSİZ KİLİT ikizi (2026-08-09, emsal getAuthUser :549-563) —
            // bu dal loading'i true bırakıyordu; bayrağa bağlanan UI kalıcı
            // spinner kazanırdı. Mesaj da aynı kanonik anahtardan.
            updateAuthUserLoading = false
            self.updateAuthUserError = AppLocale.t("auth.fault.sessionVanished")
            return
        }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                AuthService.shared.updateAuthUser(
                    avatarUrl: avatarUrl,
                    userId: userId,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.updateAuthUserError = nil
                self.updateAuthUserLoading = false
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.updateAuthUserError = appError.localizedDescription
                }
            } receiveValue: { _ in
                //
            }
            .store(in: &cancellables)
    }

    //MARK: Update Password
    func updatePassword(
        current: String,
        new: String,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        FirebaseAuthService.shared.updatePassword(
            currentPassword: current,
            newPassword: new
        )
        .receive(on: DispatchQueue.main)
        .sink { completionResult in
            if case .failure(let error) = completionResult {
                completion(.failure(error))
            }
        } receiveValue: { _ in
            completion(.success(()))
        }
        .store(in: &cancellables)
    }

}
