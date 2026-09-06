import Combine
import FirebaseAuth
import Foundation

/// Uygulama genelinde auth durumunu yöneten tek yer
final class SessionManager: ObservableObject {
    /// Dalga 7 (sentez P1.3) — backend kontrolü tek-uçuşlu: yeni atama
    /// öncekini otomatik cancel eder. Eski dosya-scope global Set sınırsız
    /// büyüyordu ve timeout sonrası subscription'lar yaşamaya devam ediyordu.
    private var backendCheckCancellable: AnyCancellable?
    /// Tek-uçuşluluğun ZAMANLAYICI tarafı. `backendCheckCancellable` yalnız
    /// subscription'ı iptal ediyordu; iptal edilen kontrolün 8sn'lik timeout
    /// zamanlayıcısı yaşamaya devam edip GÜNCEL kararı `.unreachable` ile
    /// eziyordu (soğuk açılışta `start()` + auth-listener iki kontrol başlatır,
    /// birincisi hep iptal edilir). Kullanıcıyı 8sn sonra akışından koparan
    /// sessiz yol buydu.
    private var backendCheckGeneration: Int = 0
    static let shared = SessionManager()

    enum Phase: Equatable {
        case loading  // app açılışı / dinleyici kuruluyor
        case signedOut  // kullanıcı yok
        case signingUp  // signup flow'u devam ediyor
        case needsEmailVerify(email: String)  // kullanıcı var ama email doğrulanmamış
        case signedIn(user: User)  // kullanıcı var ve doğrulanmış
    }

    @Published private(set) var phase: Phase = .loading

    /// 2026-08-05 yetim-hesap kurtarma — `checkBackendUser`'ın EN SON verdiği
    /// karar. Phase makinesinin parçası DEĞİL, yalnız gözlem penceresi:
    /// `.incomplete` ve `.notFound` ikisi de `phase = .signingUp` ürettiği için
    /// AppCoordinator "kayıt hiç yok" ile "kayıt var, username eksik" arasını
    /// phase'e bakarak ayıramıyordu. Yazan tek yer `completeOnce`.
    private(set) var lastBackendUserStatus: BackendUserStatus?

    private var authHandle: AuthStateDidChangeListenerHandle?
    private var isStarted = false

    /// E-posta doğrulaması zorunlu mu? — **GEREK-1283: ASLA kapatılamaz.**
    ///
    /// 🔴 BU SATIR `var`DI VE YORUMU KENDİ KURALIYLA ÇELİŞİYORDU (2026-08-25):
    /// bir satır *"doğrulama istemiyorum dersen bunu false yapabilirsin"* diye
    /// DAVET ediyor, bir sonraki satır *"ASLA false yapılmaz"* diyordu. Aynı
    /// yorumda hem izin hem yasak. Ölçüldü: depoda buna atama yapan HİÇBİR yer
    /// yok (tek okuma `:333`), yani `var` olmasının bir gerekçesi de yoktu.
    ///
    /// `let` YAPILDI — kural artık DERLEYİCİ tarafından çivili: kapatmak için
    /// bu satırı değiştirmek gerekir, ve o değişiklik `email_dogrulama_kilidi_guard`
    /// tarafından KIRMIZI yakar. Yasağı yorumdan yapıya taşımak, bu deponun
    /// kayıtlı dersidir ([[feedback_hatirlamak_mekanizma_degil]]).
    ///
    /// NEDEN ASLA (MİSAFİR tasarımı §3.1): `false`, kapıyı TÜM e-postalı
    /// kullanıcılar için atlar ve ödül-sömürü kapısını sonuna kadar açar —
    /// doğrulanmamış e-postayla sınırsız hesap, sınırsız ilk-kullanıcı ödülü.
    let requiresEmailVerification: Bool = true

    /// MİSAFİR S6 — bağlama kilidi (§1 Adım 7): linkWithCredential anında
    /// Firebase bayrağı hâlâ false'tur; araya giren herhangi bir evaluate
    /// `.needsEmailVerify` üretir → AppCoordinator startAuthFlow → oyuncu
    /// oyunun ORTASINDA AuthOptions'a fırlar. `.signingUp` erken dönüşünün
    /// aynı sınıf koruması: bağlama sürerken auth-state gürültüsü yutulur.
    private var isLinking = false

    func beginLinking() { isLinking = true }

