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

    private let userVM = UserViewModel()
    private let realTimeVM = RealTimeViewModel()
    private let storeItemsVM = StoreItemsViewModel()
    private let friendsVM = FriendsViewModel()
    private let walletVM = WalletViewModel()
    private let binanceVM = BinanceViewModel()
    private let orderVM = OrderViewModel()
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
        SessionManager.shared.start()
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
                    if self.isInInitialSignupFlow {
                        break
                    }

                    self.startAuthFlowWithStoryPages()
                case .needsEmailVerify(let email):
                    // Email verification gerekiyor
                    self.isInInitialSignupFlow = false
                    self.startAuthFlowWithVerifyEmail(email: email)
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

    private func startPrefetchingData() {
        Task {

            await withTaskGroup(of: Void.self) { group in
                group.addTask {
                    await self.caravanVM.getCurrentCaravanRotation()
                }
                group.addTask { await self.caravanTopupsVM.load() }
                group.addTask {
                    await self.storeItemsVM.loadFirstPage(forceRefresh: true)
                }
                group.addTask { await self.authVM.getAuthUser() }
                group.addTask { await self.signalVM.getCurrentSignal() }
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

    private func startAuthFlowWithStoryPages() {
        let router = AuthFlowRouter()
        router.onSignedIn = {}

        // Firebase user'dan bilgileri al
        if let firebaseUser = Auth.auth().currentUser {
            router.createEmail = firebaseUser.email ?? ""
            router.createName = firebaseUser.displayName ?? ""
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
            completion: { _ in
                DispatchQueue.main.async {
                    router.pushStoryPages()
                }
            }
        )
    }

    private func startAuthFlowWithVerifyEmail(email: String) {
        let router = AuthFlowRouter()
        //        router.onSignedIn = { [weak self] in
        //            self?.startMainFlow()
        //        }

        // Email verification bilgilerini set et
        router.verifyEmail = email
        router.createEmail = email
        router.confirmType = "signup"

        // Firebase user'dan name'i al
        if let firebaseUser = Auth.auth().currentUser {
            router.createName = firebaseUser.displayName ?? ""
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
            completion: { _ in
                DispatchQueue.main.async {
                    router.pushVerifyEmail()
                }
            }
        )
    }

    private func startAuthFlow() {
        let router = AuthFlowRouter()
        router.onSignedIn = {}

        router.onSignupStarted = { [weak self] in
            self?.isInInitialSignupFlow = true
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
            .environmentObject(walletVM)
            .environmentObject(binanceVM)
            .environmentObject(orderVM)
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
