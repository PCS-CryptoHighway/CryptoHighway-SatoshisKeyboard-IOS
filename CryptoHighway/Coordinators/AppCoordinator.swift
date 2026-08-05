import Combine
import FirebaseAuth
import SwiftUI
import UIKit

@MainActor
final class AppCoordinator: Coordinator {
    private var window: UIWindow?
    private var cancellables: Set<AnyCancellable> = []
    private let session = SessionManager.shared

    private var isInInitialSignupFlow = false
    private var isShowingAuthFlow = false

    private let userVM = UserViewModel()
    private let realTimeVM = RealTimeViewModel()
    private let storeItemsVM = StoreItemsViewModel()
    private let friendsVM = FriendsViewModel()
    private let marketVM = MarketViewModel()
    // OrderViewModel now created locally in each view that needs it
    private let signalVM = SignalViewModel()
    private let positionsVM = PositionsViewModel()
    private let favoritesVM = FavoritesViewModel()
    private let symbolSearchVM = SymbolSearchViewModel()
    private let authVM = AuthViewModel()
    private let caravanVM = CaravanViewModel()
    private let caravanTopupsVM = CaravanTopupsViewModel()
    private let leaderBoardVM = LeaderBoardViewModel()
    private let lfaVM = LFAViewModel()
    private let lfaStore = LFAStore()
    private let avatarVM = AvatarViewModel()
    private let appInfoVM = AppInfoViewModel()
    private let itemsVM = ItemsViewModel()
    private let gamesVM = GamesViewModel()
    private let notificationsVM = NotificationsDevicesViewModel()
    private let notificationsPreferencesVM = NotificationsPreferencesViewModel()
    private let marketplaceVM = MarketPlaceViewModel()
    private let pnlStatsVM = PnlStatsViewModel()
    private let tradeVM = TradeViewModel()
    private let disclaimerVM = DisclaimerViewModel()
    // Bağlamsal tutorial (coachmark) — app lifecycle boyunca tek instance,
    // tüm ekranlar paylaşır (per-screen done flag'leri içeride UserDefaults'ta).
    private let tutorialCoordinator = TutorialCoordinator()

    private var isVideoFinished: Bool = false
    private var isDataFetchFinished: Bool = false
    
    /// İnternet kesildiğinde önceki ViewController'ı saklamak için
    private var savedViewController: UIViewController?
    /// MaintenanceView gösterilip gösterilmediğini takip eder
    private var isShowingNoInternet: Bool = false

    init(window: UIWindow?) {
        self.window = window
    }

    func start() {
        // Dil default'unu (cihaz dili/bölgesi → tr/en) ilk render'dan ÖNCE
        // hesaplat — LanguageManager.init app_language anahtarını set eder.
        _ = LanguageManager.shared
        SessionManager.shared.start()
        disclaimerVM.fetchDisclaimer()
        self.observePhaseAndRoute()
        self.observeNetworkStatus()
        // Splash'ı root olarak göster ve ardından mevcut oturum durumuna göre yönlendir
        let splash = SplashVideoView { [weak self] in
            self?.handleVideoFinished()
        }
        let splashHost = UIHostingController(rootView: splash)
        window?.rootViewController = splashHost
        window?.makeKeyAndVisible()
    }

    private func observePhaseAndRoute() {
        SessionManager.shared.$phase
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] phase in
                guard let self = self else { return }
                switch phase {
                case .loading:
                    // splash'ta kal
                    break
                case .signedOut:
                    self.isInInitialSignupFlow = false
                    self.startAuthFlow()
                case .signingUp:
                    // Ekranda AKTİF bir signup var — kullanıcının yazdıklarını
                    // sıfırlamayız (mevcut davranış, aynen korunur).
                    if self.isInInitialSignupFlow { break }

                    // YETİM HESAP KURTARMA (2026-08-05, canlı bug):
                    // Firebase oturumu geçerli + e-posta doğrulanmış, ama
                    // backend'de kayıt YOK. Bu kullanıcıyı AuthOptions'a atmak
                    // kalıcı kilit üretiyordu: "Register" → Firebase "email
                    // already in use", "Sign in" → başarıyla girer ve yine
                    // AuthOptions. Çıkışsız döngü. Doğru hedef baştan kayıt
                    // değil, PROFİL TAMAMLAMA.
                    //
                    // `isShowingAuthFlow` guard'ından ÖNCE duruyor: kilitli
                    // kullanıcı çoğu zaman tam da Sign In ekranındayken bu
                    // phase'e düşüyor ve o guard yüzünden hiçbir şey olmuyordu
                    // ("giriş yaptım, ekran öylece kaldı").
                    if self.isPendingProfileRecovery {
                        self.startAuthFlow(resumeProfile: true)
                        break
                    }

                    if self.isShowingAuthFlow { break }

                    self.startAuthFlow()
                case .needsEmailVerify( _):
                    // Email verification gerekiyor
                    self.isInInitialSignupFlow = false
                    self.startAuthFlow()
                case .signedIn(_):
                    self.isInInitialSignupFlow = false
                    self.startPrefetchingData()
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Network Monitoring
    
    private func observeNetworkStatus() {
        NetworkMonitor.shared.$isConnected
            .dropFirst() // Başlangıçtaki değeri atla, sadece değişimleri dinle
            .removeDuplicates()
            .debounce(for: .milliseconds(500), scheduler: DispatchQueue.main) // Ek güvenlik için debounce
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isConnected in
                guard let self = self else { return }
                if isConnected {
                    // İnternet geri geldi - önceki ekrana dön
                    self.restorePreviousView()
                } else {
                    // İnternet kesildi - MaintenanceView göster
                    self.showNoInternetView()
                }
            }
            .store(in: &cancellables)
    }
    
