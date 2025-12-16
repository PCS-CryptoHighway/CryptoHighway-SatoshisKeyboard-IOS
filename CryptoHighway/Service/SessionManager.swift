import Combine
import FirebaseAuth
import Foundation

/// Uygulama genelinde auth durumunu yöneten tek yer
final class SessionManager: ObservableObject {
    static let shared = SessionManager()

    enum Phase: Equatable {
        case loading  // app açılışı / dinleyici kuruluyor
        case signedOut  // kullanıcı yok
        case signingUp  // signup flow'u devam ediyor
        case needsEmailVerify(email: String)  // kullanıcı var ama email doğrulanmamış
        case signedIn(user: User)  // kullanıcı var ve doğrulanmış
    }

    @Published private(set) var phase: Phase = .loading

    private var authHandle: AuthStateDidChangeListenerHandle?
    private var isStarted = false

    /// E-posta doğrulaması zorunlu mu?
    /// Eğer “doğrulama istemiyorum” dersen bunu false yapabilirsin.
    var requiresEmailVerification: Bool = true

    private init() {}

    /// AppCoordinator.start() içinde bir kez çağır:
    func start() {
        guard !isStarted else { return }
        isStarted = true

        // İlk durum
        phase = .loading

        // Firebase auth değişimlerini dinle
        authHandle = Auth.auth().addStateDidChangeListener {
            [weak self] _, user in
            self?.evaluate(user: user)
        }

        // Uygulama açılışında da bir kez değerlendir
        evaluate(user: Auth.auth().currentUser)
    }

    deinit {
        if let h = authHandle {
            Auth.auth().removeStateDidChangeListener(h)
        }
    }

    /// Kullanıcıyı yeniden değerlendir (özellikle emailVerified güncelliği için)
    func refresh() {
        evaluate(user: Auth.auth().currentUser, forceReload: true)
    }

    /// Oturum kapat
    func signOut() {
        do { try Auth.auth().signOut() } catch {
            print("Sign out failed:", error)
        }
        // addStateDidChangeListener zaten phase'i güncelleyecek
        phase = .signedOut
        RealTimeCenter.shared.disconnect()
    }

    /// Doğrulama e-postası gönder (opsiyonel yardımcı)
    func sendEmailVerification(completion: ((Error?) -> Void)? = nil) {
        Auth.auth().currentUser?.sendEmailVerification(completion: completion)
    }

    /// SessionManager durumunu yenile (VerifyEmail'den çağrılır)
    func refreshAuth() {
        refresh()
    }

    /// Signup flow başladığında çağrılır
    func startSignupFlow() {
        phase = .signingUp
    }

    /// Signup flow tamamlandığında çağrılır
    func completeSignupFlow() {
        guard let user = Auth.auth().currentUser else { return }
        
        checkBackendUser(uid: user.uid) { [weak self] status in
            guard let self = self else { return }
            DispatchQueue.main.async {
                switch status {
                case .complete:
                    self.phase = .signedIn(user: user)
                case .incomplete, .notFound:
                    print("⚠️ Signup completed but backend user check failed: \(status)")
                    self.phase = .signingUp
                }
            }
        }
        // Normal evaluation'a geri dön
        evaluate(user: Auth.auth().currentUser)
    }

    /// Custom backend verification tamamlandığında çağrılır
    func markEmailAsVerified(email: String) {
        // Local verification store'a kaydet
        let status = VerificationStatus(
            email: email.lowercased(),
            verified: true,
            timestamp: Date()
        )
        VerificationStore.shared.save(status)

        // Firebase kullanıcısı varsa durumu yenile
        if let user = Auth.auth().currentUser,
            user.email?.lowercased() == email.lowercased()
        {
            refresh()
        }
    }

    /// Kullanıcının email doğrulama durumunu kontrol et (hem Firebase hem custom backend)
    func isEmailVerified(for email: String) -> Bool {
        // Önce local store'dan kontrol et
        if let status = VerificationStore.shared.load(
            email: email.lowercased()
        ), status.verified {
            return true
        }

        // Firebase kullanıcısından kontrol et
        if let user = Auth.auth().currentUser,
            user.email?.lowercased() == email.lowercased()
        {
            return user.isEmailVerified
        }

        return false
    }

