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

    private var isVideoFinished: Bool = false
    private var isDataFetchFinished: Bool = false

    init(window: UIWindow?) {
        self.window = window
    }

    func start() {
        SessionManager.shared.start()
        self.observePhaseAndRoute()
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
        let currentLocale = LanguageManager.shared.locale
        let currentLangCode = LanguageManager.shared.currentLanguage

        let router = MainFlowRouter()
        let mainTabView = MainTabView()
            .environmentObject(router)
            .environmentObject(userVM)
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
