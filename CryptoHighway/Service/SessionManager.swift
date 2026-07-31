import Combine
import FirebaseAuth
import Foundation

/// Uygulama genelinde auth durumunu yöneten tek yer
final class SessionManager: ObservableObject {
    /// Dalga 7 (sentez P1.3) — backend kontrolü tek-uçuşlu: yeni atama
    /// öncekini otomatik cancel eder. Eski dosya-scope global Set sınırsız
    /// büyüyordu ve timeout sonrası subscription'lar yaşamaya devam ediyordu.
    private var backendCheckCancellable: AnyCancellable?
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

        #if DEBUG
        // Sim-doğrulama altyapısı (uiProbe'un kardeşi): '-fbCustomToken <tok>'
        // launch-arg'ı Firebase custom-token oturumu kurar. Token'ı backend
        // scripts/mint-sim-token.sh üretir (1 saat geçerli); yalnız Debug
        // build'de derlenir, cihaz/Release davranışına etkisizdir.
        if let ix = ProcessInfo.processInfo.arguments.firstIndex(of: "-fbCustomToken"),
           ProcessInfo.processInfo.arguments.indices.contains(ix + 1) {
            let token = ProcessInfo.processInfo.arguments[ix + 1]
            Auth.auth().signIn(withCustomToken: token) { [weak self] result, _ in
                if let email = result?.user.email {
                    self?.markEmailAsVerified(email: email)
                }
            }
        }
        #endif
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
            // sign out failed silently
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
                    // Signup completed but backend user check failed
                    self.phase = .signingUp
                case .unreachable:
                    // Signup ortasında sunucu kesintisi — signup backend'siz
                    // bitemez; akışta kal (kullanıcı tekrar dener).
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
                        case .unreachable:
                            // 2026-07-19 splash fix — sunucu kesintisi:
                            // geçerli Firebase oturumu olan kullanıcıyı
                            // splash'ta kilitleme / signup'a düşürme.
                            // Oyun degraded açılır; ekranlar kendi hata
                            // durumlarını gösterir, bağlantı gelince akar.
                            self.phase = .signedIn(user: u)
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

        // 2026-07-31 oturum-koruma fix — reload HERHANGİ bir hatada signOut
        // ediyordu; soğuk açılışta ağ stack'i hazır değilken gelen GEÇİCİ
        // network hatası bile oturumu kalıcı yakıyordu (sim'lerde ve cihazda
        // rastgele logout'un kök nedeni). signOut yalnız oturumun GERÇEKTEN
        // geçersiz olduğu hatalarda; geçici hatada cached user ile devam
        // (splash-fix'in degraded-açılış felsefesiyle aynı).
        user.reload { error in
            if let error {
                if Self.isTerminalAuthError(error) {
                    do {
                        try Auth.auth().signOut()
                        if let email = user.email {
                            VerificationStore.shared.remove(email: email)
                        }
                    } catch {
                        // sign out failed silently
                    }
                    self.phase = .signedOut
                    RealTimeCenter.shared.disconnect()
                } else {
                    finish(user)
                }
            } else {
                finish(user)
            }
        }
    }

    /// Oturumun kendisinin geçersiz olduğunu kanıtlayan hatalar — yalnız
    /// bunlar signOut'u hak eder; gerisi (network, internal, quota) geçicidir.
    private static func isTerminalAuthError(_ error: Error) -> Bool {
        let code = (error as NSError).code
        return code == AuthErrorCode.invalidUserToken.rawValue
            || code == AuthErrorCode.userTokenExpired.rawValue
            || code == AuthErrorCode.userNotFound.rawValue
            || code == AuthErrorCode.userDisabled.rawValue
    }

    private func checkBackendUser(
        uid: String,
        completion: @escaping (BackendUserStatus) -> Void
    ) {
        // 2026-07-19 splash fix — sunucu cevap vermezse istek URLSession
        // timeout'una kadar (60s+) askıda kalıyordu → phase .loading →
        // SONSUZ SPLASH. 8s yarış zamanlayıcısı: süre dolarsa .unreachable
        // döner (tek-atış guard'lı), oyun degraded modda açılır.
        // Dalga 7 fix — didComplete YALNIZ main'de okunur/yazılır (Combine
        // sink arka thread'den gelebilir); ayrıca timeout SONRASI gelen
        // GERÇEK cevap kararı düzeltir (geç .complete → no-op teyit; geç
        // .incomplete/.notFound → signup'a yönlendirme). Geç .unreachable
        // (timeout'un kendisi) yok sayılır.
        var didComplete = false
        let completeOnce: (BackendUserStatus) -> Void = { status in
            DispatchQueue.main.async {
                if didComplete {
                    if status != .unreachable { completion(status) }
                    return
                }
                didComplete = true
                completion(status)
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 8.0) {
            completeOnce(.unreachable)
        }

        backendCheckCancellable = FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                AuthService.shared.getAuthUser(userId: uid, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .sink { result in
                if case .failure = result {
                    // Ağ/sunucu hatası "kullanıcı yok" DEĞİLDİR — outage'da
                    // signed-in kullanıcıyı signup'a düşürmek yanlış akıştı.
                    completeOnce(.unreachable)
                }
            } receiveValue: { response in
                let user = response.data
                if user.username.isEmpty || user.username.count < 6 {
                    completeOnce(.incomplete)
                } else {
                    completeOnce(.complete)  // Backend'de user var
                }

            }
    }

    enum BackendUserStatus {
        case notFound
        case incomplete
        case complete
        /// 2026-07-19 splash fix — backend'e ULAŞILAMADI (sunucu kapalı /
        /// timeout). notFound'dan ayrışır: kullanıcı yok DEĞİL, cevap yok.
        case unreachable
    }
}

