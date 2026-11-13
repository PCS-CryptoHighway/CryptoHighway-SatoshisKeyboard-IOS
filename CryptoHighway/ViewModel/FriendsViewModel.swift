//
//  FriendsViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.10.2025.
//

import Combine
import Foundation

final class FriendsViewModel: ObservableObject {
    @Published var friends: [Friend] = []
    @Published var isLoadingFirstPage = false
    @Published var isLoadingMore = false
    @Published var canLoadMore = true
    @Published var errorMessage: String?

    //Request List
    @Published var requests: [Friend] = []
    @Published var isLoadingRequestFirstPage = false
    @Published var isLoadingRequestMore = false
    @Published var canLoadRequestMore = true
    @Published var requestErrorMessage: String?

    //Accept And Delete States
    @Published var isAccepting = false
    @Published var acceptErrorMessage: String?
    @Published var isRejecting = false
    @Published var rejectErrorMessage: String?

    private var cancellables = Set<AnyCancellable>()
    /// X162: arkadaşlar ve istekler listesinde yalnız EN SON çıkan ilk sayfa isteği
    /// yazar; uçuş sürerken gelen `forceRefresh` (kabul/ret sonrası `refresh`) atılmaz.
    /// Önceden atılıyordu: uçuştaki ESKİ istek listesi az önce kabul edilen isteği
    /// geri getiriyor, yeni arkadaş listede görünmüyordu.
    private var sira = SKYanitSirasi()

    // İlk sayfa
    func loadFirstPage(forceRefresh: Bool = false, limit: Int = 20) {
        guard !isLoadingFirstPage || forceRefresh else { return }
        let n = sira.basla("friends")
        errorMessage = nil
        isLoadingFirstPage = true

        FriendsRepository.shared.fetchFirstPage(
            limit: limit,
            forceRefresh: forceRefresh
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self, self.sira.yazar("friends", n) else { return }
            self.isLoadingFirstPage = false
            if case .failure(let err) = completion {
                let appError = ErrorMapper.toAppError(err)
                self.errorMessage = appError.localizedMessage
            }
        } receiveValue: { [weak self] output in
            guard let self, self.sira.yazar("friends", n) else { return }
            self.friends = output.items
            self.canLoadMore = (output.nextCursor?.isEmpty == false)
        }
        .store(in: &cancellables)
    }

    func loadRequestFirstPage(forceRefresh: Bool = false, limit: Int = 20) {
        guard !isLoadingRequestFirstPage || forceRefresh else { return }
        let n = sira.basla("requests")
        requestErrorMessage = nil
        isLoadingRequestFirstPage = true

        FriendsRepository.shared.fetchFirstRequestsPage(
            limit: limit,
            forceRefresh: forceRefresh
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self, self.sira.yazar("requests", n) else { return }
            self.isLoadingRequestFirstPage = false
            if case .failure(let err) = completion {
                let appError = ErrorMapper.toAppError(err)
                self.requestErrorMessage = appError.localizedMessage
            }
        } receiveValue: { [weak self] output in
            guard let self, self.sira.yazar("requests", n) else { return }
            self.requests = output.items
            self.canLoadRequestMore = (output.nextCursor?.isEmpty == false)
        }
        .store(in: &cancellables)

    }

    // Load more
    func loadMore(limit: Int = 20) {
        guard canLoadMore, !isLoadingMore else { return }
        // X162: bu sayfa hangi ilk sayfanın devamı — arada yeni ilk sayfa çıkarsa yanıt eklenmez.
        let nesil = sira.sonNo("friends")
        errorMessage = nil
        isLoadingMore = true

        FriendsRepository.shared.fetchNextPage(limit: limit)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingMore = false
                guard self.sira.yazar("friends", nesil) else { return }
                if case .failure(let err) = completion {
                    if let repoErr = err
                        as? FriendsRepository.FriendsRepositoryError,
                        case .noMorePages = repoErr
                    {
                        self.canLoadMore = false
                    } else {
                        let appError = ErrorMapper.toAppError(err)
                        self.errorMessage = appError.localizedMessage
                    }
                }
            } receiveValue: { [weak self] output in
                guard let self, self.sira.yazar("friends", nesil) else { return }
                // Repository zaten merge+dedup yaptı; yine de güvenli kalalım:
                self.friends = Self.dedup(self.friends + output.items, by: \.id)
                self.canLoadMore = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }

