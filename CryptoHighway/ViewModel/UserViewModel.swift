//
//  UserViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.09.2025.
//

import Combine
import FirebaseAuth
import Foundation

@MainActor
final class UserViewModel: ObservableObject {
    @Published var wallet: UserWallet? = nil
    @Published var userItems: [UserItem] = []
    @Published var notificationsItems: [NotificationsData] = []
    @Published var unreadNotificationCount: Int = 0
    @Published var projectedUsd: String = "0"
    @Published var unrealizedPnl: Decimal = 0
    @Published var showReauthAlert: Bool = false
    @Published var reauthError: String? = nil

    public var cancellables = Set<AnyCancellable>()
    
    /// Equity subscription'ın tekrar tekrar eklenmesini önlemek için flag
    private var isListeningToEquity = false

//    init() {
//        startListeningToEquity()
//    }

    func startListeningToEquity() {
        // Zaten dinliyorsak tekrar subscription ekleme
        guard !isListeningToEquity else { return }
        isListeningToEquity = true

        RealTimeCenter.shared.service.equityUpdates
            .throttle(for: .milliseconds(300), scheduler: RunLoop.main, latest: true)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] update in
                guard let self = self else {
                    print("⚠️ UserViewModel deallocate olmuş (self nil).")
                    return
                }

                let projectedValue = update.projected
                let unrealizedPnlValue = update.unrealizedPnl

                if self.unrealizedPnl != unrealizedPnlValue {
                    self.unrealizedPnl = unrealizedPnlValue
                }
               
