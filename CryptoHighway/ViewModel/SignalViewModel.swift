//
//  SignalViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.11.2025.
//

import Combine
import Foundation

final class SignalViewModel: ObservableObject {
    @Published var signalData: SignalData?
    @Published var signalError: String?
    @Published var isSignalLoading: Bool = false

    // MARK: - Positions List States (New)
    @Published var positions: [Position] = []
    @Published var positionsError: String?
    @Published var isPositionsLoading: Bool = false
    @Published var canLoadMorePositions: Bool = true  // Daha fazla veri var mı?

    // Pagination yönetimi için private değişkenler
    private var nextCursor: String? = nil
    private let limit: Int = 20  // Sayfa başı eleman sayısı

    //Apply Button States
    @Published var isApplyLoading: Bool = false
    @Published var applyError: String?

    private var cancellables = Set<AnyCancellable>()

    func getCurrentSignal(
        forceRefresh: Bool = false,
        onSuccess: (() -> Void)? = nil
    ) {
        signalError = nil
        isSignalLoading = true

        SignalRepository.shared.fetchCurrentSignal(forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isSignalLoading = false
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.signalError = appError.localizedMessage
                }
            } receiveValue: { [weak self] resp in
                self?.signalData = resp
            }
            .store(in: &cancellables)
    }

    func fetchPositions(isRefresh: Bool = false, status: String? = "OPEN") {
        // Eğer zaten yükleniyorsa tekrar istek atma
        guard !isPositionsLoading else { return }

        // Eğer refresh yapılıyorsa her şeyi sıfırla
        if isRefresh {
            nextCursor = nil
            canLoadMorePositions = true
            positionsError = nil
            // Listeyi hemen temizlemek yerine yükleme bitince değiştirmek
            // UX açısından daha iyi olabilir ama basitlik için burada temizliyoruz:
            positions = []
        }

        // Daha fazla veri yoksa ve refresh değilse işlem yapma
        guard canLoadMorePositions else { return }

        isPositionsLoading = true
        positionsError = nil

        SignalRepository.shared.fetchSignalPositions(
            limit: limit,
            cursor: nextCursor,
            status: status
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self else { return }
            self.isPositionsLoading = false

            switch completion {
            case .finished:
                break
            case .failure(let error):
                let appError = ErrorMapper.toAppError(error)
                self.positionsError = appError.localizedMessage
            }
        } receiveValue: { [weak self] response in
            guard let self else { return }

            // Gelen veriyi ekle
            if isRefresh {
                self.positions = response.data
            } else {
                self.positions.append(contentsOf: response.data)
            }

            // Cursor güncellemesi
            self.nextCursor = response.cursor

            // Eğer cursor boş geldiyse veya limit'ten az veri geldiyse son sayfadayızdır
            if let cursor = response.cursor, !cursor.isEmpty,
                response.data.count >= self.limit
            {
                self.canLoadMorePositions = true
            } else {
                self.canLoadMorePositions = false
            }
        }
        .store(in: &cancellables)
    }

    func applySignal(onSuccess: (() -> Void)? = nil) {
        isApplyLoading = true
        applyError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.applySignal(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isApplyLoading = false
                self.applyError = nil
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.applyError = appError.localizedMessage
                }
            } receiveValue: { _ in
                //
            }
            .store(in: &cancellables)
    }
    
    // MARK: - PnL Updates (real-time)
    func applyPnL(update: PnlUpdate) {
        let pnlString = NSDecimalNumber(decimal: update.pnl).stringValue

        // Check OPEN positions
        if let i = positions.firstIndex(where: {
            $0.id == update.positionId
        }) {
            var p = positions[i]
            p.pnlUsd = pnlString
            positions[i] = p
        }
    }
}
