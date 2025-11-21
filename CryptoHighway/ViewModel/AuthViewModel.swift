import Combine
import FirebaseAuth
import Foundation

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

    //MARK: Get Auth User States
    @Published var getAuthUserError: String? = nil
    @Published var isGetAuthUserLoading: Bool = false
    @Published var user: AppUser?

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
        let ns = error as NSError
        if ns.domain == AuthErrorDomain,
            let code = AuthErrorCode(rawValue: ns.code)
        {
            switch code {
            case .invalidEmail:
                return "Please enter a valid email address."
            case .wrongPassword:
                return "Incorrect password. Please try again."
            case .userNotFound:
                return "No account found with this email."
            case .userDisabled:
                return "This account has been disabled."
            case .networkError:
                return "Network error. Check your connection and try again."
            case .tooManyRequests:
                return "Too many attempts. Please try again later."
            case .operationNotAllowed:
                return "Email/password sign-in is not enabled."
            case .invalidCredential:
                return
                    "Your email or password is not correct! Please try again."
            case .emailAlreadyInUse:
                return "This email is already in use"
            case .weakPassword:
                return "Password is too weak. Please use at least 6 characters."
            default:
                return ns.localizedDescription
            }
        }
        return ns.localizedDescription
    }

    var isFormValid: Bool {
        // basit validasyon
        !email.trimmingCharacters(in: .whitespaces).isEmpty
            && password.count >= 6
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

    func signUp(onSuccess: @escaping () -> Void) {
        guard isFormValid else {
            self.errorMessage =
                "Please enter a valid email and at least 6-char password."
            return
        }
        isLoading = true
        errorMessage = nil

        // SessionManager'a signup flow başladığını bildir
        SessionManager.shared.startSignupFlow()

        auth.signUp(email: email, password: password)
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
                    onError?(errorMsg)
                }
            } receiveValue: { [weak self] token in
                guard let self = self else { return }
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
        onSuccess: (() -> Void)? = nil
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
            }
        } receiveValue: { [weak self] user in
            guard let self else { return }
            self.user = user
        }
        .store(in: &cancellables)
    }

}