                // String'e çevirip atıyoruz
                let newProjectedString = NSDecimalNumber(
                    decimal: projectedValue
                ).stringValue
                if self.projectedUsd != newProjectedString {
                                    self.projectedUsd = newProjectedString
                                }
            }
            .store(in: &cancellables)

        RealTimeCenter.shared.subscribeEquity()
    }
    
    func stopListeningToEquity() {
        cancellables.removeAll()
        isListeningToEquity = false
    }

    ///State
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    //MARK: Notifications States
    @Published var isNotificationsLoading: Bool = false
    @Published var notificationsErrorMessage: String? = nil

    //MARK: Delete Auth User States
    @Published var isDeleteAuthUserLoading: Bool = false
    @Published var deleteAuthUserError: String? = nil

    func getUserWallet(
        forceRefresh: Bool = false,
        onSuccess: (() -> Void)? = nil
    ) {
        isLoading = true
        errorMessage = nil

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.errorMessage = "User not logged in"
            self.isLoading = false
            return
        }

        UserRepository.shared.fetchUserWallet(
            userId: userId,
            forceRefresh: forceRefresh
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self = self else { return }
            self.isLoading = false
            if case .failure(let error) = completion {
                let appError = ErrorMapper.toAppError(error)
                self.errorMessage = appError.localizedMessage
            } else {
                onSuccess?()
            }
        } receiveValue: { [weak self] wallet in
            self?.wallet = wallet
        }
        .store(in: &cancellables)

    }

    func getUserItems(itemId: String? = nil, forceRefresh: Bool = false) {
        isLoading = true
        errorMessage = nil

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.errorMessage = "User not logged in"
            self.isLoading = false
            return
        }

        UserRepository.shared.fetchUserItemsFirstPage(
            userId: userId,
            itemId: itemId,
            limit: 20,
            forceRefresh: forceRefresh
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self = self else { return }
            self.isLoading = false
            if case .failure(let error) = completion {
                let appError = ErrorMapper.toAppError(error)
                self.errorMessage = appError.localizedMessage
            }
        } receiveValue: { [weak self] items in
            self?.userItems = items
        }
        .store(in: &cancellables)
    }

    func fetchSingleItem(itemId: String) -> AnyPublisher<UserItem?, Never> {
        return Future<UserItem?, Never> { promise in
            // Repository'deki fonksiyonu kullanıyoruz
            UserRepository.shared.fetchUserItemsFirstPage(
                userId: FirebaseAuthService.shared.currentUser?.uid ?? "",
                itemId: itemId,  // Sadece bu ID'yi istiyoruz
                limit: 1
            )
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure = completion {
                    promise(.success(nil))  // Hata varsa nil dön
                }
            } receiveValue: { items in
                // Dizi tek elemanlı döneceği için ilkini alıyoruz
                promise(.success(items.first))
            }
            .store(in: &self.cancellables)
        }
        .eraseToAnyPublisher()
    }

    //MARK: Notifications

    func getUserNotifications(forceRefresh: Bool = false) {
        isNotificationsLoading = true
        notificationsErrorMessage = nil

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.notificationsErrorMessage = "User not logged in"
            self.isNotificationsLoading = false
            return
        }

        UserRepository.shared.fetchUserNotificationsFirstPage(
            userId: userId,
            limit: 20,
            forceRefresh: forceRefresh
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self = self else { return }
            self.isNotificationsLoading = false
            if case .failure(let error) = completion {
                let appError = ErrorMapper.toAppError(error)
                self.notificationsErrorMessage = appError.localizedMessage
            }
        } receiveValue: { [weak self] items in
            self?.notificationsItems = items
        }
        .store(in: &cancellables)

    }

    func getUnreadNotificationCount() {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            return
        }

        UserRepository.shared.fetchUnreadNotificationCount(userId: userId)
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure(let error) = completion {
                    print("Error fetching unread count: \(error)")
                }
            } receiveValue: { [weak self] count in
                self?.unreadNotificationCount = count
            }
            .store(in: &cancellables)
    }

    func readAllNotifications() {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            return
        }

        UserRepository.shared.readAllUserNotifications(userId: userId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self?.notificationsErrorMessage = appError.localizedMessage
                }
            } receiveValue: { [weak self] success in
                if success {
                    // Tümünü okuduğumuz için sayacı sıfırlıyoruz
                    self?.unreadNotificationCount = 0
                    // Listeyi yenilemek isterseniz:
                    self?.getUserNotifications(forceRefresh: true)
                    self?.getUnreadNotificationCount()
                }
            }
            .store(in: &cancellables)
    }

    func readNotification(id: String) {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            return
        }

        UserRepository.shared.readUserNotification(
            userId: userId,
            notificationId: id
        )
        .receive(on: DispatchQueue.main)
        .sink { completion in
            if case .failure(let error) = completion {
                print("Error reading notification: \(error)")
            }
        } receiveValue: { [weak self] success in
            if success {
                self?.getUnreadNotificationCount()
            }
        }
        .store(in: &cancellables)
    }

    //MARK: Delete Auth User
    func deleteAuthUser(onSuccess: (() -> Void)? = nil) {
        isDeleteAuthUserLoading = true
        deleteAuthUserError = nil

        guard let id = FirebaseAuthService.shared.currentUser?.uid else {
            return
        }

        // 1. Backend'den silmeyi dene
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                UserService.shared.deleteAuthUser(id: id, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }

                switch completion {
                case .finished:
                    // Backend silindi, şimdi Firebase'den silelim
                    self.deleteFirebaseAccount(onSuccess: onSuccess)
                case .failure(let error):
                    self.isDeleteAuthUserLoading = false
                    self.deleteAuthUserError =
                        ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { _ in
            }
            .store(in: &cancellables)
    }

    // Yardımcı Fonksiyon: Firebase Silme
    private func deleteFirebaseAccount(onSuccess: (() -> Void)?) {
        FirebaseAuthService.shared.deleteAccount()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }

                switch completion {
                case .finished:
                    self.isDeleteAuthUserLoading = false
                    onSuccess?()

                case .failure(let error):
                    let nsError = error as NSError

                    // KOD 17014: Recent Login Required
                    if nsError.code
                        == AuthErrorCode.requiresRecentLogin.rawValue
                    {
                        self.isDeleteAuthUserLoading = false
                        // Hata vermek yerine Reauth Popup'ını açtırıyoruz
                        self.showReauthAlert = true
                    } else {
                        self.isDeleteAuthUserLoading = false
                        self.deleteAuthUserError =
                            ErrorMapper.toAppError(error).localizedMessage
                    }
                }
            } receiveValue: { _ in
            }
            .store(in: &cancellables)
    }

    // UI'dan Şifre Gelince Çağrılacak Fonksiyon
    func confirmReauthAndDelete(
        password: String,
        onSuccess: (() -> Void)? = nil
    ) {
        isDeleteAuthUserLoading = true
        reauthError = nil

        FirebaseAuthService.shared.reauthenticateAsync(password: password)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }

                switch completion {
                case .finished:
                    // Reauth başarılı! Şimdi tekrar silmeyi deniyoruz.
                    // Backend zaten silinmişti, direkt Firebase'i siliyoruz.
                    self.deleteFirebaseAccount(onSuccess: onSuccess)

                case .failure(let error):
                    self.isDeleteAuthUserLoading = false
                    self.reauthError = "Şifre yanlış veya bir hata oluştu."
                    print(error.localizedDescription)
                }
            } receiveValue: { _ in
            }
            .store(in: &cancellables)
    }

    nonisolated func cancelAllRequests() {
        // cancellables'a doğrudan erişemeyiz, Task kullanmalıyız
        Task { @MainActor [weak self] in
            self?.cancellables.forEach { $0.cancel() }
            self?.cancellables.removeAll()
        }
    }

    // deinit'te artık güvenle çağırabilirsinizww
    deinit {
        cancelAllRequests()
    }
}
