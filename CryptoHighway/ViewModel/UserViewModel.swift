//
//  UserViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.09.2025.
//

import Combine
import Foundation

final class UserViewModel: ObservableObject {
    @Published var wallet: UserWallet? = nil
    @Published var userItems: [UserItem] = []
    @Published var notificationsItems: [NotificationsData] = []
    @Published var projectedUsd: String = "0"
    @Published var unrealizedPnl: Decimal = 0

    private var cancellables = Set<AnyCancellable>()

    init() {
        startListeningToEquity()
    }

    func startListeningToEquity() {
        RealTimeCenter.shared.service.equityUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] update in
                let projectedValue = update.projected
                let unrealizedPnlValue = update.unrealizedPnl
                
                
                self?.unrealizedPnl = unrealizedPnlValue
                self?.projectedUsd =
                    NSDecimalNumber(decimal: projectedValue).stringValue
            }
            .store(in: &cancellables)

        RealTimeCenter.shared.subscribeEquity()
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

    func getUserWallet(forceRefresh: Bool = false) {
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
            }
        } receiveValue: { [weak self] wallet in
            self?.wallet = wallet
        }
        .store(in: &cancellables)

    }

    func getUserItems(forceRefresh: Bool = false) {
        isLoading = true
        errorMessage = nil

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.errorMessage = "User not logged in"
            self.isLoading = false
            return
        }

        UserRepository.shared.fetchUserItemsFirstPage(
            userId: userId,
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

    //MARK: Delete Auth User
    func deleteAuthUser(onSuccess: (() -> Void)? = nil) {
        isDeleteAuthUserLoading = true
        deleteAuthUserError = nil

        guard let id = FirebaseAuthService.shared.currentUser?.uid else {
            self.deleteAuthUserError = "User not logged in"
            self.isDeleteAuthUserLoading = false
            return
        }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                UserService.shared.deleteAuthUser(id: id, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                self.isDeleteAuthUserLoading = false
                switch completion {
                case .finished:
                    FirebaseAuthService.shared.deleteAccount()
                        .receive(on: DispatchQueue.main)
                        .sink { [weak self] deleteCompletion in
                            guard let self = self else { return }
                            self.isDeleteAuthUserLoading = false

                            switch deleteCompletion {
                            case .finished:
                                onSuccess?()
                            case .failure(let error):
                                let appError = ErrorMapper.toAppError(error)
                                self.deleteAuthUserError =
                                    appError.localizedMessage
                            }
                        } receiveValue: { _ in
                            // deleteAccount Future<Void, Error> → value kısmı boş
                        }
                        .store(in: &self.cancellables)

                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.deleteAuthUserError = appError.localizedMessage
                }
            } receiveValue: { _ in
                //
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

    // deinit'te artık güvenle çağırabilirsiniz
    deinit {
        cancelAllRequests()
    }
}
