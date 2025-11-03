//
//  PositionsViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 31.10.2025.
//

import Combine
import Foundation

@MainActor
final class PositionsViewModel: ObservableObject {

    //MARK: Get Positions
    @Published var positions: [Position] = []
    @Published var getPositionsError: String?
    @Published var isLoadingGetPositions = false
    @Published var isRefreshing = false
    @Published var isLoadingMore = false
    @Published var canLoadMore = true
    private(set) var nextCursor: String? = nil
    var pageSize: Int = 6
    private var seenIds = Set<String>()

    //MARK: Add Order
    @Published var addPositionError: String?
    @Published var isAddingPosition: Bool = false
    
    //MARK: Close Position
    @Published var closePositionError: String?
    @Published var isClosingPosition: Bool = false

    private var cancellables = Set<AnyCancellable>()

    func refreshPositions(
        targetStatus: String? = "OPEN",
        mode: String? = "CRYPTO_MARKET",
        onSuccess: (() -> Void)? = nil
    ) {
        getPositionsError = nil
        isRefreshing = true
        nextCursor = nil
        canLoadMore = true
        seenIds.removeAll()

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                PositionsService.shared.getPositions(
                    bearerToken: token,
                    limit: self.pageSize,
                    cursor: nil,
                    status: targetStatus,
                    mode: mode
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isRefreshing = false
                if case .failure(let error) = completion {
                    self.getPositionsError = error.localizedDescription
                } else {
                    onSuccess?()
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.positions = resp.data.filter { position in
                    if self.seenIds.contains(position.id) { return false }
                    self.seenIds.insert(position.id)
                    return true
                }
                self.nextCursor = resp.cursor
                self.canLoadMore = (resp.cursor != nil)
            }
            .store(in: &cancellables)

    }

    //MARK: -Pagination
    func loadMorePositions(
        targetStatus: String? = "OPEN",
        mode: String? = "CRYPTO_MARKET",
        onSuccess: (() -> Void)? = nil
    ) {
        guard canLoadMore, !isLoadingMore else { return }
        getPositionsError = nil
        isLoadingMore = true

        let cursor = nextCursor

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                PositionsService.shared.getPositions(
                    bearerToken: token,
                    limit: self.pageSize,
                    cursor: cursor,
                    status: targetStatus,
                    mode: mode
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingMore = false
                if case .failure(let error) = completion {
                    self.getPositionsError = error.localizedDescription
                } else {
                    onSuccess?()
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                let newOnes = resp.data.filter { position in
                    if self.seenIds.contains(position.id) { return false }
                    self.seenIds.insert(position.id)
                    return true
                }
                self.positions.append(contentsOf: newOnes)
                self.nextCursor = resp.cursor
                self.canLoadMore = (resp.cursor != nil)
            }
            .store(in: &cancellables)

    }

    //MARK: Add Order
    func addPosition(
        id: String,
        takeProfitPrice: String?,
        stopLossPrice: String?,
        onSuccess: (() -> Void)? = nil
    ){
        addPositionError = nil
        isAddingPosition = true
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                PositionsService.shared.addOrder(id: id, takeProfitPrice: takeProfitPrice, stopLossPrice: stopLossPrice, bearerToken: token)
                    .mapError { $0 as Error}
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isAddingPosition = false
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    self.addPositionError = error.localizedDescription
                }
            } receiveValue: { _ in
            }
            .store(in: &cancellables)
    }
    
    //MARK: Close Position
    func closePosition(id: String, onSuccess: (()->Void)? = nil)
    {
        closePositionError = nil
        isClosingPosition = true
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                PositionsService.shared.closePosition(id: id, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isClosingPosition = false
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error): self.closePositionError = error.localizedDescription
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

    // deinit'te artık güvenle çağırabilirsiniz
    deinit {
        cancelAllRequests()
    }
}

extension PositionsViewModel {
    /// Gelen pnlUpdate'i ilgili pozisyona uygular.
    func applyPnL(update: PnlUpdate) {
        // Decimal -> String (ham metin; formatting'i kartta yapıyorsun zaten)
        let pnlString = NSDecimalNumber(decimal: update.pnl).stringValue
        if let i = positions.firstIndex(where: { $0.id == update.positionId }) {
            var p = positions[i]
            p.pnlUsd = pnlString          // Position.pnlUsd şu an String -> ✔️
            positions[i] = p              // trigger UI update
        }
    }
}