    func loadRequestsMore(limit: Int = 20) {
        guard canLoadRequestMore, !isLoadingRequestMore else { return }
        // X162: bu sayfa hangi ilk sayfanın devamı — arada yeni ilk sayfa çıkarsa yanıt eklenmez.
        let nesil = sira.sonNo("requests")
        requestErrorMessage = nil
        isLoadingRequestMore = true

        FriendsRepository.shared.fetchNextRequestsPage(limit: limit)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingRequestMore = false
                guard self.sira.yazar("requests", nesil) else { return }
                if case .failure(let err) = completion {
                    if let repoErr = err
                        as? FriendsRepository.FriendsRepositoryError,
                        case .noMorePages = repoErr
                    {
                        self.canLoadRequestMore = false
                    } else {
                        let appError = ErrorMapper.toAppError(err)
                        self.requestErrorMessage = appError.localizedMessage
                    }
                }
            } receiveValue: { [weak self] output in
                guard let self, self.sira.yazar("requests", nesil) else { return }
                self.requests = Self.dedup(
                    self.requests + output.items,
                    by: \.id
                )
                self.canLoadRequestMore = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)

    }

    func acceptRequest(id: String, onSuccess: (() -> Void)? = nil) {
        isAccepting = true
        acceptErrorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                FriendsService.shared.acceptFriendRequest(
                    id: id,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isAccepting = false
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.acceptErrorMessage = appError.localizedMessage
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                let requestId = resp.data.id
                self.requests.removeAll { $0.id == requestId }
                self.refresh()
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    // ─────────────────────────────────────────────────────────────────────
    // İSTEK GÖNDERME — zincirin ilk halkası (2026-08-27)
    //
    // Bu fonksiyon olmadan liste yapısal olarak asla dolamıyordu:
    // gönderen yok → alan yok → liste boş. `FeatureGate` mührü tam olarak
    // bunu yazıyordu ve şimdi kapanıyor.
    // ─────────────────────────────────────────────────────────────────────

    /// Sunucu şu dört durumu AYRI AYRI reddeder ve her biri oyuncuya farklı
    /// bir şey söyler: kullanıcı yok · kendine ekleme · zaten istek var ·
    /// karşı taraf zaten istek göndermiş. Hepsini tek "hata" cümlesine
    /// indirmek, oyuncuyu kendi hatasını göremez bırakır.
    @Published var isSendingRequest = false
    @Published var sendRequestError: String?
    @Published var sendRequestSuccess: Bool = false

    func sendFriendRequest(username: String, onSuccess: (() -> Void)? = nil) {
        let temiz = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !temiz.isEmpty else {
            sendRequestError = AppLocale.t("friends.add.error.empty")
            return
        }

        isSendingRequest = true
        sendRequestError = nil
        sendRequestSuccess = false

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                FriendsService.shared.sendFriendRequest(
                    username: temiz,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isSendingRequest = false
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.sendRequestError = appError.localizedMessage
                }
            } receiveValue: { [weak self] _ in
                guard let self else { return }
                self.sendRequestSuccess = true
                // ⚠ Liste TAZELENMEZ: gönderilen istek karşı tarafın
                // kutusuna düşer, benim arkadaş listeme değil. Tazelemek
                // "oldu" gibi görünen ama hiçbir şey değiştirmeyen bir
                // hareket olurdu.
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    func rejectRequest(id: String, onSuccess: (() -> Void)? = nil) {
        isRejecting = true
        rejectErrorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                FriendsService.shared.rejectFriendRequest(
                    id: id,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isRejecting = false
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.rejectErrorMessage = appError.localizedMessage
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                let requestId = resp.data.id
                self.requests.removeAll { $0.id == requestId }
                onSuccess?()
            }
            .store(in: &cancellables)

    }

    // Pull-to-refresh vs.
    func refresh() {
        FriendsRepository.shared.invalidate()
        loadFirstPage(forceRefresh: true)
        loadRequestFirstPage(forceRefresh: true)
    }

    // Optimistic local opsiyonlar (UI güncellemesi için)
    func removeFriendLocally(id: String) {
        friends.removeAll { $0.id == id }
    }

    func prependFriendLocally(_ friend: Friend) {
        friends.removeAll { $0.id == friend.id }
        friends.insert(friend, at: 0)
    }

    // MARK: - Helpers

    private static func dedup<T, K: Hashable>(
        _ items: [T],
        by keyPath: KeyPath<T, K>
    ) -> [T] {
        var seen = Set<K>()
        var result: [T] = []
        result.reserveCapacity(items.count)
        for item in items {
            let key = item[keyPath: keyPath]
            if seen.insert(key).inserted {
                result.append(item)
            }
        }
        return result
    }
}