    private func showNoInternetView() {
        guard !isShowingNoInternet else { return }
        guard let window = window else { return }
        
        // Mevcut ViewController'ı sakla
        savedViewController = window.rootViewController
        isShowingNoInternet = true
        
        let maintenanceView = MaintenanceView(
            title: "No Internet Connection",
            description: "Please check your internet connection and try again."
        )
        .environment(\.locale, LanguageManager.shared.locale)
        
        let hosting = UIHostingController(rootView: maintenanceView)
        
        UIView.transition(
            with: window,
            duration: 0.35,
            options: .transitionCrossDissolve,
            animations: {
                window.rootViewController = hosting
            },
            completion: nil
        )
    }
    
    private func restorePreviousView() {
        guard isShowingNoInternet else { return }
        guard let window = window,
              let savedVC = savedViewController else { return }
        
        isShowingNoInternet = false
        
        UIView.transition(
            with: window,
            duration: 0.35,
            options: .transitionCrossDissolve,
            animations: {
                window.rootViewController = savedVC
            },
            completion: { [weak self] _ in
                self?.savedViewController = nil
            }
        )
    }

    // Plan §60 PASS 5 (2026-04-27) — Pro tab AKTİF (showProTab=true).
    // Cold-boot prefetch storeItems firstPage + currentSignal aktif; Pro tab
    // (CryptoView, Market) açıldığında ilk render'da empty state yerine
    // pre-fetched veri görünür.
    private static let isTradingFeaturesEnabled = true

    private func startPrefetchingData() {
        Task {

            await withTaskGroup(of: Void.self) { group in
                group.addTask {
                    await self.caravanVM.getCurrentCaravanRotation()
                }
                group.addTask { await self.caravanTopupsVM.load() }
                group.addTask { await self.authVM.getAuthUser() }

                if Self.isTradingFeaturesEnabled {
                    group.addTask {
                        await self.storeItemsVM.loadFirstPage(forceRefresh: true)
                    }
                    group.addTask { await self.signalVM.getCurrentSignal() }
                }
            }

            self.handleDataFinished()
        }
    }

    private func handleVideoFinished() {
        isVideoFinished = true
        checkAndNavigate()
    }

    private func handleDataFinished() {
        isDataFetchFinished = true
        checkAndNavigate()
    }

    private func checkAndNavigate() {
        if isVideoFinished && isDataFetchFinished {
            startMainFlow()
        }
    }

    /// Kurtarma YALNIZ gerçekten yetim durumda açılır:
    /// Firebase oturumu var + e-posta doğrulanmış + backend'in son kararı
    /// `.notFound` (kayıt hiç yok) + token'da e-posta var (POST /users
    /// `toCreateCommand` e-postasız 400 döner).
    ///
    /// `.incomplete` (kayıt VAR, username eksik/kısa) BİLEREK kapsam dışı:
    /// o kullanıcı için POST /users "already exists" ile düşer, username'i
    /// güncelleyecek bir uç yok (PUT /users/:id şeması `.strict()` ve username
    /// kabul etmiyor). Onu bu yola sokmak hatayı gizlemek olurdu — davranışı
    /// bugünküyle birebir aynı bırakıldı.
    private var isPendingProfileRecovery: Bool {
        guard session.lastBackendUserStatus == .notFound else { return false }
        guard let user = Auth.auth().currentUser, user.isEmailVerified else {
            return false
        }
        return !(user.email ?? "").isEmpty
    }