    // MARK: - Token Management

    /// Firebase ID Token'ını almak için kolaylık fonksiyonu
    func getAccessToken() -> Future<String, Error> {
        return FirebaseAuthService.shared.getTokenAsync()
    }

    /// Bearer token ile API çağrısı yapmak için kullanılabilir (Combine ile)
    var accessTokenPublisher: AnyPublisher<String, Error> {
        FirebaseAuthService.shared.getTokenAsync().eraseToAnyPublisher()
    }

    // MARK: - Core
    private func evaluate(user: User?, forceReload: Bool = false) {
        // Signup flow devam ediyorsa auth state değişikliklerini ignore et
        if case .signingUp = phase {
//            print("⚠️ Phase is .signingUp, ignoring auth state change")
            return
        }

        guard let user = user else {
            phase = .signedOut
            return
        }

        // ÖNEMLİ: isEmailVerified değeri sık sık stale olur.
        // Bu yüzden oturum değiştiğinde veya kullanıcı Verify ekranından döndüğünde reload et.
        let finish: (User) -> Void = { [weak self] u in
            guard let self else { return }
            if self.requiresEmailVerification {
                let email = u.email ?? ""

//                print("📧 Email: \(email)")
//                print("📧 Firebase emailVerified: \(u.isEmailVerified)")
//                print(
//                    "📧 Local verification: \(self.isEmailVerified(for: email))"
//                )
                // Hem Firebase hem custom backend verification kontrol et
                if u.isEmailVerified && self.isEmailVerified(for: email) {
//                    print("✅ Email is verified, checking backend user...")
                    self.checkBackendUser(uid: u.uid) { status in
//                        print("👤 Backend user status: \(status)")
                        switch status {
                        case .complete:
                            self.phase = .signedIn(user: u)
                        case .incomplete, .notFound:
                            self.phase = .signingUp
                        }
                    }
                } else {
//                    print(
//                        "❌ Email NOT verified, setting phase to needsEmailVerify"
//                    )
                    self.phase = .needsEmailVerify(email: email)
                }
            } else {
                self.phase = .signedIn(user: u)
            }
        }

        if forceReload {
            user.reload { error in
                if let error = error {
                    print("User reload failed:", error)
                    // reload başarısızsa en azından mevcut bilgiyle karar ver
                    do {
                        try Auth.auth().signOut()
                        if let email = user.email {
                            VerificationStore.shared.remove(email: email)
                        }
                    } catch {
                        print("Sign out failed:", error)
                    }
                    self.phase = .signedOut
                    RealTimeCenter.shared.disconnect()
                } else {
                    finish(user)
                }
            }
        } else {
            // İlk değerlendirmede de çoğu zaman reload etmek güvenli bir varsayımdır
            // çünkü kullanıcı emaili az önce doğrulamış olabilir.
            user.reload { error in
                if let error = error {
                    print("User reload failed:", error)
                    // reload başarısızsa en azından mevcut bilgiyle karar ver
                    do {
                        try Auth.auth().signOut()
                        if let email = user.email {
                            VerificationStore.shared.remove(email: email)
                        }
                    } catch {
                        print("Force sign out failed:", error)
                    }
                    self.phase = .signedOut
                    RealTimeCenter.shared.disconnect()
                } else {
                    finish(user)
                }
            }
        }
    }

    private func checkBackendUser(
        uid: String,
        completion: @escaping (BackendUserStatus) -> Void
    ) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                AuthService.shared.getAuthUser(userId: uid, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .sink { result in
                if case .failure = result {
                    completion(.notFound)  // Backend'de user yok
                }
            } receiveValue: { response in
                let user = response.data
                if user.username.isEmpty || user.username.count < 6 {
                    completion(.incomplete)
                } else {
                    completion(.complete)  // Backend'de user var
                }

            }
            .store(in: &cancellables)
    }

    enum BackendUserStatus {
        case notFound
        case incomplete
        case complete
    }
}

private var cancellables = Set<AnyCancellable>()