    func endLinking() {
        isLinking = false
        refresh()
    }

    /// MİSAFİR S6 — yetim-misafir kurtarma bütçesi (açılış başına): bootstrap
    /// başarılı görünüp satır yine bulunamazsa sonsuz deneme döngüsü olmasın.
    private var guestRecoveryAttempts = 0

    private var repairSink: AnyCancellable?

    private init() {
        // ÖZ-ONARIM kancası: oturum İLK kez .signedIn olduğunda yarım-bağlanma
        // işareti varsa tek-atış onarım denenir (GuestSession içi guard'lar
        // gereksiz çağrıyı sıfır maliyetle düşürür).
        repairSink = $phase
            .compactMap { phase -> Bool? in
                if case .signedIn = phase { return true }
                return nil
            }
            .first()
            .sink { _ in
                Task { await GuestSession.shared.attemptPendingLinkRepair() }
            }
    }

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
        // 🔴 ÇIKIŞ, OYUNCUYA SESLENMEYİ DE BİTİRİR (2026-08-21).
        //
        // Eski hâl dört satırdı ve hiçbiri bildirimlere dokunmuyordu:
        //  · yerel hatırlatıcılar zamanlanmış kalıyordu → ÇIKMIŞ oyuncuya
        //    "streak'ini koru" bildirimi gidiyordu (`cancel()`in tek çağıranı
        //    ayarlar ekranıydı),
        //  · sunucu cihaz token'ı `enabled: true` kalıyordu → push gidiyordu.
        // Prod'da 12 cihaz kayıtlı (hepsi iOS, bugün güncellenmiş).
        //
        // SIRA ÖNEMLİ: ikisi de `Auth.signOut()`tan ÖNCE. Yerel iptal ağ
        // gerektirmez ve kesindir; sunucu iptali `Authorization` başlığı için
        // hâlâ geçerli bir token ister.
        LFAStreakReminderScheduler.cancel()
        DailyReturnReminderScheduler.cancel()
        NotificationsDevicesViewModel.cikistaCihazIptalEtBestEffort()

