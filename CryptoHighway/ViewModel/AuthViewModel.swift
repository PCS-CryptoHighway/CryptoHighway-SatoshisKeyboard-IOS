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
                    let appError = ErrorMapper.toAppError(error)
                    self.isCheckUsernameError = appError.localizedDescription
                    print(error)
                    print("❌ API Hatası: \(appError.localizedDescription)")
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.isUsernameAvailable = !resp.data.exists
                print("API Başarılı username uygun✅")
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

        auth.signIn(email: email, password: password)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                self.isLoading = false
                if case .failure(let err) = completion {
                    self.errorMessage = self.mapFirebaseError(err)
                }
            } receiveValue: { [weak self] user in
                guard let self = self else { return }
                // remember logic
                UserDefaults.standard.set(self.rememberMe, forKey: "rememberMe")
                if self.rememberMe {
                    UserDefaults.standard.set(self.email, forKey: "lastEmail")
                } else {
                    UserDefaults.standard.removeObject(forKey: "lastEmail")
                }

                RealTimeCenter.shared.connect()

                onSuccess()
            }
            .store(in: &cancellables)
    }

    func signUp(email: String, password: String, onSuccess: @escaping () -> Void) {
        self.email = email
        self.password = password
        guard isFormValid else {
            self.errorMessage =
                "Please enter a valid email and at least 6-char password."
            return
        }
        isLoading = true
        errorMessage = nil

        // SessionManager'a signup flow başladığını bildir
        SessionManager.shared.startSignupFlow()

        auth.signUp(email: self.email, password: self.password)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                self.isLoading = false
                if case .failure(let err) = completion {
                    self.errorMessage = self.mapFirebaseError(err)
                }
            } receiveValue: { [weak self] user in
                guard self != nil else { return }
                onSuccess()
            }
            .store(in: &cancellables)
    }

    func sendVerificationCode(email: String, onSuccess: (() -> Void)? = nil) {
        guard !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else {
            errorMessage = "Please enter an email."
            return
        }
        isLoading = true
        errorMessage = nil

        AuthService.shared.sendVerificationCode(email: email)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                self.isLoading = false
                if case .failure(let e) = completion {
                    let msg = e.errorDescription ?? e.localizedDescription
                    self.errorMessage = msg
                    print("sendVerificationCode error -> ", msg)
                }
            } receiveValue: { resp in
                print("sendVerificationCode ok -> ", resp.message)
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    func confirmVerificationCode(
        code: String,
        type: String,
        email: String? = nil
    ) {
        let target = (email ?? self.email).trimmingCharacters(
            in: .whitespacesAndNewlines
        ).lowercased()
        isLoading = true
        errorMessage = nil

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
                let msg = e.errorDescription ?? e.localizedDescription
                self.errorMessage = msg
                print("confirmVerificationCode error -> ", msg)
            }
        } receiveValue: { resp in
            print("confirmVerificationCode ok -> ", resp.message)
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
        let target = (email ?? self.email).trimmingCharacters(
            in: .whitespacesAndNewlines
        ).lowercased()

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
                let appError = ErrorMapper.toAppError(error)
                self.isResetPasswordError = appError.localizedDescription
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
        onSuccess: @escaping () -> Void,
        onError: ((String) -> Void)? = nil
    ) {
        print("🔵 [createAuthUser] Called with username: \(username), name: \(name), platform: \(platform)")
        isLoading = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.isLoading = false
                    let errorMsg = error.localizedDescription
                    self.errorMessage = errorMsg
                    print("🔴 [createAuthUser] Token fetch FAILED: \(errorMsg)")
                    onError?(errorMsg)
                }
            } receiveValue: { [weak self] token in
                guard let self = self else { return }
                print("🟢 [createAuthUser] Token fetched, calling POST /users...")
                self.performCreateAuthUser(
                    platform: platform,
                    avatarUrl: avatarUrl,
                    username: username,
                    name: name,
                    token: token,
                    onSuccess: onSuccess,
                    onError: onError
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
        token: String,
        onSuccess: @escaping () -> Void,
        onError: ((String) -> Void)? = nil
    ) {
        AuthService.shared.createAuthUser(
            platform: platform,
            avatarUrl: avatarUrl,
            username: username,
            name: name,
            bearerToken: token
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self = self else { return }
            self.isLoading = false

            if case .failure(let error) = completion {
                let errorMsg =
                    error.errorDescription ?? error.localizedDescription
                self.errorMessage = errorMsg
                print("createAuthUser error ->", errorMsg)
                onError?(errorMsg)
            }
        } receiveValue: { [weak self] response in
            guard let self = self else { return }
            print("createAuthUser success ->", response.data.id)
            self.errorMessage = nil
            onSuccess()
        }
        .store(in: &cancellables)
    }

    //MARK: Get Auth User
    func getAuthUser(
        forceRefresh: Bool = false,
        onSuccess: (() -> Void)? = nil,
        onError: ((String) -> Void)? = nil
    ) {
        getAuthUserError = nil

        guard let uid = FirebaseAuthService.shared.currentUser?.uid else {
            isGetAuthUserLoading = false
            return
        }

        isGetAuthUserLoading = true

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
                onSuccess?()
            case .failure(let error):
                self.getAuthUserError = error.localizedDescription
                onError?(error.localizedDescription)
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
        guard let clientID = FirebaseApp.app()?.options.clientID else {
            fatalError("No client ID found in Firebase configuration")
        }
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config

        guard
            let windowScene = UIApplication.shared.connectedScenes.first
                as? UIWindowScene,
            let window = windowScene.windows.first,
            let rootViewController = window.rootViewController
        else {
            print("There is no root view controller")
            return false
        }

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
            let result = try await Auth.auth().signIn(with: credential)
            let firebaseUser = result.user
            print(
                "User \(firebaseUser.uid) signed in with email \(firebaseUser.email ?? "unknown")"
            )
            return true
        } catch {
            print(error.localizedDescription)
            errorMessage = error.localizedDescription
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
            print("🔵 [GoogleSignIn] signInWithGoogle result: \(success)")
            print("🔵 [GoogleSignIn] Firebase currentUser uid: \(FirebaseAuthService.shared.currentUser?.uid ?? "nil")")
            print("🔵 [GoogleSignIn] Firebase currentUser email: \(FirebaseAuthService.shared.currentUser?.email ?? "nil")")

            if success {
                await MainActor.run {
                    self.getAuthUser(forceRefresh: true) {
                        // 1. Kullanıcı veritabanında var, giriş başarılı
                        print("🟢 [GoogleSignIn] getAuthUser SUCCESS - user exists in backend")
                        self.isLoading = false
                        SessionManager.shared.completeSignupFlow()
                        onSuccess()
                    } onError: { errorMsg in
                        // 2. Kullanıcı veritabanında yok (GetAuthUser başarısız), yani Yeni Kullanıcı
                        print("🔴 [GoogleSignIn] getAuthUser FAILED: \(errorMsg)")
                        self.isLoading = false

                        // Firebase'den email ve ismi alıp View'a gönderelim
                        if let user = FirebaseAuthService.shared.currentUser,
                            let email = user.email
                        {
                            SessionManager.shared.markEmailAsVerified(
                                email: email
                            )
                            let name = user.displayName ?? ""
                            onNewUser(email, name)
                        } else {
                            onError(
                                "Google Sign In failed: No user details found."
                            )
                        }
                    }
                }
            } else {
                await MainActor.run {
                    self.isLoading = false
                    SessionManager.shared.refresh()
                    onError(self.errorMessage ?? "Unknown error")
                }
            }
        }
    }

    func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashed = SHA256.hash(data: inputData)
        return hashed.compactMap { String(format: "%02x", $0) }.joined()
    }

    // MARK: - Reauth Credentials (hesap silme için)

    @MainActor
    func getAppleCredential() async throws -> OAuthCredential {
        let rawNonce = randomNonceString()
        let appleIdProvider = ASAuthorizationAppleIDProvider()
        let request = appleIdProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(rawNonce)

        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        let result = try await withCheckedThrowingContinuation {
            (continuation: CheckedContinuation<ASAuthorization, Error>) in
            let delegate = AppleSignInDelegate(continuation: continuation)
            authorizationController.delegate = delegate
            authorizationController.presentationContextProvider = delegate
            authorizationController.performRequests()
            objc_setAssociatedObject(
                authorizationController, "delegate", delegate, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }

        guard
            let appleIDCredential = result.credential as? ASAuthorizationAppleIDCredential,
            let identityToken = appleIDCredential.identityToken,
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
            if status != errSecSuccess {
                fatalError(
                    "Unable to generate nonce. SecRandomCopyBytes failed."
                )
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
                let delegate = AppleSignInDelegate(continuation: continuation)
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
            return true
        } catch {
            errorMessage = error.localizedDescription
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
                    print("🔵 [AppleSignIn] Firebase uid: \(FirebaseAuthService.shared.currentUser?.uid ?? "nil")")
                    self.getAuthUser(forceRefresh: true) {
                        print("🟢 [AppleSignIn] getAuthUser SUCCESS")
                        self.isLoading = false
                        SessionManager.shared.completeSignupFlow()
                        onSuccess()
                    } onError: { errorMsg in
                        print("🔴 [AppleSignIn] getAuthUser FAILED: \(errorMsg)")
                        self.isLoading = false

                        if let user = FirebaseAuthService.shared.currentUser,
                            let email = user.email
                        {
                            SessionManager.shared.markEmailAsVerified(
                                email: email
                            )
                            let name = user.displayName ?? ""
                            onNewUser(email, name)
                        } else {
                            onError(
                                "Apple Sign In failed: No user details found."
                            )
                        }
                    }
                }
            } else {
                await MainActor.run {
                    self.isLoading = false
                    SessionManager.shared.refresh()
                    onError(self.errorMessage ?? "Unknown error")
                }
            }
        }
    }

    //MARK: Update Auth User
    func updateAuthUser(avatarUrl: String, onSuccess: (() -> Void)? = nil) {
        updateAuthUserLoading = true
        updateAuthUserError = nil

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.updateAuthUserError = "User not logged in."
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