    private func startAuthFlow(resumeProfile: Bool = false) {
        isShowingAuthFlow = true
        // CRITICAL FIX: Splash video auth akışına geçince root'tan kaldırılır;
        // bu durumda `AVPlayerItemDidPlayToEndTime` hiç tetiklenmez →
        // `handleVideoFinished()` çağrılmaz → `isVideoFinished` false kalır.
        // Sonuç: yeni kullanıcı signup'ı bitirip `.signedIn` olunca
        // `checkAndNavigate` (isVideoFinished && isDataFetchFinished) ASLA
        // geçmiyor ve oyun "en sonda başlamıyordu". Splash'tan çıktığımıza göre
        // video kapısını burada kapatıyoruz (returning-user cold-start yolu
        // etkilenmez — orada splash tam oynar, startAuthFlow çağrılmaz).
        isVideoFinished = true
        let router = AuthFlowRouter()
        router.onSignedIn = {}

        router.onSignupStarted = { [weak self] in
            self?.isInInitialSignupFlow = true
        }

        if resumeProfile, let user = Auth.auth().currentUser {
            // Firebase hesabı ZATEN var ve e-posta doğrulanmış → e-posta,
            // parola ve doğrulama adımları atlanır. Eksik olan tam olarak
            // backend `POST /users`'ın istedikleri: isim, kullanıcı adı,
            // avatar (+ yaş kapısı). `isOAuthFlow` deseninin anlamı zaten
            // budur: StartView Firebase signUp'ı atlar, doğrudan createAuthUser
            // çağırır. Yeni ekran/uç icat edilmez, mevcut kuyruk kullanılır.
            router.createEmail = user.email ?? ""
            router.createName = user.displayName ?? ""
            router.isOAuthFlow = true
            router.isProfileRecovery = true
            router.path.append(AuthFlowRouter.Screen.createName)
            // Akış ekranda: phase yeniden `.signingUp` üretirse (ör. StartView
            // retry'ı) bu kez sıfırlanmasın.
            isInInitialSignupFlow = true
        }

        let rootView = RootView()
            .environmentObject(router)
            .environment(\.locale, LanguageManager.shared.locale)
            .id(LanguageManager.shared.currentLanguage)
        let hosting = UIHostingController(rootView: rootView)

        guard let window = window else { return }
        UIView.transition(
            with: window,
            duration: 0.35,
            options: .transitionCrossDissolve,
            animations: {
                window.rootViewController = hosting
            },
            completion: nil
        )
    }

    private func startMainFlow() {
        isShowingAuthFlow = false
        // Real-time subscription'ları başlat (bir kere, app lifecycle boyunca)
        realTimeVM.startListening()
        
        let currentLocale = LanguageManager.shared.locale
        let currentLangCode = LanguageManager.shared.currentLanguage

        let router = MainFlowRouter()
        let mainTabView = MainTabView()
            .environmentObject(router)
            .environmentObject(userVM)
            .environmentObject(realTimeVM)
            .environmentObject(storeItemsVM)
            .environmentObject(friendsVM)
            .environmentObject(marketVM)
            .environmentObject(signalVM)
            .environmentObject(positionsVM)
            .environmentObject(favoritesVM)
            .environmentObject(symbolSearchVM)
            .environmentObject(authVM)
            .environmentObject(caravanVM)
            .environmentObject(caravanTopupsVM)
            .environmentObject(leaderBoardVM)
            .environmentObject(lfaVM)
            .environmentObject(lfaStore)
            .environmentObject(avatarVM)
            .environmentObject(appInfoVM)
            .environmentObject(itemsVM)
            .environmentObject(gamesVM)
            .environmentObject(notificationsVM)
            .environmentObject(notificationsPreferencesVM)
            .environmentObject(marketplaceVM)
            .environmentObject(pnlStatsVM)
            .environmentObject(tradeVM)
            .environmentObject(disclaimerVM)
            .environmentObject(tutorialCoordinator)
            .environmentObject(IAPManager.shared)
            .environment(\.locale, currentLocale)
            .id(currentLangCode)
        let hosting = UIHostingController(rootView: mainTabView)

        // MainCoordinator'ı tamamen bypass ediyoruz
        // Çünkü SwiftUI NavigationStack kendi navigation'ını hallediyor
        guard let window = window else { return }

        UIView.transition(
            with: window,
            duration: 0.35,
            options: .transitionCrossDissolve,
            animations: {
                window.rootViewController = hosting  // Direkt hosting controller
            },
            completion: nil
        )
    }
}