        do { try Auth.auth().signOut() } catch {
            // sign out failed silently
        }
        // Bayat karar taşınmasın: yeni oturumun kendi kararı olacak.
        lastBackendUserStatus = nil
        // addStateDidChangeListener zaten phase'i güncelleyecek
        phase = .signedOut
        RealTimeCenter.shared.disconnect()
    }

    /// Doğrulama e-postası gönder.
    ///
    /// 🔴 KARA DELİK KAPATILDI (2026-08-21). Gövde şuydu:
    ///     `Auth.auth().currentUser?.sendEmailVerification(completion: completion)`
    /// Optional chaining yüzünden `currentUser` NIL ise `completion` **hiç
    /// çağrılmıyordu** — çağıran taraf sonsuza dek bekler. Bu fonksiyonun
    /// bugüne dek ÇAĞIRANI YOKTU, yani kilit hiç görülmemişti; [85]/[109]
    /// ile ilk çağıran doğduğunda "gönderiliyor" göstergesi kalıcı olarak
    /// dönerdi. Aynı sınıfın kardeşi `FirebaseAuth.fetchIDToken` başlığında
    /// zaten yazılı ("KARA DELİK", denetim bulgusu 2026-08-05).
    func sendEmailVerification(completion: ((Error?) -> Void)? = nil) {
        guard let user = Auth.auth().currentUser else {
            completion?(NSError(
                domain: "SessionManager",
                code: 401,
                userInfo: [NSLocalizedDescriptionKey: "You need to be signed in."]
            ))
            return
        }
        user.sendEmailVerification(completion: completion)
    }

    /// SessionManager durumunu yenile (VerifyEmail'den çağrılır)
    func refreshAuth() {
        refresh()
    }

    /// Signup flow başladığında çağrılır
    func startSignupFlow() {
        // Yeni bir kayıt denemesi başlıyor — önceki backend kararı geçersiz.
        // (Bayat `.notFound` yüzünden kurtarma yolunun yanlışlıkla açılmaması
        // için; OAuth signup'ı bu fonksiyonu oturum AÇILMADAN önce çağırır.)
        lastBackendUserStatus = nil
        phase = .signingUp
    }

    /// Kayıt denemesi TAMAMLANMADAN bırakıldığında çağrılır (OAuth sheet'ini
    /// kapatmak, sağlayıcı hatası, iptal).
    ///
    /// SESSİZ KİLİT (denetim bulgusu 2026-08-05): `startSignupFlow()` OAuth
    /// sheet'i AÇILMADAN çağrılıyor ve iptal dalı yalnız `refresh()` diyordu.
    /// Ama `evaluate` ilk satırda `if case .signingUp = phase { return }` ile
    /// erken dönüyor — yani faz SONSUZA KADAR `.signingUp` kalıyordu. Sonuç:
    /// kullanıcı vazgeçip e-posta/parola ile giriş yapsa Firebase kabul
    /// ediyor ama navigasyonun tamamı faza bağlı olduğu için EKRANDA HİÇBİR
    /// ŞEY OLMUYOR. Tek çıkış uygulamayı öldürmekti.
    func abortSignupFlow() {
        lastBackendUserStatus = nil
        // Kapıyı aç: `.signingUp` erken dönüşü kalksın, sonra gerçek duruma bak.
        phase = .signedOut
        evaluate(user: Auth.auth().currentUser)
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
        // MİSAFİR S6 — bağlama sürerken auth-state gürültüsü yutulur
        // (`.signingUp` erken dönüşüyle aynı sınıf koruma; §1 Adım 7).
        if isLinking {
            return
        }
        // Signup flow devam ediyorsa auth state değişikliklerini ignore et
        if case .signingUp = phase {
//            print("⚠️ Phase is .signingUp, ignoring auth state change")
            return
        }

        guard let user = user else {
            phase = .signedOut
            return
        }

        // 20.33 — CİHAZDAKİ HESAP SINIRI. Buraya konur çünkü `evaluate` auth
        // durumunun TEK hunisi ve üstündeki iki kapı (`isLinking`, `.signingUp`)
        // bağlama/kayıt gürültüsünü zaten yutuyor: misafir→hesap bağlama uid'i
        // KORUDUĞU için bağlanan misafirin ilerlemesi silinmez. Çıkışta DEĞİL,
        // uid DEĞİŞİNCE siler — kendi hesabına dönen oyuncu rekorunu bulur.
        if HesapKapsami.hesapDegistiyseTemizle(uid: user.uid) > 0 {
            // Hesap DEĞİŞTİ: rekor tohumlaması yeniden koşmalı, yoksa yeni
            // hesap öncekinin çektiği değerlerle kalırdı (20.46 × 20.33).
            RekorDefteri.sifirla()
        }
        // 20.46 — tüm-zamanlar rekoru SUNUCUDAN tohumlanır (`max(yerel, sunucu)`).
        // Yeni cihazda rekor GELİR; 20.46 öncesi kazanılmış yerel rekor bir kez
        // sunucuya TAŞINIR. Hiçbir dalda yerel değer küçülmez.
        RekorDefteri.esitle(uid: user.uid)

        // ÖNEMLİ: isEmailVerified değeri sık sık stale olur.
        // Bu yüzden oturum değiştiğinde veya kullanıcı Verify ekranından döndüğünde reload et.
        let finish: (User) -> Void = { [weak self] u in
            guard let self else { return }
            // MİSAFİR S6 — ANONİM DAL (§3.1): e-posta kapısı ATLANIR, çünkü
            // anonim oturumda e-posta YOKTUR — eski akış `email=""` +
            // `isEmailVerified=false` ile `.needsEmailVerify("")` üretiyor ve
            // misafir checkBackendUser'a hiç ulaşamıyordu. E-posta kapısının
            // kendisi (requiresEmailVerification) TÜM e-postalı kullanıcılar
            // için AYNEN yürürlükte.
            if u.isAnonymous {
                self.checkBackendUser(uid: u.uid) { status in
                    switch status {
                    case .complete:
                        self.phase = .signedIn(user: u)
                    case .incomplete, .notFound:
                        // Yetim-misafir (§3.4): AuthOptions'a ATILMAZ —
                        // "Register" oradaki createUser anonim oturumun yerine
                        // YENİ uid koyar ve ilerleme yetim kalır. Bootstrap
                        // yeniden denenir.
                        self.recoverOrphanGuest(user: u)
                    case .unreachable:
                        // Degraded açılış YALNIZ bootstrap'ı bir kez
                        // tamamlamış misafire açılır; işaret yoksa sunucu
                        // satırı hiç doğmamış olabilir — degraded içeri almak
                        // her isteği 403'e çarpan bir oyuncu üretir (§3.1).
                        if GuestSession.hasCompletedBootstrapMarker {
                            self.phase = .signedIn(user: u)
                        } else {
                            self.phase = .signedOut
                        }
                    }
                }
                return
            }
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

        // SESSİZ ASILMA (denetim bulgusu 2026-08-05): `reload` yavaş ya da
        // yarı-kopuk şebekede Firebase'in KENDİ ~60sn timeout'una kadar
        // dönmüyor. Dönene kadar `finish()` çağrılmıyor, yani `phase`
        // `.loading` kalıyor ve AppCoordinator splash'ta bekliyor — mevcut
        // oturumla soğuk açılışta kullanıcı bir dakikaya varan siyah/splash
        // ekranı görüyordu. `checkBackendUser`'da ZATEN olan 8sn'lik tek-atış
        // zamanlayıcı deseninin aynısı buraya da uygulandı: süre dolarsa
        // CACHED user ile devam edilir. Bu güvenli, çünkü `reload`ın tek işi
        // `isEmailVerified` tazeliğiydi; bayat değer bir sonraki `refresh()`
        // çağrısında zaten düzelir. Phase enum'u ve `evaluate` switch'i
        // DEĞİŞMEDİ (sözleşme korundu).
        var didSettleReload = false
        // Yalnız main'de okunur/yazılır — Firebase callback'i ile zamanlayıcı
        // arasında yarış olmasın.
        func settleReload(_ action: @escaping () -> Void) {
            DispatchQueue.main.async {
                guard !didSettleReload else { return }
                didSettleReload = true
                action()
            }
        }

        /// Bu değerlendirme HÂLÂ geçerli mi? Zamanlayıcı ya da geç gelen
        /// `reload` cevabı, arada çıkış yapmış / hesap değiştirmiş kullanıcının
        /// güncel durumunu EZMEMELİ (`checkBackendUser`'daki `generation`
        /// guard'ının aynı amaçlı, uid tabanlı karşılığı).
        func isStillCurrent() -> Bool {
            Auth.auth().currentUser?.uid == user.uid
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 8.0) {
            guard isStillCurrent() else { return }
            settleReload { finish(user) }
        }

        // 2026-07-31 oturum-koruma fix — reload HERHANGİ bir hatada signOut
        // ediyordu; soğuk açılışta ağ stack'i hazır değilken gelen GEÇİCİ
        // network hatası bile oturumu kalıcı yakıyordu (sim'lerde ve cihazda
        // rastgele logout'un kök nedeni). signOut yalnız oturumun GERÇEKTEN
        // geçersiz olduğu hatalarda; geçici hatada cached user ile devam
        // (splash-fix'in degraded-açılış felsefesiyle aynı).
        user.reload { error in
            if let error, Self.isTerminalAuthError(error) {
                // Oturumun GERÇEKTEN geçersiz olduğu cevap, 8sn'lik kapı
                // kapandıktan sonra gelse bile UYGULANIR — `checkBackendUser`
                // içindeki "geç gelen gerçek cevap kararı düzeltir" deseninin
                // aynısı. Aksi hâlde token'ı ölmüş kullanıcı, her isteği
                // başarısız olan sahte bir "signed in" durumunda kalırdı.
                DispatchQueue.main.async {
                    guard isStillCurrent() else { return }
                    didSettleReload = true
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
                }
                return
            }
            // Hata yok ya da GEÇİCİ hata → her iki durumda cached user ile
            // devam (davranış aynı, yalnız tek-atış kapısından geçiyor).
            settleReload {
                guard isStillCurrent() else { return }
                finish(user)
            }
        }
    }

    /// MİSAFİR S6 — yetim-misafir kurtarması (§3.4): anonim oturum var ama
    /// backend satırı yok. Kayıt hunisine YÖNLENDİRİLMEZ; bootstrap saklanan
    /// doğum tarihiyle yeniden denenir (uç idempotent — B7). Açılış başına
    /// 2 deneme; sonrası .signedOut → oyuncu GuestEntry'den elle dener.
    private func recoverOrphanGuest(user: User) {
        // B6 — silinen hesap kendiliğinden DİRİLMEZ: silme akışı bu bayrağı
        // kurar ve o açılış boyunca otomatik yaratım bastırılır.
        guard !GuestSession.isAutoRecoverySuppressed,
              let birthDate = GuestSession.storedBirthDate,
              guestRecoveryAttempts < 2
        else {
            phase = .signedOut
            return
        }
        guestRecoveryAttempts += 1
        Task { @MainActor in
            do {
                try await GuestSession.shared.bootstrap(birthDate: birthDate)
                self.refresh()
            } catch GuestSessionError.alreadyInFlight {
                // Eş zamanlı meşru bootstrap sürüyor — faz kararı ona kalır.
            } catch {
                self.phase = .signedOut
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
        let completeOnce: (BackendUserStatus) -> Void = { [weak self] status in
            DispatchQueue.main.async {
                if didComplete {
                    if status != .unreachable {
                        self?.lastBackendUserStatus = status
                        completion(status)
                    }
                    return
                }
                didComplete = true
                self?.lastBackendUserStatus = status
                completion(status)
            }
        }
        backendCheckGeneration += 1
        let generation = backendCheckGeneration
        DispatchQueue.main.asyncAfter(deadline: .now() + 8.0) { [weak self] in
            // Bu kontrol daha yenisiyle DEĞİŞTİRİLDİYSE zamanlayıcı da susar.
            guard self?.backendCheckGeneration == generation else { return }
            completeOnce(.unreachable)
        }

        backendCheckCancellable = FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                AuthService.shared.getAuthUser(userId: uid, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .sink { result in
                if case .failure(let error) = result {
                    // Ağ/sunucu hatası "kullanıcı yok" DEĞİLDİR — outage'da
                    // signed-in kullanıcıyı signup'a düşürmek yanlış akıştı.
                    // AMA backend AÇIKÇA "bu uid'nin kaydı yok" diyorsa bu
                    // ulaşılamama değil, YETİM hesaptır: `.notFound` ile ayrılır
                    // ki AppCoordinator kurtarma yolunu açabilsin.
                    completeOnce(
                        Self.isMissingBackendRecord(error)
                            ? .notFound : .unreachable
                    )
                }
            } receiveValue: { response in
                let user = response.data
                // KALICI KİLİT (denetim bulgusu 2026-08-05): eşik 6'ydı, ama
                // SUNUCUNUN kuralı 3 (`user.schema.ts` username min(3)). Yani
                // 3-5 karakterlik geçerli bir kullanıcı adına sahip herkes
                // her açılışta `.incomplete` → `.signingUp` → kayıt ekranı
                // görüyordu; kayıt olmayı denerse "email already in use"
                // alıyordu. Kendi hesabına BİR DAHA ASLA giremiyordu — üstelik
                // `.incomplete` kurtarma yolundan da BİLEREK dışlanmış.
                // Uygulamanın ürün tercihi (yeni isimlerde 6) girişi kesemez;
                // istemci sunucudan DAHA KATI olamaz.
                let serverMinimumUsernameLength = 3
                if user.username.count < serverMinimumUsernameLength {
                    completeOnce(.incomplete)
                } else {
                    completeOnce(.complete)  // Backend'de user var
                }

            }
    }

    /// Backend "bu uid'nin kaydı YOK" mu diyor? (yetim hesabın imzası)
    ///
    /// GET /users/:uid iki farklı şekilde reddeder:
    ///   • 404 — `getUser` kaydı bulamadı (`user.service.ts` → HttpError(404)).
    ///   • 403 — `authenticator` Firebase token'ını doğrular, ama `userRole`
    ///     tablosu boş olduğu için `requirePermission('user/READ', ['USER'])`
    ///     düşer (`permission.service.ts` → HttpError(403,'Forbidden')). Kaydı
    ///     hiç oluşmamış kullanıcının GERÇEKTE aldığı cevap budur.
    /// ACCOUNT_SUSPENDED 403'ü KAPSAM DIŞI: o kullanıcının kaydı VAR, askıya
    /// alınmış — "profilini tamamla" demek yalan olurdu.
    /// Network/timeout/5xx buraya HİÇ girmez → 2026-07-19 degraded-açılış
    /// davranışı (sunucu kesintisinde oyunu açma) aynen korunur.
    private static func isMissingBackendRecord(_ error: Error) -> Bool {
        guard let api = error as? APIError,
            case .server(let status, let message) = api
        else { return false }
        if status == 404 { return true }
        guard status == 403 else { return false }
        return !(message ?? "").contains("ACCOUNT_SUSPENDED")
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

